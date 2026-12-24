<?php
require 'config.php';

// 如果已經登入，直接導向主畫面
if (isset($_SESSION['user_id'])) {
    header("Location: index.php");
    exit;
}

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    $confirm_password = $_POST['confirm_password'] ?? '';

    if (empty($username) || empty($password)) {
        $error = '請完整填寫帳號與密碼。';
    } elseif ($password !== $confirm_password) {
        $error = '兩次輸入的密碼不一致，請重新確認。';
    } else {
        // 檢查帳號是否重複
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ?");
        $stmt->execute([$username]);

        if ($stmt->fetch()) {
            $error = '此帳號已被註冊，請換一個帳號名稱。';
        } else {
            // 寫入新帳號並維持安全的雜湊加密
            $hash = password_hash($password, PASSWORD_DEFAULT);
            $stmt = $pdo->prepare("INSERT INTO users (username, password) VALUES (?, ?)");
            $stmt->execute([$username, $hash]);

            // 取得剛建立的使用者 ID，直接自動登入並導向主畫面
            $_SESSION['user_id'] = $pdo->lastInsertId();
            $_SESSION['username'] = $username;

            header("Location: index.php");
            exit;
        }
    }
}
?>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8">
    <title>註冊新帳號 - 航港安檢模擬器</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
    body {
        /* 載入背景圖片並固定滿版 */
        background: url('bg.jpg') no-repeat center center fixed;
        background-size: cover;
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
<body class="bg-light d-flex align-items-center" style="min-height: 100vh;">
<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-5">
            <div class="card shadow-sm border-0">
                <div class="card-body p-4 p-md-5">
                    <h3 class="text-center mb-2 fw-bold text-success">建立檢查官帳號</h3>
                    <p class="text-muted text-center small mb-4">註冊完成後將自動進入模擬器介面</p>

                    <?php if ($error): ?>
                        <div class="alert alert-danger py-2"><?= htmlspecialchars($error) ?></div>
                    <?php endif; ?>

                    <form method="POST">
                        <div class="mb-3">
                            <label class="form-label fw-semibold">設定帳號</label>
                            <input type="text" name="username" class="form-control" placeholder="例如：inspector01" value="<?= htmlspecialchars($_POST['username'] ?? '') ?>" required autofocus>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold">設定密碼</label>
                            <input type="password" name="password" class="form-control" placeholder="請輸入密碼" required>
                        </div>
                        <div class="mb-4">
                            <label class="form-label fw-semibold">確認密碼</label>
                            <input type="password" name="confirm_password" class="form-control" placeholder="請再次輸入密碼" required>
                        </div>
                        <div class="d-grid mb-3">
                            <button type="submit" class="btn btn-success btn-lg">註冊並進入系統</button>
                        </div>
                    </form>

                    <div class="text-center mt-3">
                        <a href="login.php" class="text-decoration-none small">← 已經有帳號了？返回登入頁面</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>