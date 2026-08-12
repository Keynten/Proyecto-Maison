<?php
include '../config/conexion.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: register.php");
    exit;
}

// Recoger datos
$nombre = trim($_POST['nombre'] ?? '');
$apellido = trim($_POST['apellido'] ?? '');
$email = trim($_POST['email'] ?? '');
$telefono = trim($_POST['telefono'] ?? '');
$password = $_POST['password'] ?? '';
$confirm_password = $_POST['confirm_password'] ?? '';
$rol_tipo = $_POST['rol'] ?? 'cliente';

// Validaciones básicas
if (empty($nombre) || empty($apellido) || empty($email) || empty($telefono) || empty($password)) {
    $_SESSION['error'] = "Todos los campos obligatorios deben estar completos.";
    header("Location: register.php");
    exit;
}

if ($password !== $confirm_password) {
    $_SESSION['error'] = "Las contraseñas no coinciden.";
    header("Location: register.php");
    exit;
}

if (strlen($password) < 6) {
    $_SESSION['error'] = "La contraseña debe tener al menos 6 caracteres.";
    header("Location: register.php");
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    $_SESSION['error'] = "El correo electrónico no es válido.";
    header("Location: register.php");
    exit;
}

// Verificar si el email ya existe
$sql_check = "SELECT id_usuario FROM usuarios WHERE email = ?";
$stmt_check = $conn->prepare($sql_check);
$stmt_check->bind_param("s", $email);
$stmt_check->execute();
$stmt_check->store_result();
if ($stmt_check->num_rows > 0) {
    $_SESSION['error'] = "El correo electrónico ya está registrado. Inicia sesión.";
    $stmt_check->close();
    header("Location: register.php");
    exit;
}
$stmt_check->close();

// Obtener id_rol según tipo
$sql_rol = "SELECT id_rol FROM roles WHERE tipo_rol = ?";
$stmt_rol = $conn->prepare($sql_rol);
$stmt_rol->bind_param("s", $rol_tipo);
$stmt_rol->execute();
$result_rol = $stmt_rol->get_result();
if ($result_rol->num_rows === 0) {
    $_SESSION['error'] = "Rol inválido.";
    header("Location: register.php");
    exit;
}
$row_rol = $result_rol->fetch_assoc();
$id_rol = $row_rol['id_rol'];
$stmt_rol->close();

// Hash de contraseña
$password_hash = password_hash($password, PASSWORD_DEFAULT);

// Insertar usuario
$sql_insert = "INSERT INTO usuarios (nombre, apellido, email, password, id_rol, telefono, id_estado_usuario) VALUES (?, ?, ?, ?, ?, ?, 1)";
$stmt_insert = $conn->prepare($sql_insert);
$stmt_insert->bind_param("ssssiss", $nombre, $apellido, $email, $password_hash, $id_rol, $telefono, $ciudad);

if (!$stmt_insert->execute()) {
    $_SESSION['error'] = "Error al crear el usuario. Intenta nuevamente.";
    $stmt_insert->close();
    header("Location: register.php");
    exit;
}

$id_usuario = $stmt_insert->insert_id;
$stmt_insert->close();

// Si es trabajador, procesar campos extra
if ($rol_tipo === 'trabajador') {
    $descripcion = trim($_POST['descripcion'] ?? '');
    $experiencia = trim($_POST['experiencia'] ?? '');
    $disponible = isset($_POST['disponible']) ? 1 : 0;
    $rubros = $_POST['rubros'] ?? [];

    // Insertar perfil trabajador
    $sql_perfil = "INSERT INTO perfiles_trabajador (id_usuario, descripcion, experiencia, disponible) VALUES (?, ?, ?, ?)";
    $stmt_perfil = $conn->prepare($sql_perfil);
    $stmt_perfil->bind_param("issi", $id_usuario, $descripcion, $experiencia, $disponible);
    if (!$stmt_perfil->execute()) {
        // Si falla, eliminar usuario para consistencia
        $conn->query("DELETE FROM usuarios WHERE id_usuario = $id_usuario");
        $_SESSION['error'] = "Error al crear el perfil de trabajador.";
        $stmt_perfil->close();
        header("Location: register.php");
        exit;
    }
    $stmt_perfil->close();

    // Asignar rubros
    if (!empty($rubros)) {
        $sql_rubro = "INSERT INTO trabajador_rubros (id_trabajador, id_rubro) VALUES (?, ?)";
        $stmt_rubro = $conn->prepare($sql_rubro);
        foreach ($rubros as $id_rubro) {
            $stmt_rubro->bind_param("ii", $id_usuario, $id_rubro);
            $stmt_rubro->execute();
        }
        $stmt_rubro->close();
    }

    // Procesar foto de perfil (opcional)
    if (isset($_FILES['foto_perfil']) && $_FILES['foto_perfil']['error'] === UPLOAD_ERR_OK) {
        $upload_dir = '../imagenes/perfiles/';
        if (!is_dir($upload_dir)) mkdir($upload_dir, 0777, true);
        $extension = pathinfo($_FILES['foto_perfil']['name'], PATHINFO_EXTENSION);
        $nombre_archivo = 'usuario_' . $id_usuario . '.' . $extension;
        $ruta_destino = $upload_dir . $nombre_archivo;
        if (move_uploaded_file($_FILES['foto_perfil']['tmp_name'], $ruta_destino)) {
            $sql_foto = "UPDATE usuarios SET foto_perfil = ? WHERE id_usuario = ?";
            $stmt_foto = $conn->prepare($sql_foto);
            $stmt_foto->bind_param("si", $ruta_destino, $id_usuario);
            $stmt_foto->execute();
            $stmt_foto->close();
        }
    }
}

$_SESSION['success'] = "¡Cuenta creada exitosamente! Ahora puedes iniciar sesión.";
header("Location: login.php");
exit;