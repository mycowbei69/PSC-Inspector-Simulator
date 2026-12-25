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