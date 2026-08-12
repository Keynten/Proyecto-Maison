<?php
include '../config/conexion.php';

// Si ya está logueado, redirigir
if (isset($_SESSION['usuario_id'])) {
    header("Location: ../index.php");
    exit;
}

// Obtener rubros activos para el formulario (directo desde BD)
$rubros = [];
$sql_rubros = "SELECT id_rubro, nombre FROM rubros WHERE id_estado_rubro = 1 ORDER BY nombre";
$result_rubros = $conn->query($sql_rubros);
if ($result_rubros) {
    while ($row = $result_rubros->fetch_assoc()) {
        $rubros[] = $row;
    }
}

$error = isset($_SESSION['error']) ? $_SESSION['error'] : '';
$success = isset($_SESSION['success']) ? $_SESSION['success'] : '';
unset($_SESSION['error'], $_SESSION['success']);
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Registrarse - Home</title>
    <link rel="stylesheet" href="../css/style.css">
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <div class="auth-box">
            <img src="../images/logo_maison.png" alt="Maison" class="auth-logo">
            <h1>Home</h1>
            <p class="subtitle">Crea tu cuenta</p>

            <?php if ($error): ?>
                <div class="alert alert-error"><?php echo htmlspecialchars($error); ?></div>
            <?php endif; ?>
            <?php if ($success): ?>
                <div class="alert alert-success"><?php echo htmlspecialchars($success); ?></div>
            <?php endif; ?>

            <!-- Switcher de roles (para registro) -->
            <div class="role-switcher">
                <button class="role-btn active" data-role="cliente">Cliente</button>
                <button class="role-btn" data-role="trabajador">Trabajador</button>
            </div>

            <form action="register_guardar.php" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="rol" id="rol_register" value="cliente">


                <div class="form-row">
                    <div class="form-group half">
                        <label for="nombre">Nombre</label>
                        <input type="text" id="nombre" name="nombre" required>
                    </div>
                    <div class="form-group half">
                        <label for="apellido">Apellido</label>
                        <input type="text" id="apellido" name="apellido" required>
                    </div>
                </div>
                <div class="form-group">
                    <label for="email_register">Correo electrónico</label>
                    <input type="email" id="email_register" name="email" required>
                </div>
                <div class="form-group">
                    <label for="telefono">Teléfono</label>
                    <input type="text" id="telefono" name="telefono" required>
                </div>
                <div class="form-row">
                    <div class="form-group half">
                        <label for="password_register">Contraseña</label>
                        <input type="password" id="password_register" name="password" required minlength="6">
                    </div>
                    <div class="form-group half">
                        <label for="confirm_password">Confirmar contraseña</label>
                        <input type="password" id="confirm_password" name="confirm_password" required>
                    </div>
                </div>

                <!-- Campos específicos de trabajador (ocultos por defecto) -->
                <div id="trabajador-fields" style="display:none;">
                    <div class="form-group">
                        <label for="descripcion">Descripción personal</label>
                        <textarea id="descripcion" name="descripcion" rows="3" placeholder="Cuéntanos sobre ti, tu experiencia, etc."></textarea>
                    </div>
                    <div class="form-group">
                        <label for="experiencia">Experiencia laboral</label>
                        <textarea id="experiencia" name="experiencia" rows="2" placeholder="Años de experiencia, trabajos previos..."></textarea>
                    </div>
                    <div class="form-group">
                        <label>Rubros en los que trabajas</label>
                        <div class="rubros-checkboxes">
                            <?php foreach ($rubros as $rubro): ?>
                                <label>
                                    <input type="checkbox" name="rubros[]" value="<?php echo $rubro['id_rubro']; ?>">
                                    <?php echo htmlspecialchars($rubro['nombre']); ?>
                                </label>
                            <?php endforeach; ?>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>
                            <input type="checkbox" name="disponible" value="1" checked>
                            Disponible para trabajar
                        </label>
                    </div>
                    <div class="form-group">
                        <label for="foto_perfil">Foto de perfil (opcional)</label>
                        <input type="file" id="foto_perfil" name="foto_perfil" accept="image/*">
                    </div>
                </div>

                <button type="submit" class="btn-primary">Registrarse</button>
            </form>

            <p class="switch-action">¿Ya tienes cuenta? <a href="login.php">Inicia sesión aquí</a></p>
        </div>
    </div>

    <script src="../asset/js/script.js"></script>
</body>
</html>