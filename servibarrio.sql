-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 14-12-2025 a las 05:53:48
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
-- Base de datos: `servibarrio`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `servicios`
--

CREATE TABLE `servicios` (
  `id` int(11) NOT NULL,
  `servicio` varchar(100) NOT NULL,
  `trabajo` text NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `direccion` varchar(255) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `tecnico_id` int(11) DEFAULT NULL,
  `estado` enum('pendiente','asignado','en_proceso','completado','cancelado') NOT NULL DEFAULT 'pendiente',
  `comentario_admin` text DEFAULT NULL,
  `comentario_tecnico` text DEFAULT NULL,
  `fecha_inicio` datetime DEFAULT NULL,
  `fecha_finalizacion` datetime DEFAULT NULL,
  `fecha_actualizacion` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `servicios`
--

INSERT INTO `servicios` (`id`, `servicio`, `trabajo`, `fecha`, `hora`, `direccion`, `usuario_id`, `tecnico_id`, `estado`, `comentario_admin`, `comentario_tecnico`, `fecha_inicio`, `fecha_finalizacion`, `fecha_actualizacion`, `created_at`) VALUES
(1, 'Plomería', 'Reparación de tubería rota en el baño principal', '2024-12-15', '10:00:00', 'Calle 45 #23-10, Soacha', 4, NULL, 'pendiente', NULL, NULL, NULL, NULL, NULL, '2025-12-13 05:21:53'),
(2, 'Electricidad', 'Instalación de tomas adicionales en cocina', '2024-12-16', '14:00:00', 'Carrera 30 #15-20, Bogotá', 4, NULL, 'pendiente', NULL, NULL, NULL, NULL, NULL, '2025-12-13 05:21:53'),
(3, 'Plomería', 'Destape de desagüe en lavadero', '2024-12-14', '09:00:00', 'Avenida 68 #42-15, Soacha', 4, 2, 'asignado', NULL, NULL, NULL, NULL, '2025-12-13 00:21:57', '2025-12-13 05:21:53'),
(4, 'Carpintería', 'Reparación de puerta principal', '2024-12-17', '11:00:00', 'Transversal 12 #8-45, Bogotá', 4, 2, 'en_proceso', NULL, NULL, '2025-12-13 00:21:58', NULL, '2025-12-13 00:21:58', '2025-12-13 05:21:53'),
(5, 'Electricidad', 'Cambio de luminarias en sala', '2024-12-13', '15:30:00', 'Calle 80 #50-23, Bogotá', 4, 2, 'completado', NULL, 'Trabajo completado exitosamente. Se instalaron 6 luminarias LED.', '2024-12-13 15:30:00', '2024-12-13 17:00:00', '2025-12-13 00:21:59', '2025-12-13 05:21:53'),
(6, 'Mecánica', 'llantas', '2026-01-01', '00:25:00', 'calle 1', 2, NULL, 'pendiente', NULL, NULL, NULL, NULL, NULL, '2025-12-13 05:23:46'),
(7, 'Carpintería', 'mesa', '2025-12-09', '00:29:00', 'calle 3', 2, NULL, 'pendiente', NULL, NULL, NULL, NULL, NULL, '2025-12-13 05:27:18');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `correo` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `rol` enum('cliente','tecnico','admin') NOT NULL DEFAULT 'cliente',
  `especialidad` varchar(100) DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `correo`, `password`, `telefono`, `rol`, `especialidad`, `activo`, `created_at`) VALUES
(1, 'Administrador', 'admin@servibarrio.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '3001234567', 'admin', NULL, 1, '2025-12-13 05:21:48'),
(2, 'Carlos Técnico', 'tecnico1@servibarrio.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '3009876543', 'tecnico', 'Plomería, Electricidad, Carpintería', 1, '2025-12-13 05:21:48'),
(3, 'María Fontanera', 'tecnico2@servibarrio.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '3007654321', 'tecnico', 'Plomería, Gasfitería', 1, '2025-12-13 05:21:48'),
(4, 'Juan Cliente', 'cliente@test.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '3005551234', 'cliente', NULL, 1, '2025-12-13 05:21:48'),
(5, 'Darley', 'Fernando@gmail.com', '$2y$10$O0pPmhCrC/cYe0k8FpkYferWRjXUCE/f5A1Yf79agR4TEFa3sCdHW', '3145672083', 'cliente', '', 1, '2025-12-13 13:23:17'),
(6, 'Admin Sistema', 'admin@admin.com', '$2y$10$726e/p4Feymz/zu/DfPsz.EE9mJwjuEyCd34k7GeYp.p.L2GU6cs6', '3001234567', 'admin', NULL, 1, '2025-12-13 13:28:09');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `servicios`
--
ALTER TABLE `servicios`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_usuario` (`usuario_id`),
  ADD KEY `idx_tecnico` (`tecnico_id`),
  ADD KEY `idx_estado` (`estado`),
  ADD KEY `idx_fecha` (`fecha`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `correo_unique` (`correo`),
  ADD KEY `idx_rol` (`rol`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `servicios`
--
ALTER TABLE `servicios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
