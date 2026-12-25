# 航港安檢模擬器 (PSC Inspector Simulator)

這是一個基於 LAMP/WAMP 架構 (Windows/Linux, Apache, MySQL, PHP) 開發的港口國管制 (Port State Control, PSC) 安檢模擬與統計系統。專案採用 **PDO** (PHP Data Objects) 進行安全的資料庫連線，結合 **Bootstrap 5** 與 **Chart.js** 實作響應式介面與即時數據視覺化。

系統整合了真實歷史統計數據（《114 年度港口國管制年度報告 (1).pdf》與 2025–2026 年整合 Excel）以及檢查官即時模擬紀錄，並透過多表關聯 (`JOIN`) 與資料庫交易 (`Transaction`) 確保資料一致性。

![System Architecture](./PSC__inspector_simulator.png)

請在 XAMPP 的 `htdocs` 資料夾下建立專案資料夾 `PSC-Inspector-Simulator`，並確認包含以下檔案：

```text
htdocs/
└── PSC-Inspector-Simulator/
    ├── config.php           (資料庫 PDO 連線設定與 Session 驗證函式)
    ├── index.php            (主畫面：安檢模擬表單、雙統計圖表、歷史紀錄列表)
    ├── login.php            (檢查官登入頁面)
    ├── register.php         (檢查官註冊頁面)
    ├── forgot_password.php  (重設密碼頁面 - 本機免寄信版)
    ├── edit.php             (編輯個人模擬紀錄)
    ├── logout.php           (登出並清除 Session)
    └── bg.jpg               (滿版港口背景圖片)
```

------

### 第一步：建立資料庫 (SQL)

請打開瀏覽器進入 `http://localhost/phpmyadmin`，建立名為 `psc_simulator` 的資料庫，並匯入專案中的完整 `.sql` 結構與歷史統計資料檔，確認包含以下核心關聯資料表：

* **來自外部原始資料匯入**：
  * `ports`：四大航務中心（北部、中部、南部、東部）與 114 年歷史留置率（來源：114 年度報告 PDF）
  * `ship_ages`：船齡區間與風險加成（來源：114 年度報告 PDF）
  * `deficiency_types`：18 類 PSC 缺失與權重分數（來源：114 年度報告 PDF）
  * `monthly_stats`：2025–2026 歷史月份檢查、缺失與留置統計數據（來源：2025–2026 整合 Excel）
* **由系統執行與使用者操作動態產生**：
  * `users`：檢查官帳號與雜湊密碼
  * `sim_records`：使用者送出的模擬安檢紀錄（含風險分數、FORM-B 代碼與留置狀態）
  * `sim_record_deficiencies`：模擬紀錄與缺失類型的多對多關聯表

```sql
CREATE DATABASE IF NOT EXISTS psc_simulator DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE psc_simulator;
```

------

### 第二步：PHP 程式碼實作

#### 1. 資料庫連線 (`config.php`)

這是所有檔案的基礎，使用 PDO 連線至 `psc_simulator`，並封裝 `requireLogin()` 保護需要登入的頁面。

```php
<?php
session_start();

$host = 'localhost';
$db   = 'psc_simulator';
$user = 'root';
$pass = ''; // XAMPP 預設密碼為空
$charset = 'utf8mb4';

$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);
} catch (\PDOException $e) {
    throw new \PDOException($e->getMessage(), (int)$e->getCode());
}

function requireLogin() {
    if (!isset($_SESSION['user_id'])) {
        header("Location: login.php");
        exit;
    }
}
?>
```

#### 2. 主畫面與模擬器 (`index.php`)

包含風險計算交易寫入 (`Transaction`)、刪除紀錄、多表關聯查詢 (`JOIN`)、Chart.js 雙圖表（含子查詢去重與混合式趨勢圖統計），以及滿版毛玻璃背景樣式。

