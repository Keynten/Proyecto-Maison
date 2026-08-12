<?php
include '../config/conexion.php';

// Si ya está logueado, redirigir (opcional)
if (isset($_SESSION['usuario_id'])) {
    header("Location: ../index.php");
    exit;
}

// Mensajes de error/success
$error = isset($_SESSION['error']) ? $_SESSION['error'] : '';
$success = isset($_SESSION['success']) ? $_SESSION['success'] : '';
unset($_SESSION['error'], $_SESSION['success']);
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Iniciar Sesión - Home</title>
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <div class="auth-box">
            <img src="../images/logo_maison.png" alt="Maison" class="auth-logo">
            <h1>Home</h1>
            <p class="subtitle">Inicia sesión en tu cuenta</p>

            <?php if ($error): ?>
                <div class="alert alert-error"><?php echo htmlspecialchars($error); ?></div>
            <?php endif; ?>
            <?php if ($success): ?>
                <div class="alert alert-success"><?php echo htmlspecialchars($success); ?></div>
            <?php endif; ?>

            <!-- Switcher de roles (solo para login) -->
            <div class="role-switcher">
                <button class="role-btn active" data-role="cliente">Cliente</button>
                <button class="role-btn" data-role="trabajador">Trabajador</button>
            </div>

            <form action="login_guardar.php" method="POST">
                <input type="hidden" name="rol_seleccionado" id="rol_login" value="cliente">
                <div class="form-group">
                    <label for="email_login">Correo electrónico</label>
                    <input type="email" id="email_login" name="email" required>
                </div>
                <div class="form-group">
                    <label for="password_login">Contraseña</label>
                    <input type="password" id="password_login" name="password" required>
                </div>
                <button type="submit" class="btn-primary">Iniciar Sesión</button>
            </form>

            <p class="switch-action">¿No tienes cuenta? <a href="register.php">Regístrate aquí</a></p>
        </div>
    </div>

    <script src="../asset/js/script.js"></script>
</body>
</html>
