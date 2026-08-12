<?php
include '../config/conexion.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: login.php");
    exit;
}

$email = trim($_POST['email'] ?? '');
$password = $_POST['password'] ?? '';
$rol_tipo = $_POST['rol_seleccionado'] ?? 'cliente';

if (empty($email) || empty($password)) {
    $_SESSION['error'] = "Por favor, completa todos los campos.";
    header("Location: login.php");
    exit;
}

// Obtener el id_rol según el tipo seleccionado
$sql_rol = "SELECT id_rol FROM roles WHERE tipo_rol = ?";
$stmt_rol = $conn->prepare($sql_rol);
$stmt_rol->bind_param("s", $rol_tipo);
$stmt_rol->execute();
$result_rol = $stmt_rol->get_result();
if ($result_rol->num_rows === 0) {
    $_SESSION['error'] = "Rol inválido.";
    header("Location: login.php");
    exit;
}
$row_rol = $result_rol->fetch_assoc();
$id_rol = $row_rol['id_rol'];
$stmt_rol->close();

// Buscar usuario por email y rol
$sql = "SELECT id_usuario, nombre, apellido, password, id_rol, id_estado_usuario FROM usuarios WHERE email = ? AND id_rol = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("si", $email, $id_rol);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $_SESSION['error'] = "El correo no está registrado como $rol_tipo o la contraseña es incorrecta.";
    $stmt->close();
    header("Location: login.php");
    exit;
}

$usuario = $result->fetch_assoc();
$stmt->close();

// Verificar contraseña
if (!password_verify($password, $usuario['password'])) {
    $_SESSION['error'] = "Contraseña incorrecta.";
    header("Location: login.php");
    exit;
}

// Verificar estado activo
if ($usuario['id_estado_usuario'] != 1) {
    $_SESSION['error'] = "Tu cuenta está inactiva. Contacta al administrador.";
    header("Location: login.php");
    exit;
}

// Iniciar sesión
$_SESSION['usuario_id'] = $usuario['id_usuario'];
$_SESSION['nombre'] = $usuario['nombre'];
$_SESSION['apellido'] = $usuario['apellido'];
$_SESSION['id_rol'] = $usuario['id_rol'];

// Actualizar último acceso
$sql_update = "UPDATE usuarios SET ultimo_acceso = NOW() WHERE id_usuario = ?";
$stmt_update = $conn->prepare($sql_update);
$stmt_update->bind_param("i", $usuario['id_usuario']);
$stmt_update->execute();
$stmt_update->close();

// Redirigir según rol (obtenemos el nombre del rol desde la BD)
$sql_rol_nombre = "SELECT tipo_rol FROM roles WHERE id_rol = ?";
$stmt_rol_nombre = $conn->prepare($sql_rol_nombre);
$stmt_rol_nombre->bind_param("i", $usuario['id_rol']);
$stmt_rol_nombre->execute();
$result_rol_nombre = $stmt_rol_nombre->get_result();
$row_rol_nombre = $result_rol_nombre->fetch_assoc();
$nombre_rol = $row_rol_nombre['tipo_rol'];
$stmt_rol_nombre->close();

if ($nombre_rol === 'cliente') {
    header("Location: ../dashboard_cliente.php");
} elseif ($nombre_rol === 'trabajador') {
    header("Location: ../dashboard_trabajador.php");
} else {
    header("Location: ../admin/");
}
exit;