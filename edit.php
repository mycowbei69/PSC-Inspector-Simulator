<?php
require 'config.php';
requireLogin();

$id = (int)($_GET['id'] ?? 0);
$stmt = $pdo->prepare("SELECT * FROM sim_records WHERE id = ? AND user_id = ?");
$stmt->execute([$id, $_SESSION['user_id']]);
$record = $stmt->fetch();

if (!$record) {
    die("找不到紀錄或您無權編輯。 <a href='index.php'>返回首頁</a>");
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $ship_name = trim($_POST['ship_name']);
    $note = trim($_POST['inspector_note']);

    $stmt = $pdo->prepare("UPDATE sim_records SET ship_name = ?, inspector_note = ? WHERE id = ? AND user_id = ?");
    $stmt->execute([$ship_name, $note, $id, $_SESSION['user_id']]);
    header("Location: index.php");
    exit;
}
?>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8">
    <title>編輯紀錄 - 航港安檢模擬器</title>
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
<body class="bg-light py-5">
<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card shadow-sm">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0">編輯安檢紀錄</h5>
                </div>
                <div class="card-body">
                    <form method="POST">
                        <div class="mb-3">
                            <label class="form-label">船舶名稱</label>
                            <input type="text" name="ship_name" class="form-control" value="<?= htmlspecialchars($record['ship_name']) ?>" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">風險分數（系統計算，不可手動修改）</label>
                            <input type="text" class="form-control" value="<?= $record['risk_score'] ?>" disabled>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">檢查官備註</label>
                            <textarea name="inspector_note" class="form-control" rows="3"><?= htmlspecialchars($record['inspector_note']) ?></textarea>
                        </div>
                        <div class="d-flex justify-content-between">
                            <a href="index.php" class="btn btn-secondary">取消</a>
                            <button type="submit" class="btn btn-primary">儲存修改</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>