```php
<?php
require 'config.php';
requireLogin();

$msg = '';

// 處理 Create (送出安檢報告) - 使用 Transaction 寫入
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['submit_inspection'])) {
    $port_id = (int) $_POST['port_id'];
    $age_id = (int) $_POST['age_id'];
    $ship_name = trim($_POST['ship_name']);
    $def_ids = $_POST['deficiencies'] ?? [];
    $note = trim($_POST['inspector_note'] ?? '');

    if (empty($ship_name)) {
        $msg = '<div class="alert alert-warning">請輸入受檢船舶名稱。</div>';
    } else {
        try {
            $pdo->beginTransaction();

            // 1. 取得該航務中心的歷史留置率
            $stmt = $pdo->prepare("SELECT detention_rate FROM ports WHERE id = ?");
            $stmt->execute([$port_id]);
            $port = $stmt->fetch();
            $port_risk = $port ? ($port['detention_rate'] * 0.6) : 0; // 港口基礎風險

            // 2. 取得船齡風險加成
            $stmt = $pdo->prepare("SELECT risk_bonus FROM ship_ages WHERE id = ?");
            $stmt->execute([$age_id]);
            $age = $stmt->fetch();
            $age_risk = $age ? (float) $age['risk_bonus'] : 0;

            // 3. 計算勾選缺失的加權分數總和
            $def_score = 0;
            if (!empty($def_ids)) {
                $placeholders = implode(',', array_fill(0, count($def_ids), '?'));
                $stmt = $pdo->prepare("SELECT SUM(weight_score) as total_weight FROM deficiency_types WHERE id IN ($placeholders)");
                $stmt->execute($def_ids);
                $res = $stmt->fetch();
                $def_score = (float) $res['total_weight'];
            }

            // 4. 總風險分數 (最高 100 分)
            $total_risk = min(100, round($port_risk + $age_risk + $def_score, 2));

            // 5. 對應 FORM-B 缺失處置代碼 (依 PDF 附錄 3)
            if (empty($def_ids)) {
                $action_code = '10';
                $action_desc = '無缺失 / 已改正 (存查放行)';
                $is_detained = 0;
            } elseif ($total_risk >= 70) {
                $action_code = '30';
                $action_desc = '導致留置 (通知 VTS、船旗國及 RO)';
                $is_detained = 1;
            } elseif ($total_risk >= 45) {
                $action_code = '17';
                $action_desc = '開航前改正';
                $is_detained = 0;
            } elseif ($total_risk >= 25) {
                $action_code = '16';
                $action_desc = '14 天內改正';
                $is_detained = 0;
            } else {
                $action_code = '15';
                $action_desc = '於下一港口改正';
                $is_detained = 0;
            }

            // 6. 寫入 sim_records
            $stmt = $pdo->prepare("INSERT INTO sim_records (user_id, port_id, age_id, ship_name, risk_score, action_code, action_desc, is_detained, inspector_note) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([$_SESSION['user_id'], $port_id, $age_id, $ship_name, $total_risk, $action_code, $action_desc, $is_detained, $note]);
            $record_id = $pdo->lastInsertId();

            // 7. 寫入多對多關聯表
            if (!empty($def_ids)) {
                $stmt = $pdo->prepare("INSERT INTO sim_record_deficiencies (record_id, deficiency_id) VALUES (?, ?)");
                foreach ($def_ids as $did) {
                    $stmt->execute([$record_id, (int) $did]);
                }
            }

            $pdo->commit();
            $alertType = $is_detained ? 'danger' : 'success';
            $msg = "<div class='alert alert-{$alertType}'>安檢報告已送出！船舶 <strong>" . htmlspecialchars($ship_name) . "</strong> 留置風險分數為 <strong>{$total_risk}</strong> 分，處置代碼：<strong>[{$action_code}] {$action_desc}</strong></div>";
        } catch (Exception $e) {
            $pdo->rollBack();
            $msg = '<div class="alert alert-danger">儲存失敗：' . $e->getMessage() . '</div>';
        }
    }
}

// 處理 Delete (刪除紀錄)
if (isset($_GET['delete'])) {
    $del_id = (int) $_GET['delete'];
    $stmt = $pdo->prepare("DELETE FROM sim_records WHERE id = ? AND user_id = ?");
    $stmt->execute([$del_id, $_SESSION['user_id']]);
    header("Location: index.php");
    exit;
}

// 讀取表單選項資料
$ports = $pdo->query("SELECT * FROM ports ORDER BY id")->fetchAll();
$ages = $pdo->query("SELECT * FROM ship_ages ORDER BY id")->fetchAll();
$deficiencies = $pdo->query("SELECT * FROM deficiency_types ORDER BY deficiency_count DESC")->fetchAll();

// Read: 使用 SELECT ... JOIN 查詢所有模擬紀錄
$records_sql = "
    SELECT 
        r.*, 
        u.username, 
        p.port_name,
        a.age_group,
        GROUP_CONCAT(d.category_zh SEPARATOR '、') AS def_list
    FROM sim_records r
    JOIN users u ON r.user_id = u.id
    JOIN ports p ON r.port_id = p.id
    JOIN ship_ages a ON r.age_id = a.id
    LEFT JOIN sim_record_deficiencies srd ON r.id = srd.record_id
    LEFT JOIN deficiency_types d ON srd.deficiency_id = d.id
    GROUP BY r.id
    ORDER BY r.created_at DESC
";
$records = $pdo->query($records_sql)->fetchAll();

// 圖表 1：各航務中心模擬平均風險分數
$chart1 = $pdo->query("
    SELECT p.port_name, COALESCE(AVG(r.risk_score), 0) as avg_risk
    FROM ports p
    LEFT JOIN sim_records r ON p.id = r.port_id
    GROUP BY p.id
")->fetchAll();
$port_labels = json_encode(array_column($chart1, 'port_name'));
$port_risks = json_encode(array_map(fn($x) => round($x['avg_risk'], 1), $chart1));

// 圖表 2：歷史資料 (monthly_stats) + 模擬紀錄 (sim_records) 自動合併
$chart2_data = [];

// 1. 先讀取歷史 Excel 資料
$rows = $pdo->query("SELECT `year_month`, deficiency_rate, detention_rate FROM monthly_stats ORDER BY `year_month` ASC")->fetchAll();
foreach ($rows as $r) {
    $chart2_data[$r['year_month']] = [
        'def_rate' => round($r['deficiency_rate'] * 100, 1),
        'det_rate' => round($r['detention_rate'] * 100, 1)
    ];
}

// 2. 直接從 sim_records 即時統計各月真實缺失率與留置率（修正重複計算問題，並確保上限 100）
$sim_rows = $pdo->query("
    SELECT 
        DATE_FORMAT(r.created_at, '%Y-%m') AS ym,
        COUNT(*) AS total_cnt,
        SUM(CASE WHEN d.def_cnt > 0 THEN 1 ELSE 0 END) AS def_cnt,
        SUM(r.is_detained) AS det_cnt
    FROM sim_records r
    LEFT JOIN (
        SELECT record_id, COUNT(*) AS def_cnt
        FROM sim_record_deficiencies
        GROUP BY record_id
    ) d ON r.id = d.record_id
    GROUP BY ym
    ORDER BY ym ASC
")->fetchAll();

foreach ($sim_rows as $s) {
    if ($s['total_cnt'] > 0) {
        $chart2_data[$s['ym']] = [
            'def_rate' => min(100, round(($s['def_cnt'] / $s['total_cnt']) * 100, 1)),
            'det_rate' => min(100, round(($s['det_cnt'] / $s['total_cnt']) * 100, 1))
        ];
    }
}

ksort($chart2_data); // 確保月份由小到大排序
$ym_labels = json_encode(array_keys($chart2_data));
$ym_def_rates = json_encode(array_column($chart2_data, 'def_rate'));
$ym_det_rates = json_encode(array_column($chart2_data, 'det_rate'));
?>
<!DOCTYPE html>
<html lang="zh-Hant">

<head>
    <meta charset="UTF-8">
    <title>航港安檢模擬器 - PSC</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            /* 載入背景圖片並固定滿版 */
            background: url('bg.jpg') no-repeat center center fixed !important;
            background-size: cover !important;
            /* 加上一層淡淡的白色遮罩，避免背景太搶眼影響文字閱讀 */
            box-shadow: inset 0 0 0 2000px rgba(255, 255, 255, 0.25);
        }

        /* 讓卡片帶有微透明的毛玻璃質感，文字清楚又能隱約看到背景 */
        .card {
            background-color: rgba(255, 255, 255, 0.9) !important;
            backdrop-filter: blur(4px);
        }
    </style>
</head>

<body>
    <nav class="navbar navbar-dark bg-dark mb-4">
        <div class="container">
            <span class="navbar-brand mb-0 h1">航港安檢模擬器 (PSC Inspector)</span>
            <div class="d-flex align-items-center text-white">
                <span class="me-3">檢查官：<strong><?= htmlspecialchars($_SESSION['username']) ?></strong></span>
                <a href="logout.php" class="btn btn-outline-light btn-sm">登出</a>
            </div>
        </div>
    </nav>

    <div class="container pb-5">
        <?= $msg ?>

        <div class="row g-4">
            <!-- 左側：模擬器表單 (Create) -->
            <div class="col-lg-5">
                <div class="card shadow-sm h-100">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0">執行港口安檢模擬</h5>
                    </div>
                    <div class="card-body">
                        <form method="POST">
                            <div class="mb-3">
                                <label class="form-label fw-bold">選擇檢查航務中心</label>
                                <select name="port_id" class="form-select" required>
                                    <?php foreach ($ports as $p): ?>
                                        <option value="<?= $p['id'] ?>">
                                            <?= htmlspecialchars($p['port_name']) ?> 
                                        </option>
                                    <?php endforeach; ?>
                                </select>
                            </div>

                            <div class="row">
                                <div class="col-md-7 mb-3">
                                    <label class="form-label fw-bold">受檢船舶名稱</label>
                                    <input type="text" name="ship_name" class="form-control" placeholder="例如：EVER OCEAN"
                                        required>
                                </div>
                                <div class="col-md-5 mb-3">
                                    <label class="form-label fw-bold">船齡區間</label>
                                    <select name="age_id" class="form-select" required>
                                        <?php foreach ($ages as $a): ?>
                                            <option value="<?= $a['id'] ?>">
                                                <?= htmlspecialchars($a['age_group']) ?> (+<?= $a['risk_bonus'] ?>)
                                            </option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-bold">勾選查獲的缺失類型</label>
                                <div class="border rounded p-2 bg-white" style="max-height: 240px; overflow-y: auto;">
                                    <?php foreach ($deficiencies as $d): ?>
                                        <div class="form-check mb-2">
                                            <input class="form-check-input" type="checkbox" name="deficiencies[]"
                                                value="<?= $d['id'] ?>" id="def_<?= $d['id'] ?>">
                                            <label class="form-check-label small" for="def_<?= $d['id'] ?>">
                                                <strong><?= htmlspecialchars($d['category_zh']) ?></strong>
                                                <span class="badge bg-secondary">+<?= $d['weight_score'] ?></span>
                                            </label>
                                        </div>
                                    <?php endforeach; ?>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-bold">檢查官備註</label>
                                <textarea name="inspector_note" class="form-control" rows="2"
                                    placeholder="填寫現場處置建議..."></textarea>
                            </div>

                            <button type="submit" name="submit_inspection" class="btn btn-primary w-100">送出安檢報告並產生
                                FORM-B 代碼</button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- 右側：雙即時統計圖表 -->
            <div class="col-lg-7 d-flex flex-column gap-4">
                <div class="card shadow-sm">
                    <div class="card-header bg-dark text-white">
                        <h6 class="mb-0">各航務中心模擬平均留置風險</h6>
                    </div>
                    <div class="card-body">
                        <canvas id="riskChart" height="120"></canvas>
                    </div>
                </div>
                <div class="card shadow-sm">
                    <div class="card-header bg-secondary text-white">
                        <h6 class="mb-0">2025–2026 月份缺失率與留置率趨勢</h6>
                    </div>
                    <div class="card-body">
                        <canvas id="trendChart" height="120"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <!-- 下方：歷史紀錄與比較表 (Read / Update / Delete) -->
        <div class="card shadow-sm mt-4">
            <div class="card-header bg-white d-flex justify-content-between align-items-center">
                <h5 class="mb-0">所有檢查官模擬紀錄 (sim_records)</h5>
                <span class="text-muted small">共 <?= count($records) ?> 筆紀錄</span>
            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>時間</th>
                            <th>檢查官</th>
                            <th>航務中心</th>
                            <th>船名 / 船齡</th>
                            <th>查獲缺失</th>
                            <th>風險分數</th>
                            <th>FORM-B 處置代碼</th>
                            <th>備註</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php if (empty($records)): ?>
                            <tr>
                                <td colspan="9" class="text-center py-4 text-muted">目前尚無模擬紀錄，請先在上方送出第一筆安檢報告！</td>
                            </tr>
                        <?php endif; ?>
                        <?php foreach ($records as $r): ?>
                            <tr>
                                <td class="small text-muted"><?= date('m/d H:i', strtotime($r['created_at'])) ?></td>
                                <td><?= htmlspecialchars($r['username']) ?></td>
                                <td class="small"><?= htmlspecialchars($r['port_name']) ?></td>
                                <td>
                                    <div class="fw-bold"><?= htmlspecialchars($r['ship_name']) ?></div>
                                    <div class="small text-muted"><?= htmlspecialchars($r['age_group']) ?></div>
                                </td>
                                <td class="small" style="max-width: 200px;">
                                    <?= $r['def_list'] ? htmlspecialchars($r['def_list']) : '<span class="text-muted">無缺失</span>' ?>
                                </td>
                                <td>
                                    <span
                                        class="badge <?= $r['risk_score'] >= 70 ? 'bg-danger' : ($r['risk_score'] >= 45 ? 'bg-warning text-dark' : 'bg-success') ?>">
                                        <?= $r['risk_score'] ?>
                                    </span>
                                </td>
                                <td class="small">
                                    <span class="badge bg-dark"><?= htmlspecialchars($r['action_code']) ?></span>
                                    <span
                                        class="<?= $r['is_detained'] ? 'text-danger fw-bold' : '' ?>"><?= htmlspecialchars($r['action_desc']) ?></span>
                                </td>
                                <td class="small"><?= htmlspecialchars($r['inspector_note']) ?></td>
                                <td>
                                    <?php if ($r['user_id'] == $_SESSION['user_id']): ?>
                                        <a href="edit.php?id=<?= $r['id'] ?>" class="btn btn-sm btn-outline-primary">編輯</a>
                                        <a href="index.php?delete=<?= $r['id'] ?>" class="btn btn-sm btn-outline-danger"
                                            onclick="return confirm('確定要刪除此筆紀錄嗎？');">刪除</a>
                                    <?php else: ?>
                                        <span class="text-muted small">僅限檢視</span>
                                    <?php endif; ?>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script>
        // 圖表 1：各航務中心模擬平均風險
        new Chart(document.getElementById('riskChart'), {
            type: 'bar',
            data: {
                labels: <?= $port_labels ?>,
                datasets: [{
                    label: '平均風險分數',
                    data: <?= $port_risks ?>,
                    backgroundColor: 'rgba(13, 110, 253, 0.7)'
                }]
            },
            options: { responsive: true, scales: { y: { beginAtZero: true, max: 100 } } }
        });

        // 圖表 2：Excel 月份缺失率與留置率趨勢
        new Chart(document.getElementById('trendChart'), {
            type: 'line',
            data: {
                labels: <?= $ym_labels ?>,
                datasets: [
                    {
                        label: '缺失率 (%)',
                        data: <?= $ym_def_rates ?>,
                        borderColor: 'rgba(255, 193, 7, 1)',
                        backgroundColor: 'rgba(255, 193, 7, 0.2)',
                        tension: 0.3,
                        clip: false
                    },
                    {
                        label: '留置率 (%)',
                        data: <?= $ym_det_rates ?>,
                        borderColor: 'rgba(220, 53, 69, 1)',
                        backgroundColor: 'rgba(220, 53, 69, 0.2)',
                        tension: 0.3,
                        clip: false
                    }
                ]
            },
            options: {
                responsive: true,
                interaction: {
                    mode: 'index',
                    intersect: false
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        max: 100
                    }
                }
            }
        });
    </script>
</body>

</html>
```

