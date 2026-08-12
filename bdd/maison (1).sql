-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 12-08-2026 a las 05:00:07
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `maison`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `calificaciones`
--

CREATE TABLE `calificaciones` (
  `id_calificacion` int(11) NOT NULL,
  `id_solicitud` int(11) NOT NULL,
  `id_calificador` int(11) NOT NULL COMMENT 'Usuario que califica',
  `id_calificado` int(11) NOT NULL COMMENT 'Usuario que recibe la calificación',
  `puntuacion` tinyint(4) NOT NULL CHECK (`puntuacion` between 1 and 5),
  `comentario` text DEFAULT NULL,
  `visible` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Admin puede ocultar',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Disparadores `calificaciones`
--
DELIMITER $$
CREATE TRIGGER `trg_actualizar_calificacion_insert` AFTER INSERT ON `calificaciones` FOR EACH ROW BEGIN
    UPDATE perfiles_trabajador
    SET
        calificacion_promedio = (
            SELECT ROUND(AVG(puntuacion), 2)
            FROM calificaciones
            WHERE id_calificado = NEW.id_calificado
              AND visible = 1
        ),
        total_reseñas = (
            SELECT COUNT(*)
            FROM calificaciones
            WHERE id_calificado = NEW.id_calificado
              AND visible = 1
        )
    WHERE id_usuario = NEW.id_calificado;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_actualizar_calificacion_update` AFTER UPDATE ON `calificaciones` FOR EACH ROW BEGIN
    IF OLD.visible != NEW.visible THEN
        UPDATE perfiles_trabajador
        SET
            calificacion_promedio = (
                SELECT ROUND(AVG(puntuacion), 2)
                FROM calificaciones
                WHERE id_calificado = NEW.id_calificado
                  AND visible = 1
            ),
            total_reseñas = (
                SELECT COUNT(*)
                FROM calificaciones
                WHERE id_calificado = NEW.id_calificado
                  AND visible = 1
            )
        WHERE id_usuario = NEW.id_calificado;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `conversaciones`
--

CREATE TABLE `conversaciones` (
  `id_conversacion` int(11) NOT NULL,
  `id_solicitud` int(11) NOT NULL,
  `id_postulacion` int(11) DEFAULT NULL COMMENT 'Postulación aceptada que origina el chat',
  `id_cliente` int(11) NOT NULL,
  `id_trabajador` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado_mensaje`
--

CREATE TABLE `estado_mensaje` (
  `id_estado_mensaje` int(11) NOT NULL,
  `tipo_estado` enum('enviado','entregado','leido','eliminado') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estado_mensaje`
--

INSERT INTO `estado_mensaje` (`id_estado_mensaje`, `tipo_estado`) VALUES
(1, 'enviado'),
(2, 'entregado'),
(3, 'leido'),
(4, 'eliminado');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado_postulacion`
--

CREATE TABLE `estado_postulacion` (
  `id_estado_postulacion` int(11) NOT NULL,
  `tipo_estado` enum('pendiente','aceptada','cancelada','retirada','rechazada') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estado_postulacion`
--

INSERT INTO `estado_postulacion` (`id_estado_postulacion`, `tipo_estado`) VALUES
(1, 'pendiente'),
(2, 'aceptada'),
(3, 'cancelada'),
(4, 'retirada'),
(5, 'rechazada');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado_rubro`
--

CREATE TABLE `estado_rubro` (
  `id_estado_rubro` int(11) NOT NULL,
  `tipo_estado` enum('activo','inactivo') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estado_rubro`
--

INSERT INTO `estado_rubro` (`id_estado_rubro`, `tipo_estado`) VALUES
(1, 'activo'),
(2, 'inactivo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado_solicitudes`
--

CREATE TABLE `estado_solicitudes` (
  `id_estado_solicitud` int(11) NOT NULL,
  `tipo_estado_solicitudes` enum('abierta','en_revision','en_progreso','finalizada','cancelada') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estado_solicitudes`
--

INSERT INTO `estado_solicitudes` (`id_estado_solicitud`, `tipo_estado_solicitudes`) VALUES
(1, 'abierta'),
(2, 'en_revision'),
(3, 'en_progreso'),
(4, 'finalizada'),
(5, 'cancelada');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado_usuario`
--

CREATE TABLE `estado_usuario` (
  `id_estado_usuario` int(11) NOT NULL,
  `tipo_estado` enum('activo','inactivo') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estado_usuario`
--

INSERT INTO `estado_usuario` (`id_estado_usuario`, `tipo_estado`) VALUES
(1, 'activo'),
(2, 'inactivo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `mensajes`
--

CREATE TABLE `mensajes` (
  `id_mensaje` int(11) NOT NULL,
  `id_conversacion` int(11) NOT NULL,
  `id_remitente` int(11) NOT NULL,
  `contenido` text NOT NULL,
  `id_estado_mensaje` int(11) NOT NULL DEFAULT 1,
  `fecha_lectura` datetime DEFAULT NULL COMMENT 'Fecha y hora en que el destinatario leyó el mensaje',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificaciones`
--

CREATE TABLE `notificaciones` (
  `id_notificacion` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `id_tipo_notificacion` int(11) NOT NULL,
  `titulo` varchar(200) NOT NULL,
  `contenido` text DEFAULT NULL,
  `leida` tinyint(1) NOT NULL DEFAULT 0,
  `referencia_id` int(11) DEFAULT NULL COMMENT 'ID del mensaje, reseña o solicitud relacionada',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `perfiles_trabajador`
--

CREATE TABLE `perfiles_trabajador` (
  `id_perfil_trabajador` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `descripcion` text DEFAULT NULL COMMENT 'Sección "Sobre mí"',
  `experiencia` text DEFAULT NULL COMMENT 'Trayectoria laboral',
  `disponible` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1=disponible, 0=no disponible',
  `calificacion_promedio` decimal(3,2) NOT NULL DEFAULT 0.00,
  `total_reseñas` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `postulaciones`
--

CREATE TABLE `postulaciones` (
  `id_postulacion` int(11) NOT NULL,
  `id_solicitud` int(11) NOT NULL,
  `id_trabajador` int(11) NOT NULL,
  `mensaje` text NOT NULL COMMENT 'Mensaje/cotización del trabajador',
  `id_estado_postulacion` int(11) NOT NULL DEFAULT 1,
  `fecha_rechazo` datetime DEFAULT NULL COMMENT 'Fecha en que el cliente rechazó esta postulación',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `roles`
--

CREATE TABLE `roles` (
  `id_rol` int(11) NOT NULL,
  `tipo_rol` enum('cliente','trabajador','admin') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `roles`
--

INSERT INTO `roles` (`id_rol`, `tipo_rol`) VALUES
(1, 'cliente'),
(2, 'trabajador'),
(3, 'admin');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rubros`
--

CREATE TABLE `rubros` (
  `id_rubro` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `id_estado_rubro` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `rubros`
--

INSERT INTO `rubros` (`id_rubro`, `nombre`, `descripcion`, `id_estado_rubro`, `created_at`) VALUES
(1, 'Plomería', 'Instalación y reparación de cañerías, griferías y sistemas de agua', 1, '2026-07-24 16:22:42'),
(2, 'Electricidad', 'Instalaciones eléctricas, reparaciones y mantenimiento', 1, '2026-07-24 16:22:42'),
(3, 'Pintura', 'Pintura de interiores, exteriores y trabajos de terminación', 1, '2026-07-24 16:22:42'),
(4, 'Carpintería', 'Fabricación y reparación de muebles y estructuras de madera', 1, '2026-07-24 16:22:42'),
(5, 'Limpieza', 'Limpieza general de hogares y espacios', 1, '2026-07-24 16:22:42'),
(6, 'Jardinería', 'Mantenimiento de jardines y espacios verdes', 1, '2026-07-24 16:22:42'),
(7, 'Albañilería', 'Construcción y refacciones generales', 1, '2026-07-24 16:22:42'),
(8, 'Herrería', 'Trabajos en metal, rejas y estructuras', 1, '2026-07-24 16:22:42'),
(9, 'Climatización', 'Instalación y mantenimiento de aires acondicionados y calefacción', 1, '2026-07-24 16:22:42'),
(10, 'Otro', 'Otros servicios no clasificados', 1, '2026-07-24 16:22:42');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `solicitudes`
--

CREATE TABLE `solicitudes` (
  `id_solicitud` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_rubro` int(11) NOT NULL,
  `titulo` varchar(200) NOT NULL,
  `descripcion` text NOT NULL,
  `ubicacion` varchar(200) DEFAULT NULL,
  `presupuesto_min` decimal(10,2) DEFAULT NULL COMMENT 'Presupuesto mínimo estimado',
  `presupuesto_max` decimal(10,2) DEFAULT NULL COMMENT 'Presupuesto máximo estimado',
  `moneda` enum('ARS','USD','EUR') DEFAULT 'ARS' COMMENT 'Moneda del presupuesto',
  `fecha_requerida` date DEFAULT NULL COMMENT 'Fecha en que el cliente necesita el servicio',
  `hora_requerida` time DEFAULT NULL COMMENT 'Hora preferida para el servicio',
  `id_estado_solicitud` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `solicitud_imagenes`
--

CREATE TABLE `solicitud_imagenes` (
  `id_solicitud_imagen` int(11) NOT NULL,
  `id_solicitud` int(11) NOT NULL,
  `ruta_imagen` varchar(255) NOT NULL,
  `orden` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipo_notificacion`
--

CREATE TABLE `tipo_notificacion` (
  `id_tipo_notificacion` int(11) NOT NULL,
  `nombre_tipo` enum('mensaje','reseña','solicitud','sistema') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `tipo_notificacion`
--

INSERT INTO `tipo_notificacion` (`id_tipo_notificacion`, `nombre_tipo`) VALUES
(1, 'mensaje'),
(2, 'reseña'),
(3, 'solicitud'),
(4, 'sistema');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `trabajador_rubros`
--

CREATE TABLE `trabajador_rubros` (
  `id_trabajador_rubro` int(11) NOT NULL,
  `id_trabajador` int(11) NOT NULL,
  `id_rubro` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `apellido` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL COMMENT 'Hash bcrypt',
  `id_rol` int(11) NOT NULL,
  `foto_perfil` varchar(255) DEFAULT NULL COMMENT 'Ruta relativa de la imagen',
  `telefono` varchar(20) NOT NULL,
  `latitud` decimal(10,8) DEFAULT NULL,
  `longitud` decimal(11,8) DEFAULT NULL,
  `id_estado_usuario` int(11) NOT NULL,
  `ultimo_acceso` datetime DEFAULT NULL COMMENT 'Última vez que el usuario interactuó',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nombre`, `apellido`, `email`, `password`, `id_rol`, `foto_perfil`, `telefono`, `latitud`, `longitud`, `id_estado_usuario`, `ultimo_acceso`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'Home', 'admin@home.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 3, NULL, '0000000000', NULL, NULL, 1, NULL, '2026-07-24 13:22:42', '2026-07-24 13:22:42');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_postulaciones_aceptadas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_postulaciones_aceptadas` (
`id_postulacion` int(11)
,`id_solicitud` int(11)
,`mensaje` text
,`fecha_postulacion` datetime
,`id_trabajador` int(11)
,`nombre` varchar(100)
,`apellido` varchar(100)
,`foto_perfil` varchar(255)
,`telefono` varchar(20)
,`calificacion_promedio` decimal(3,2)
,`solicitud_titulo` varchar(200)
,`solicitud_ubicacion` varchar(200)
,`id_estado_solicitud` int(11)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_postulaciones_pendientes`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_postulaciones_pendientes` (
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_postulaciones_rechazadas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_postulaciones_rechazadas` (
`id_postulacion` int(11)
,`id_solicitud` int(11)
,`mensaje` text
,`fecha_postulacion` datetime
,`fecha_rechazo` datetime
,`id_trabajador` int(11)
,`nombre` varchar(100)
,`apellido` varchar(100)
,`foto_perfil` varchar(255)
,`calificacion_promedio` decimal(3,2)
,`total_reseñas` int(11)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_solicitudes_disponibles`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_solicitudes_disponibles` (
`id_solicitud` int(11)
,`titulo` varchar(200)
,`descripcion` text
,`ubicacion` varchar(200)
,`presupuesto_min` decimal(10,2)
,`presupuesto_max` decimal(10,2)
,`moneda` enum('ARS','USD','EUR')
,`fecha_requerida` date
,`hora_requerida` time
,`estado` enum('abierta','en_revision','en_progreso','finalizada','cancelada')
,`created_at` datetime
,`rubro` varchar(50)
,`cliente_nombre` varchar(100)
,`cliente_apellido` varchar(100)
,`total_postulaciones_activas` bigint(21)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_trabajadores`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_trabajadores` (
);

-- --------------------------------------------------------

--
-- Estructura para la vista `v_postulaciones_aceptadas`
--
DROP TABLE IF EXISTS `v_postulaciones_aceptadas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_postulaciones_aceptadas`  AS SELECT `p`.`id_postulacion` AS `id_postulacion`, `p`.`id_solicitud` AS `id_solicitud`, `p`.`mensaje` AS `mensaje`, `p`.`created_at` AS `fecha_postulacion`, `u`.`id_usuario` AS `id_trabajador`, `u`.`nombre` AS `nombre`, `u`.`apellido` AS `apellido`, `u`.`foto_perfil` AS `foto_perfil`, `u`.`telefono` AS `telefono`, `pt`.`calificacion_promedio` AS `calificacion_promedio`, `s`.`titulo` AS `solicitud_titulo`, `s`.`ubicacion` AS `solicitud_ubicacion`, `s`.`id_estado_solicitud` AS `id_estado_solicitud` FROM (((`postulaciones` `p` join `usuarios` `u` on(`p`.`id_trabajador` = `u`.`id_usuario`)) left join `perfiles_trabajador` `pt` on(`u`.`id_usuario` = `pt`.`id_usuario`)) join `solicitudes` `s` on(`p`.`id_solicitud` = `s`.`id_solicitud`)) WHERE `p`.`id_estado_postulacion` = 2 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_postulaciones_pendientes`
--
DROP TABLE IF EXISTS `v_postulaciones_pendientes`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_postulaciones_pendientes`  AS SELECT `p`.`id_postulacion` AS `id_postulacion`, `p`.`id_solicitud` AS `id_solicitud`, `p`.`mensaje` AS `mensaje`, `p`.`created_at` AS `fecha_postulacion`, `u`.`id_usuario` AS `id_trabajador`, `u`.`nombre` AS `nombre`, `u`.`apellido` AS `apellido`, `u`.`foto_perfil` AS `foto_perfil`, `u`.`ciudad` AS `ciudad`, `pt`.`calificacion_promedio` AS `calificacion_promedio`, `pt`.`total_reseñas` AS `total_reseñas` FROM ((`postulaciones` `p` join `usuarios` `u` on(`p`.`id_trabajador` = `u`.`id_usuario`)) left join `perfiles_trabajador` `pt` on(`u`.`id_usuario` = `pt`.`id_usuario`)) WHERE `p`.`id_estado_postulacion` = 1 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_postulaciones_rechazadas`
--
DROP TABLE IF EXISTS `v_postulaciones_rechazadas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_postulaciones_rechazadas`  AS SELECT `p`.`id_postulacion` AS `id_postulacion`, `p`.`id_solicitud` AS `id_solicitud`, `p`.`mensaje` AS `mensaje`, `p`.`created_at` AS `fecha_postulacion`, `p`.`fecha_rechazo` AS `fecha_rechazo`, `u`.`id_usuario` AS `id_trabajador`, `u`.`nombre` AS `nombre`, `u`.`apellido` AS `apellido`, `u`.`foto_perfil` AS `foto_perfil`, `pt`.`calificacion_promedio` AS `calificacion_promedio`, `pt`.`total_reseñas` AS `total_reseñas` FROM ((`postulaciones` `p` join `usuarios` `u` on(`p`.`id_trabajador` = `u`.`id_usuario`)) left join `perfiles_trabajador` `pt` on(`u`.`id_usuario` = `pt`.`id_usuario`)) WHERE `p`.`id_estado_postulacion` = 5 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_solicitudes_disponibles`
--
DROP TABLE IF EXISTS `v_solicitudes_disponibles`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_solicitudes_disponibles`  AS SELECT `s`.`id_solicitud` AS `id_solicitud`, `s`.`titulo` AS `titulo`, `s`.`descripcion` AS `descripcion`, `s`.`ubicacion` AS `ubicacion`, `s`.`presupuesto_min` AS `presupuesto_min`, `s`.`presupuesto_max` AS `presupuesto_max`, `s`.`moneda` AS `moneda`, `s`.`fecha_requerida` AS `fecha_requerida`, `s`.`hora_requerida` AS `hora_requerida`, `es`.`tipo_estado_solicitudes` AS `estado`, `s`.`created_at` AS `created_at`, `r`.`nombre` AS `rubro`, `u`.`nombre` AS `cliente_nombre`, `u`.`apellido` AS `cliente_apellido`, (select count(0) from `postulaciones` `p` where `p`.`id_solicitud` = `s`.`id_solicitud` and `p`.`id_estado_postulacion` in (1,2)) AS `total_postulaciones_activas` FROM (((`solicitudes` `s` join `rubros` `r` on(`s`.`id_rubro` = `r`.`id_rubro`)) join `usuarios` `u` on(`s`.`id_cliente` = `u`.`id_usuario`)) join `estado_solicitudes` `es` on(`s`.`id_estado_solicitud` = `es`.`id_estado_solicitud`)) WHERE `es`.`tipo_estado_solicitudes` = 'abierta' ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_trabajadores`
--
DROP TABLE IF EXISTS `v_trabajadores`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_trabajadores`  AS SELECT `u`.`id_usuario` AS `id_usuario`, `u`.`nombre` AS `nombre`, `u`.`apellido` AS `apellido`, `u`.`email` AS `email`, `u`.`telefono` AS `telefono`, `u`.`ciudad` AS `ciudad`, `u`.`foto_perfil` AS `foto_perfil`, `eu`.`tipo_estado` AS `estado_usuario`, `pt`.`descripcion` AS `descripcion`, `pt`.`experiencia` AS `experiencia`, `pt`.`disponible` AS `disponible`, `pt`.`calificacion_promedio` AS `calificacion_promedio`, `pt`.`total_reseñas` AS `total_reseñas`, group_concat(`r`.`nombre` separator ', ') AS `rubros` FROM (((((`usuarios` `u` join `perfiles_trabajador` `pt` on(`u`.`id_usuario` = `pt`.`id_usuario`)) join `roles` `ro` on(`u`.`id_rol` = `ro`.`id_rol`)) join `estado_usuario` `eu` on(`u`.`id_estado_usuario` = `eu`.`id_estado_usuario`)) left join `trabajador_rubros` `tr` on(`u`.`id_usuario` = `tr`.`id_trabajador`)) left join `rubros` `r` on(`tr`.`id_rubro` = `r`.`id_rubro`)) WHERE `ro`.`tipo_rol` = 'trabajador' GROUP BY `u`.`id_usuario` ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `calificaciones`
--
ALTER TABLE `calificaciones`
  ADD PRIMARY KEY (`id_calificacion`),
  ADD UNIQUE KEY `uq_calificacion_unica` (`id_solicitud`,`id_calificador`,`id_calificado`),
  ADD KEY `idx_cal_calificado` (`id_calificado`),
  ADD KEY `idx_cal_calificador` (`id_calificador`);

--
-- Indices de la tabla `conversaciones`
--
ALTER TABLE `conversaciones`
  ADD PRIMARY KEY (`id_conversacion`),
  ADD UNIQUE KEY `uq_conv_solicitud_trabajador` (`id_solicitud`,`id_trabajador`),
  ADD KEY `idx_conv_cliente` (`id_cliente`),
  ADD KEY `idx_conv_trabajador` (`id_trabajador`),
  ADD KEY `fk_conv_postulacion` (`id_postulacion`);

--
-- Indices de la tabla `estado_mensaje`
--
ALTER TABLE `estado_mensaje`
  ADD PRIMARY KEY (`id_estado_mensaje`),
  ADD UNIQUE KEY `uq_estado_mensaje_tipo` (`tipo_estado`);

--
-- Indices de la tabla `estado_postulacion`
--
ALTER TABLE `estado_postulacion`
  ADD PRIMARY KEY (`id_estado_postulacion`),
  ADD UNIQUE KEY `uq_estado_postulacion_tipo` (`tipo_estado`);

--
-- Indices de la tabla `estado_rubro`
--
ALTER TABLE `estado_rubro`
  ADD PRIMARY KEY (`id_estado_rubro`),
  ADD UNIQUE KEY `uq_estado_rubro_tipo` (`tipo_estado`);

--
-- Indices de la tabla `estado_solicitudes`
--
ALTER TABLE `estado_solicitudes`
  ADD PRIMARY KEY (`id_estado_solicitud`),
  ADD UNIQUE KEY `uq_estado_solicitud_tipo` (`tipo_estado_solicitudes`);

--
-- Indices de la tabla `estado_usuario`
--
ALTER TABLE `estado_usuario`
  ADD PRIMARY KEY (`id_estado_usuario`),
  ADD UNIQUE KEY `uq_estado_usuario_tipo` (`tipo_estado`);

--
-- Indices de la tabla `mensajes`
--
ALTER TABLE `mensajes`
  ADD PRIMARY KEY (`id_mensaje`),
  ADD KEY `idx_msg_conversacion` (`id_conversacion`),
  ADD KEY `idx_msg_remitente` (`id_remitente`),
  ADD KEY `idx_msg_estado` (`id_estado_mensaje`);

--
-- Indices de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD PRIMARY KEY (`id_notificacion`),
  ADD KEY `idx_not_usuario` (`id_usuario`),
  ADD KEY `idx_not_leida` (`leida`),
  ADD KEY `idx_not_tipo` (`id_tipo_notificacion`);

--
-- Indices de la tabla `perfiles_trabajador`
--
ALTER TABLE `perfiles_trabajador`
  ADD PRIMARY KEY (`id_perfil_trabajador`),
  ADD UNIQUE KEY `uq_perfiles_usuario` (`id_usuario`);

--
-- Indices de la tabla `postulaciones`
--
ALTER TABLE `postulaciones`
  ADD PRIMARY KEY (`id_postulacion`),
  ADD UNIQUE KEY `uq_postulacion_unica` (`id_solicitud`,`id_trabajador`),
  ADD KEY `idx_post_estado` (`id_estado_postulacion`),
  ADD KEY `idx_post_trabajador` (`id_trabajador`);

--
-- Indices de la tabla `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id_rol`),
  ADD UNIQUE KEY `uq_roles_tipo` (`tipo_rol`);

--
-- Indices de la tabla `rubros`
--
ALTER TABLE `rubros`
  ADD PRIMARY KEY (`id_rubro`),
  ADD UNIQUE KEY `uq_rubros_nombre` (`nombre`),
  ADD KEY `idx_rubros_estado` (`id_estado_rubro`);

--
-- Indices de la tabla `solicitudes`
--
ALTER TABLE `solicitudes`
  ADD PRIMARY KEY (`id_solicitud`),
  ADD KEY `idx_solicitudes_cliente` (`id_cliente`),
  ADD KEY `idx_solicitudes_rubro` (`id_rubro`),
  ADD KEY `idx_solicitudes_estado` (`id_estado_solicitud`);

--
-- Indices de la tabla `solicitud_imagenes`
--
ALTER TABLE `solicitud_imagenes`
  ADD PRIMARY KEY (`id_solicitud_imagen`),
  ADD KEY `idx_sim_solicitud` (`id_solicitud`);

--
-- Indices de la tabla `tipo_notificacion`
--
ALTER TABLE `tipo_notificacion`
  ADD PRIMARY KEY (`id_tipo_notificacion`),
  ADD UNIQUE KEY `uq_tipo_notificacion_nombre` (`nombre_tipo`);

--
-- Indices de la tabla `trabajador_rubros`
--
ALTER TABLE `trabajador_rubros`
  ADD PRIMARY KEY (`id_trabajador_rubro`),
  ADD UNIQUE KEY `uq_trabajador_rubro` (`id_trabajador`,`id_rubro`),
  ADD KEY `fk_tr_rubro` (`id_rubro`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uq_usuarios_email` (`email`),
  ADD KEY `idx_usuarios_rol` (`id_rol`),
  ADD KEY `idx_usuarios_estado` (`id_estado_usuario`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `calificaciones`
--
ALTER TABLE `calificaciones`
  MODIFY `id_calificacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `conversaciones`
--
ALTER TABLE `conversaciones`
  MODIFY `id_conversacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `estado_mensaje`
--
ALTER TABLE `estado_mensaje`
  MODIFY `id_estado_mensaje` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `estado_postulacion`
--
ALTER TABLE `estado_postulacion`
  MODIFY `id_estado_postulacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `estado_rubro`
--
ALTER TABLE `estado_rubro`
  MODIFY `id_estado_rubro` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `estado_solicitudes`
--
ALTER TABLE `estado_solicitudes`
  MODIFY `id_estado_solicitud` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `estado_usuario`
--
ALTER TABLE `estado_usuario`
  MODIFY `id_estado_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `mensajes`
--
ALTER TABLE `mensajes`
  MODIFY `id_mensaje` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  MODIFY `id_notificacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `perfiles_trabajador`
--
ALTER TABLE `perfiles_trabajador`
  MODIFY `id_perfil_trabajador` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `postulaciones`
--
ALTER TABLE `postulaciones`
  MODIFY `id_postulacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `roles`
--
ALTER TABLE `roles`
  MODIFY `id_rol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `rubros`
--
ALTER TABLE `rubros`
  MODIFY `id_rubro` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `solicitudes`
--
ALTER TABLE `solicitudes`
  MODIFY `id_solicitud` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `solicitud_imagenes`
--
ALTER TABLE `solicitud_imagenes`
  MODIFY `id_solicitud_imagen` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `tipo_notificacion`
--
ALTER TABLE `tipo_notificacion`
  MODIFY `id_tipo_notificacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `trabajador_rubros`
--
ALTER TABLE `trabajador_rubros`
  MODIFY `id_trabajador_rubro` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `calificaciones`
--
ALTER TABLE `calificaciones`
  ADD CONSTRAINT `fk_cal_calificado` FOREIGN KEY (`id_calificado`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cal_calificador` FOREIGN KEY (`id_calificador`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cal_solicitud` FOREIGN KEY (`id_solicitud`) REFERENCES `solicitudes` (`id_solicitud`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `conversaciones`
--
ALTER TABLE `conversaciones`
  ADD CONSTRAINT `fk_conv_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_conv_postulacion` FOREIGN KEY (`id_postulacion`) REFERENCES `postulaciones` (`id_postulacion`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_conv_solicitud` FOREIGN KEY (`id_solicitud`) REFERENCES `solicitudes` (`id_solicitud`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_conv_trabajador` FOREIGN KEY (`id_trabajador`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `mensajes`
--
ALTER TABLE `mensajes`
  ADD CONSTRAINT `fk_msg_conversacion` FOREIGN KEY (`id_conversacion`) REFERENCES `conversaciones` (`id_conversacion`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_msg_estado` FOREIGN KEY (`id_estado_mensaje`) REFERENCES `estado_mensaje` (`id_estado_mensaje`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_msg_remitente` FOREIGN KEY (`id_remitente`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD CONSTRAINT `fk_not_tipo` FOREIGN KEY (`id_tipo_notificacion`) REFERENCES `tipo_notificacion` (`id_tipo_notificacion`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_not_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `perfiles_trabajador`
--
ALTER TABLE `perfiles_trabajador`
  ADD CONSTRAINT `fk_perfiles_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `postulaciones`
--
ALTER TABLE `postulaciones`
  ADD CONSTRAINT `fk_post_estado` FOREIGN KEY (`id_estado_postulacion`) REFERENCES `estado_postulacion` (`id_estado_postulacion`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_post_solicitud` FOREIGN KEY (`id_solicitud`) REFERENCES `solicitudes` (`id_solicitud`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_post_trabajador` FOREIGN KEY (`id_trabajador`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `rubros`
--
ALTER TABLE `rubros`
  ADD CONSTRAINT `fk_rubros_estado` FOREIGN KEY (`id_estado_rubro`) REFERENCES `estado_rubro` (`id_estado_rubro`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `solicitudes`
--
ALTER TABLE `solicitudes`
  ADD CONSTRAINT `fk_sol_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sol_estado` FOREIGN KEY (`id_estado_solicitud`) REFERENCES `estado_solicitudes` (`id_estado_solicitud`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sol_rubro` FOREIGN KEY (`id_rubro`) REFERENCES `rubros` (`id_rubro`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `solicitud_imagenes`
--
ALTER TABLE `solicitud_imagenes`
  ADD CONSTRAINT `fk_sim_solicitud` FOREIGN KEY (`id_solicitud`) REFERENCES `solicitudes` (`id_solicitud`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `trabajador_rubros`
--
ALTER TABLE `trabajador_rubros`
  ADD CONSTRAINT `fk_tr_rubro` FOREIGN KEY (`id_rubro`) REFERENCES `rubros` (`id_rubro`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_tr_trabajador` FOREIGN KEY (`id_trabajador`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_estado` FOREIGN KEY (`id_estado_usuario`) REFERENCES `estado_usuario` (`id_estado_usuario`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_usuarios_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
