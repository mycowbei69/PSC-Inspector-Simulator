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

    if (empty($username) || empty($password)) {
        $error = '請輸入帳號與密碼。';
    } else {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE username = ?");
        $stmt->execute([$username]);
        $user = $stmt->fetch();

        if ($user && password_verify($password, $user['password'])) {
            $_SESSION['user_id'] = $user['id'];
            $_SESSION['username'] = $user['username'];
            header("Location: index.php");
            exit;
        } else {
            $error = '帳號或密碼錯誤。';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="zh-Hant">

<head>
    <meta charset="UTF-8">
    <title>登入 - 航港安檢模擬器</title>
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
                        <h3 class="text-center mb-2 fw-bold">航港安檢模擬器 (PSC)</h3>
                        <p class="text-muted text-center small mb-4">檢查官系統登入</p>

                        <?php if ($error): ?>
                            <div class="alert alert-danger py-2"><?= htmlspecialchars($error) ?></div>
                        <?php endif; ?>

                        <form method="POST">
                            <div class="mb-3">
                                <label class="form-label fw-semibold">檢查官帳號</label>
                                <input type="text" name="username" class="form-control" placeholder="請輸入帳號" required
                                    autofocus>
                            </div>
                            <div class="mb-4">
                                <label class="form-label fw-semibold">密碼</label>
                                <input type="password" name="password" class="form-control" placeholder="請輸入密碼"
                                    required>
                            </div>
                            <div class="d-grid mb-3">
                                <button type="submit" class="btn btn-primary btn-lg">登入系統</button>
                            </div>
                        </form>
                        <div class="text-center mt-3 small">
                            <a href="forgot_password.php" class="text-decoration-none text-secondary">忘記密碼？點此重設</a>
                        </div>

                        <hr class="my-4">

                        <div class="text-center">
                            <p class="text-muted small mb-2">還沒有檢查官帳號嗎？</p>
                            <a href="register.php" class="btn btn-success w-100">前往註冊新帳號</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>

</html>