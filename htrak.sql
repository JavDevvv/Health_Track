-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server version:               8.0.30 - MySQL Community Server - GPL
-- Server OS:                    Win64
-- HeidiSQL Version:             12.1.0.6537
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Dumping database structure for health_track
CREATE DATABASE IF NOT EXISTS `health_track` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `health_track`;

-- Dumping structure for table health_track.consultas
CREATE TABLE IF NOT EXISTS `consultas` (
  `Id_consulta` int NOT NULL AUTO_INCREMENT,
  `Id_medico` int NOT NULL,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `detalles` text COLLATE utf8mb4_general_ci,
  PRIMARY KEY (`Id_consulta`),
  KEY `Id_medico` (`Id_medico`),
  KEY `Id_paciente` (`Id_paciente`),
  CONSTRAINT `consultas_ibfk_1` FOREIGN KEY (`Id_medico`) REFERENCES `medico` (`Id_medico`),
  CONSTRAINT `consultas_ibfk_2` FOREIGN KEY (`Id_paciente`) REFERENCES `paciente` (`Id_paciente`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.consultas: ~3 rows (approximately)
INSERT INTO `consultas` (`Id_consulta`, `Id_medico`, `Id_paciente`, `fecha`, `hora`, `detalles`) VALUES
	(1, 3, 'AFTG648NJHNBVDFGS', '2025-06-10', '10:30:00', 'Consulta general por presión alta'),
	(2, 3, 'AFTG648NJHNBVDFGS', '2025-06-11', '05:30:00', 'Por alta presion'),
	(3, 2, 'KEISMFH6948463', '2025-06-15', '07:30:00', 'Muy altos datos');

-- Dumping structure for table health_track.documentos
CREATE TABLE IF NOT EXISTS `documentos` (
  `Id_medico` int NOT NULL,
  `Id_documentos` int NOT NULL AUTO_INCREMENT,
  `curp` varchar(18) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `cedula` int DEFAULT NULL,
  PRIMARY KEY (`Id_documentos`),
  KEY `Id_medico` (`Id_medico`),
  CONSTRAINT `documentos_ibfk_1` FOREIGN KEY (`Id_medico`) REFERENCES `medico` (`Id_medico`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.documentos: ~2 rows (approximately)
INSERT INTO `documentos` (`Id_medico`, `Id_documentos`, `curp`, `cedula`) VALUES
	(2, 4, 'GOML010101HDFRRL09', 1234567),
	(2, 5, 'GOML010101HDFRRL09', 1234567);

-- Dumping structure for table health_track.emergencia
CREATE TABLE IF NOT EXISTS `emergencia` (
  `Id_emergencia` int NOT NULL AUTO_INCREMENT,
  `Id_medico` int DEFAULT NULL,
  `Id_paciente` varchar(50) DEFAULT NULL,
  `Id_responsable` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `cont_emergencia` text,
  `hora` time DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  PRIMARY KEY (`Id_emergencia`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table health_track.emergencia: ~2 rows (approximately)
INSERT INTO `emergencia` (`Id_emergencia`, `Id_medico`, `Id_paciente`, `Id_responsable`, `cont_emergencia`, `hora`, `fecha`) VALUES
	(4, 2, 'PACIENTE200', NULL, '¡Emergencia! El paciente ha solicitado ayuda inmediata.', '03:21:05', '2025-08-05'),
	(5, 6, 'PACIENTE200', NULL, '¡Emergencia! El paciente ha solicitado ayuda inmediata.', '12:30:50', '2025-08-10');

-- Dumping structure for table health_track.estatus
CREATE TABLE IF NOT EXISTS `estatus` (
  `Id_estatus` int NOT NULL AUTO_INCREMENT,
  `estatuss` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`Id_estatus`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.estatus: ~2 rows (approximately)
INSERT INTO `estatus` (`Id_estatus`, `estatuss`) VALUES
	(1, 'Leido'),
	(2, 'Enviado');

-- Dumping structure for table health_track.medico
CREATE TABLE IF NOT EXISTS `medico` (
  `Id_usuario` int NOT NULL,
  `Id_medico` int NOT NULL AUTO_INCREMENT,
  `nombres` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `apellidoP` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `apellidoM` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`Id_medico`),
  KEY `Id_usuario` (`Id_usuario`),
  CONSTRAINT `medico_ibfk_1` FOREIGN KEY (`Id_usuario`) REFERENCES `usuarios` (`Id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.medico: ~4 rows (approximately)
INSERT INTO `medico` (`Id_usuario`, `Id_medico`, `nombres`, `apellidoP`, `apellidoM`, `telefono`) VALUES
	(16, 2, 'Carlos', 'Gómez', 'Hernández', '1234567890'),
	(6, 3, 'Carlos', 'Gómez', 'Hernández', '1234567890'),
	(22, 5, 'Carlos', 'Gómez', 'Hernández', '1234567890'),
	(29, 6, 'Medico', 'Medico', 'Medico', '1234567890');

-- Dumping structure for table health_track.mensajes
CREATE TABLE IF NOT EXISTS `mensajes` (
  `Id_mensaje` int NOT NULL AUTO_INCREMENT,
  `Id_medico` int NOT NULL,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `contenido_mensaje` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `hora` time DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `Id_estatus` int NOT NULL,
  `enviado_por` enum('medico','paciente') COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`Id_mensaje`),
  KEY `Id_medico` (`Id_medico`),
  KEY `Id_paciente` (`Id_paciente`),
  KEY `Id_estatus` (`Id_estatus`),
  CONSTRAINT `mensajes_ibfk_1` FOREIGN KEY (`Id_medico`) REFERENCES `medico` (`Id_medico`),
  CONSTRAINT `mensajes_ibfk_2` FOREIGN KEY (`Id_paciente`) REFERENCES `paciente` (`Id_paciente`),
  CONSTRAINT `mensajes_ibfk_3` FOREIGN KEY (`Id_estatus`) REFERENCES `estatus` (`Id_estatus`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.mensajes: ~11 rows (approximately)
INSERT INTO `mensajes` (`Id_mensaje`, `Id_medico`, `Id_paciente`, `contenido_mensaje`, `hora`, `fecha`, `Id_estatus`, `enviado_por`) VALUES
	(4, 3, 'AFTG648NJHNBVDFGS', '¿Cómo te has sentido esta semana?', '23:20:26', '2025-06-04', 1, 'medico'),
	(5, 3, 'PEJL840101LDFRZN01', '¿Cómo te has sentido esta semana?', '23:21:37', '2025-06-04', 1, 'medico'),
	(6, 2, 'IEJMNDO49582', 'Nos vemos la proxima cita', '10:49:04', '2025-06-05', 1, 'medico'),
	(7, 2, 'DFHFDHFDTYHSFH', 'Nos vemos la proxima cita', '11:29:10', '2025-06-05', 1, 'medico'),
	(8, 2, 'DFHFDHFDTYHSFH', 'Nos vemos la proxima cita', '02:52:53', '2025-08-05', 1, 'medico'),
	(10, 6, 'PACIENTE200', '¿Cómo ha estado su presión esta semana', '10:26:46', '2025-08-10', 1, 'medico'),
	(11, 6, 'PACIENTE200', 'Un poco alta, doctor. Me sentí mareado ayer', '10:27:17', '2025-08-10', 1, 'paciente'),
	(12, 6, 'PACIENTE200', 'Sí, pero comí algo salado en la noche', '10:33:33', '2025-08-10', 1, 'paciente'),
	(13, 6, 'PACIENTE200', '¿Tomó su medicamento como corresponde', '10:33:29', '2025-08-10', 1, 'medico'),
	(14, 6, 'PACIENTE200', 'Eso influye. Evite la sal y revise su dieta', '11:46:13', '2025-08-10', 1, 'medico'),
	(15, 6, 'PACIENTE200', 'Entendido. Voy a cuidarme mejor', '11:56:14', '2025-08-10', 1, 'paciente');

-- Dumping structure for table health_track.nivelesg
CREATE TABLE IF NOT EXISTS `nivelesg` (
  `Id_nivelesG` int NOT NULL AUTO_INCREMENT,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `nivel_glucosa` varchar(10) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `hora_registro` time DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL,
  PRIMARY KEY (`Id_nivelesG`),
  KEY `Id_paciente` (`Id_paciente`),
  CONSTRAINT `nivelesg_ibfk_1` FOREIGN KEY (`Id_paciente`) REFERENCES `paciente` (`Id_paciente`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.nivelesg: ~26 rows (approximately)
INSERT INTO `nivelesg` (`Id_nivelesG`, `Id_paciente`, `nivel_glucosa`, `hora_registro`, `fecha_registro`) VALUES
	(1, 'AFTG648NJHNBVDFGS', '120', '21:30:41', '2025-06-04'),
	(2, 'AFTG648NJHNBVDFGS', '140', '21:37:27', '2025-06-04'),
	(3, 'IEJMNDO49582', '200', '10:46:40', '2025-06-05'),
	(4, 'DFHFDHFDTYHSFH', '500', '11:27:32', '2025-06-05'),
	(5, 'AFTG648NJHNBVDFGS', '200', '12:06:43', '2025-08-03'),
	(6, 'AFTG648NJHNBVDFGS', '240', '12:06:47', '2025-08-03'),
	(7, 'AFTG648NJHNBVDFGS', '120', '12:06:49', '2025-08-03'),
	(8, 'AFTG648NJHNBVDFGS', '120', '12:06:53', '2025-08-03'),
	(9, 'AFTG648NJHNBVDFGS', '120', '12:11:13', '2025-08-03'),
	(10, 'AFTG648NJHNBVDFGS', '142', '12:11:19', '2025-08-03'),
	(11, 'AFTG648NJHNBVDFGS', '142', '12:11:37', '2025-08-03'),
	(12, 'PACIENTE200', '142', '13:50:12', '2025-07-03'),
	(13, 'PACIENTE200', '120', '13:50:18', '2025-06-03'),
	(14, 'PACIENTE200', '120', '13:50:20', '2025-05-03'),
	(15, 'PACIENTE200', '104', '13:50:23', '2025-08-03'),
	(16, 'PACIENTE200', '143', '13:50:26', '2025-08-03'),
	(17, 'PACIENTE200', '155', '13:50:29', '2025-08-03'),
	(18, 'PACIENTE200', '168', '14:16:30', '2025-08-03'),
	(19, 'PACIENTE200', '102', '14:20:23', '2025-08-03'),
	(20, 'PACIENTE200', '88', '14:35:45', '2025-08-03'),
	(21, 'PACIENTE200', '89', '20:57:13', '2025-08-03'),
	(22, 'PACIENTE200', '110', '21:23:25', '2025-08-03'),
	(23, 'PACIENTE200', '78', '21:26:44', '2025-08-03'),
	(24, 'PACIENTE200', '88', '21:30:26', '2025-08-03'),
	(25, 'PACIENTE200', '75', '21:31:57', '2025-08-03'),
	(26, 'PACIENTE200', '98', '21:53:35', '2025-08-03');

-- Dumping structure for table health_track.nivelesp
CREATE TABLE IF NOT EXISTS `nivelesp` (
  `Id_nivelesP` int NOT NULL AUTO_INCREMENT,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `presion_sistolica` varchar(10) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `presion_diastolica` varchar(10) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `hora_registro` time DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL,
  PRIMARY KEY (`Id_nivelesP`),
  KEY `Id_paciente` (`Id_paciente`),
  CONSTRAINT `nivelesp_ibfk_1` FOREIGN KEY (`Id_paciente`) REFERENCES `paciente` (`Id_paciente`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.nivelesp: ~17 rows (approximately)
INSERT INTO `nivelesp` (`Id_nivelesP`, `Id_paciente`, `presion_sistolica`, `presion_diastolica`, `hora_registro`, `fecha_registro`) VALUES
	(1, 'AFTG648NJHNBVDFGS', '120', '80', '21:19:18', '2025-06-04'),
	(2, 'AFTG648NJHNBVDFGS', '140', '95', '21:38:08', '2025-06-05'),
	(3, 'IEJMNDO49582', '140', '95', '10:42:31', '2025-06-06'),
	(4, 'IEJMNDO49582', '150', '70', '10:43:43', '2025-06-07'),
	(5, 'DFHFDHFDTYHSFH', '200', '100', '11:26:02', '2025-06-08'),
	(6, 'AFTG648NJHNBVDFGS', '110', '75', '15:46:36', '2025-06-09'),
	(7, 'AFTG648NJHNBVDFGS', '118', '79', '15:46:47', '2025-06-10'),
	(8, 'AFTG648NJHNBVDFGS', '145', '88', '15:46:54', '2025-06-11'),
	(9, 'PACIENTE200', '145', '88', '14:56:11', '2025-08-03'),
	(10, 'PACIENTE200', '140', '77', '14:56:19', '2025-08-03'),
	(11, 'PACIENTE200', '145', '77', '14:56:22', '2025-08-03'),
	(12, 'PACIENTE200', '186', '99', '14:56:31', '2025-08-03'),
	(13, 'PACIENTE200', '175', '85', '15:03:36', '2025-08-03'),
	(14, 'PACIENTE200', '110', '85', '20:58:27', '2025-08-03'),
	(15, 'PACIENTE200', '110', '89', '21:34:11', '2025-08-03'),
	(16, 'PACIENTE200', '110', '99', '09:56:13', '2025-08-04'),
	(17, 'PACIENTE200', '112', '78', '07:18:09', '2025-08-10');

-- Dumping structure for table health_track.notificaciones
CREATE TABLE IF NOT EXISTS `notificaciones` (
  `Id_notificaciones` int NOT NULL AUTO_INCREMENT,
  `Id_medico` int NOT NULL,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `cont_notificacion` varchar(250) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `hora` time DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  PRIMARY KEY (`Id_notificaciones`),
  KEY `Id_medico` (`Id_medico`),
  KEY `Id_paciente` (`Id_paciente`),
  CONSTRAINT `notificaciones_ibfk_1` FOREIGN KEY (`Id_medico`) REFERENCES `medico` (`Id_medico`),
  CONSTRAINT `notificaciones_ibfk_2` FOREIGN KEY (`Id_paciente`) REFERENCES `paciente` (`Id_paciente`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.notificaciones: ~3 rows (approximately)
INSERT INTO `notificaciones` (`Id_notificaciones`, `Id_medico`, `Id_paciente`, `cont_notificacion`, `hora`, `fecha`) VALUES
	(1, 2, 'JMNBI7656797765', 'Se ha registrado un valor inusual.', '00:58:46', '2025-06-05'),
	(2, 2, 'JMNBI7656797765', 'esta muy alto su glucosa.', '11:31:24', '2025-06-05'),
	(3, 2, 'JMNBI7656797765', 'esta muy alto su glucosa.', '11:59:00', '2025-06-05');

-- Dumping structure for table health_track.paciente
CREATE TABLE IF NOT EXISTS `paciente` (
  `Id_usuario` int NOT NULL,
  `Id_paciente` varchar(18) COLLATE utf8mb4_general_ci NOT NULL,
  `nombres` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `apellidoP` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `apellidoM` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `sexo` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `curp` varchar(18) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `Id_responsable` varchar(18) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `Id_medico` int DEFAULT NULL,
  PRIMARY KEY (`Id_paciente`),
  KEY `Id_usuario` (`Id_usuario`),
  KEY `Id_responsable` (`Id_responsable`),
  KEY `paciente_ibfk_medico` (`Id_medico`),
  CONSTRAINT `paciente_ibfk_1` FOREIGN KEY (`Id_usuario`) REFERENCES `usuarios` (`Id_usuario`),
  CONSTRAINT `paciente_ibfk_medico` FOREIGN KEY (`Id_medico`) REFERENCES `medico` (`Id_medico`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.paciente: ~10 rows (approximately)
INSERT INTO `paciente` (`Id_usuario`, `Id_paciente`, `nombres`, `apellidoP`, `apellidoM`, `sexo`, `curp`, `telefono`, `Id_responsable`, `Id_medico`) VALUES
	(16, 'AFTG648NJHNBVDFGS', 'Javier', 'Keme', 'Correa', NULL, 'AFTG648NJHNBVDFGS', '5555555555', NULL, NULL),
	(13, 'AFTG6548NJHNBVDFG', 'Javier', 'Keme', 'Correa', NULL, 'AFTG6548NJHNBVDFG', '5555555555', NULL, NULL),
	(15, 'DFHFDHFDTYHSFH', 'Javier', 'Keme', 'Correa', NULL, 'DFHFDHFDTYHSFH', '5555555555', NULL, NULL),
	(20, 'IEJMNDO49582', 'Jezer', 'Amlo', 'Cheinbaum', NULL, 'IEJMNDO49582', '1234567890', '5', 3),
	(17, 'JMNBI7656797765', 'Javier', 'Keme', 'Correa', NULL, 'JMNBI7656797765', '5555555555', '', NULL),
	(19, 'KEISMFH6948463', 'Juan', 'Pérez', 'López', NULL, 'KEISMFH6948463', '1234567890', '4', 2),
	(18, 'LOPJ8686HDFRZN02', 'Juan', 'Pérez', 'López', NULL, 'LOPJ8686HDFRZN02', '1234567890', '4', NULL),
	(27, 'PACIENTE200', 'Paciente', 'Edit', 'Nuevo', 'M', 'PACIENTE200', '9837522209', '5', 6),
	(5, 'PEJL840101LDFRZN01', 'Javier', 'Keme', 'Correa', NULL, 'PEJL840101LDFRZN01', '5555555555', NULL, NULL),
	(21, 'SJS837HDIC9372I', 'Jezer', 'Amlo', 'Cheinbaum', 'M', 'SJS837HDIC9372I', '1234567890', '5', 3);

-- Dumping structure for table health_track.responsable
CREATE TABLE IF NOT EXISTS `responsable` (
  `Id_responsable` varchar(50) NOT NULL DEFAULT 'AUTO_INCREMENT',
  `Id_usuario` int NOT NULL,
  `correo` varchar(255) NOT NULL,
  `nombres` varchar(255) NOT NULL,
  `apellidoP` varchar(255) NOT NULL,
  `apellidoM` varchar(255) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`Id_responsable`),
  KEY `Id_usuario` (`Id_usuario`),
  CONSTRAINT `responsable_ibfk_1` FOREIGN KEY (`Id_usuario`) REFERENCES `usuarios` (`Id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table health_track.responsable: ~2 rows (approximately)
INSERT INTO `responsable` (`Id_responsable`, `Id_usuario`, `correo`, `nombres`, `apellidoP`, `apellidoM`, `telefono`) VALUES
	('4', 14, 'nosenuevo@gmail.com', 'Julio', 'Hola', 'No', '8754962'),
	('5', 5, 'asdfasdfasdf@gmail.com', 'jasf', 'esfa', 'asdfasd', '8754962');

-- Dumping structure for table health_track.roles
CREATE TABLE IF NOT EXISTS `roles` (
  `Id_rol` char(1) COLLATE utf8mb4_general_ci NOT NULL,
  `rol` varchar(20) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`Id_rol`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.roles: ~4 rows (approximately)
INSERT INTO `roles` (`Id_rol`, `rol`) VALUES
	('1', 'Usuario'),
	('2', 'Paciente'),
	('3', 'Responsable'),
	('4', 'Medico');

-- Dumping structure for table health_track.usuarios
CREATE TABLE IF NOT EXISTS `usuarios` (
  `Id_usuario` int NOT NULL AUTO_INCREMENT,
  `correo` varchar(70) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `Id_rol` char(1) COLLATE utf8mb4_general_ci NOT NULL,
  `reset_token` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `reset_token_expires` datetime DEFAULT NULL,
  PRIMARY KEY (`Id_usuario`) USING BTREE,
  UNIQUE KEY `correo` (`correo`),
  KEY `Id_rol` (`Id_rol`),
  CONSTRAINT `usuarios_ibfk_1` FOREIGN KEY (`Id_rol`) REFERENCES `roles` (`Id_rol`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table health_track.usuarios: ~21 rows (approximately)
INSERT INTO `usuarios` (`Id_usuario`, `correo`, `password`, `Id_rol`, `reset_token`, `reset_token_expires`) VALUES
	(4, '1234@gmail.com', '$2b$10$ZKGLJKuhkPgj7rdQJDqaDOZ3R5HaDf0OOyW34SuOISyyLROC9oPiu', '2', NULL, NULL),
	(5, 'asdfasdfasdf@gmail.com', '$2b$10$ZlQsifGzOGHzPWfBihWyQ.ayob88tY41BgGUT1ZNeHyhUury3NNjO', '3', NULL, NULL),
	(6, 'kjsdfkljasdfkjlsdf@gmail.com', '$2b$10$bHv6W1Rnq8h1MD5ijkCCSezsc4NahQoPJimaxbtkp0fBiDiwoTHMa', '4', NULL, NULL),
	(12, 'regissdfgtro1@gmail.com', '$2b$10$EU86IAxaNjW1yCNnpHE4KuL7SKDMhyesJE4KCRgwdpKNS8jIJ3F3a', '2', NULL, NULL),
	(13, 'javkem04@gmail.com', '$2b$10$wWbGTJJpDsblcdTKRJEFm.LaBpUD8z8E8FDkbdMWqO0.EyOkTrSqu', '3', 'af6a1035006368e57974ad284ad4a14b7215ab6d6b4a9f30d6cb17d636568e3f', '2025-07-08 10:54:03'),
	(14, 'nosenuevo@gmail.com', '$2b$10$fZdVDLveIcUs7Nkj27cbMeOFojyQWJT6l.qLXIpCX21Hf3FI5M28K', '3', 'cced3dce9859bc498d1038fd67d368fcbd997d06b6783ffcf372229001855a03', '2025-08-03 12:52:08'),
	(15, 'nosenuevosss@gmail.com', '$2b$10$nYBQxE3Q8p4n53vyMAdBMunvUQ2BJtv0B23WFIBj3OeGm3fLTVnK6', '2', NULL, NULL),
	(16, '12345@gmail.com', '$2b$10$i7O5FENwK8IA5A4jeuC8SeSFVfJ/vg9//PdxxVoI7oAHe4Ls8H3kW', '2', NULL, NULL),
	(17, 'asfgff@gmail.com', '$2b$10$LsTeQzUKaqWxDGyrXcLFWO/7KSVvynNYKYK3F5dsImm8qafoMoibO', '2', NULL, NULL),
	(18, 'asdfasfdasdfasf@gmail.com', '$2b$10$3feu1CzVMS49jFTAD4/pBevivULdgbuXA8aeEE4qkgk8ri.kJZBA6', '2', NULL, NULL),
	(19, '14578@gmail.com', '$2b$10$wAlr135m3VEnNTsjJ6A.Y.yKHcdYk8cuJYWF0VOixBHKit4h14hDi', '2', NULL, NULL),
	(20, 'jmnbv6@gmail.com', '$2b$10$lVEg01CADDnktTp.c/4HUu9MK09ygVvdMSnAOeyodxY4lZg6abvQW', '2', NULL, NULL),
	(21, 'jkkjhjkhkjhkjh@gmail.com', '$2b$10$D4AdqXfSzzxIk8mOGKbfpOYT4WK0xW1SI3p1RiDlxqWjwk5aLuiZa', '2', NULL, NULL),
	(22, 'testing7@gmail.com', '$2b$10$snl4dur2lFfL5RyxqVntIeSfwhP53xJMq7H.Jn/NQ5AJcZEsCqNPq', '4', NULL, NULL),
	(23, 'uno@gmail.com', '$2b$10$0UMbV8blY8jqj.mhKjplWu2HIuE.FJH8w1MNTQoqs6mwW/GKyhn8u', '2', NULL, NULL),
	(24, 'test8@gmail.com', '$2b$10$CgSz1.OTY5jOXRNmETnNK.2AQ2PK6e1JiA1iYmnOhSoXxiDERrunG', '1', NULL, NULL),
	(25, 'josue@gmail.com', '$2b$10$AiVIX6BLVVTfjSQULEiuFeODY1sT3RvfTfG9E1R2zK0UoOGC11ip.', '1', NULL, NULL),
	(26, 'juan@gmail.com', '$2b$10$6dttulgzt3.G210KsSMNZeAjc1K468H3QcCZCbnJ12YFQ9N3Y9Kue', '2', NULL, NULL),
	(27, 'paciente@gmail.com', '$2b$10$JhLQ2nnWQ.lOD9HntoI0JukiwFbj8Spc9NXZkdKxxoYwK/bEb8RPS', '2', NULL, NULL),
	(28, 'responsable@gmail.com', '$2b$10$BkeLONTTy2AJybC0JAzRdOmGv87ubr1fiIeKJeCQH6d9FWQEWeMyO', '3', NULL, NULL),
	(29, 'medico@gmail.com', '$2b$10$6YFjXRQ4DwsXYiZH2eC9y.ZGhxUkIArIBqpayok.cl1zZGO/PCHQW', '4', NULL, NULL);

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