#### 3. 重設密碼頁面 (`forgot_password.php`)

提供本機免寄信的簡易重設密碼功能，使用 `password_hash()` 將新密碼雜湊後更新至 `users` 資料表。

```php
<?php
require 'config.php';

$msg = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $new_password = $_POST['new_password'] ?? '';
    $confirm_password = $_POST['confirm_password'] ?? '';

    if (empty($username) || empty($new_password) || empty($confirm_password)) {
        $msg = '<div class="alert alert-warning">請填寫所有欄位。</div>';
    } elseif ($new_password !== $confirm_password) {
        $msg = '<div class="alert alert-danger">兩次輸入的新密碼不一致！</div>';
    } else {
        // 檢查帳號是否存在
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ?");
        $stmt->execute([$username]);
        $user = $stmt->fetch();

        if ($user) {
            // 雜湊新密碼並更新資料庫
            $hashed = password_hash($new_password, PASSWORD_DEFAULT);
            $update = $pdo->prepare("UPDATE users SET password = ? WHERE id = ?");
            $update->execute([$hashed, $user['id']]);

            $msg = '<div class="alert alert-success">密碼已成功重設！請 <a href="login.php" class="alert-link">點此返回登入</a>。</div>';
        } else {
            $msg = '<div class="alert alert-danger">找不到此帳號，請確認檢查官帳號是否輸入正確。</div>';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="zh-Hant">

<head>
    <meta charset="UTF-8">
    <title>重設密碼 - 航港安檢模擬器</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: url('bg.jpg') no-repeat center center fixed !important;
            background-size: cover !important;
            box-shadow: inset 0 0 0 2000px rgba(255, 255, 255, 0.25);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .card {
            background-color: rgba(255, 255, 255, 0.92) !important;
            backdrop-filter: blur(4px);
            width: 100%;
            max-width: 420px;
        }
    </style>
</head>

<body>
    <div class="card shadow-sm">
        <div class="card-header bg-dark text-white text-center">
            <h5 class="mb-0">重設密碼（本機免寄信版）</h5>
        </div>
        <div class="card-body p-4">
            <?= $msg ?>
            <form method="POST">
                <div class="mb-3">
                    <label class="form-label fw-bold">檢查官帳號</label>
                    <input type="text" name="username" class="form-control" placeholder="請輸入您的帳號" required>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">新密碼</label>
                    <input type="password" name="new_password" class="form-control" placeholder="請輸入新密碼" required>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">確認新密碼</label>
                    <input type="password" name="confirm_password" class="form-control" placeholder="再次輸入新密碼" required>
                </div>
                <button type="submit" class="btn btn-primary w-100">重設密碼</button>
            </form>
            <div class="text-center mt-3">
                <a href="login.php" class="text-decoration-none small">返回登入頁面</a>
            </div>
        </div>
    </div>
</body>

</html>
```

#### 4. 登出邏輯 (`logout.php`)

```php
<?php
session_start();
session_destroy();
header("Location: login.php");
exit;
?>
```

*(註：`login.php`、`register.php` 與 `edit.php` 亦位於同一目錄下，分別負責檢查官帳號登入、註冊雜湊加密與個人模擬紀錄編輯。可在 `login.php` 登入表單下方加入 `<a href="forgot_password.php">忘記密碼？點此重設</a>` 連結。)*

------

### 如何執行

1. 確認 XAMPP 的 **Apache** 與 **MySQL** 服務已啟動（Start）。
2. 確認專案檔案與 `bg.jpg` 已放置於 `C:\xampp\htdocs\PSC-Inspector-Simulator\`。
3. 在瀏覽器輸入：
   ```text
   http://localhost/PSC-Inspector-Simulator/
   ```
4. 首次使用請點選「註冊」建立檢查官帳號；若忘記密碼可點選「忘記密碼？點此重設」進行更新。登入後即可開始進行港口安檢模擬、檢視即時統計圖表並與其他檢查官的紀錄比較。