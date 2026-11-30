-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: jardineria_staging
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `etl_control_carga`
--

DROP TABLE IF EXISTS `etl_control_carga`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `etl_control_carga` (
  `id_lote` int NOT NULL AUTO_INCREMENT,
  `fecha_inicio` datetime NOT NULL,
  `fecha_fin` datetime DEFAULT NULL,
  `estado` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_lote`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `etl_control_carga`
--

LOCK TABLES `etl_control_carga` WRITE;
/*!40000 ALTER TABLE `etl_control_carga` DISABLE KEYS */;
/*!40000 ALTER TABLE `etl_control_carga` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `etl_log`
--

DROP TABLE IF EXISTS `etl_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `etl_log` (
  `id_log` int NOT NULL AUTO_INCREMENT,
  `fecha_hora` datetime DEFAULT CURRENT_TIMESTAMP,
  `etapa` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `objeto` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `verificacion` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor_esperado` bigint DEFAULT NULL,
  `valor_obtenido` bigint DEFAULT NULL,
  `resultado` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_log`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `etl_log`
--

LOCK TABLES `etl_log` WRITE;
/*!40000 ALTER TABLE `etl_log` DISABLE KEYS */;
INSERT INTO `etl_log` VALUES (1,'2026-11-22 16:12:11','TRANSFORMACION','stg_oficina','Limpieza TRIM/NULLIF: filas modificadas',NULL,0,'INFO'),(2,'2026-11-22 16:12:11','TRANSFORMACION','stg_empleado','Limpieza TRIM/NULLIF: filas modificadas',NULL,0,'INFO'),(3,'2026-11-22 16:12:11','TRANSFORMACION','stg_categoria_producto','Limpieza TRIM: filas modificadas',NULL,0,'INFO'),(4,'2026-11-22 16:12:11','TRANSFORMACION','stg_cliente','Limpieza TRIM/NULLIF: filas modificadas',NULL,0,'INFO'),(5,'2026-11-22 16:12:11','TRANSFORMACION','stg_producto','Limpieza TRIM/NULLIF: filas modificadas',NULL,0,'INFO'),(6,'2026-11-22 16:12:11','TRANSFORMACION','stg_detalle_pedido','Limpieza TRIM: filas modificadas',NULL,0,'INFO'),(7,'2026-11-22 16:12:11','TRANSFORMACION','stg_pedido','Limpieza TRIM: filas modificadas',NULL,0,'INFO'),(8,'2026-11-22 16:12:12','NORMALIZAR','stg_cliente','Normalización de país: filas modificadas',NULL,0,'INFO'),(9,'2026-11-22 16:12:12','NORMALIZAR','stg_oficina','Normalización de país: filas modificadas',NULL,0,'INFO'),(10,'2026-11-22 16:12:12','DUPLICADOS','stg_cliente','Clientes duplicados descartados (ID <> ID canónico)',NULL,0,'INFO'),(11,'2026-11-22 16:12:14','CARGA','dim_cliente','Filas = clientes únicos en staging',0,0,'OK'),(12,'2026-11-22 16:12:14','CARGA','dim_producto','Filas = productos en staging',0,0,'OK'),(13,'2026-11-22 16:12:14','CARGA','dim_empleado','Filas = empleados en staging',0,0,'OK'),(14,'2026-11-22 16:12:14','CARGA','dim_estado_pedido','Filas = estados distintos en staging',0,0,'OK'),(15,'2026-11-22 16:12:14','CARGA','dim_tiempo','Todas las fechas de pedido/entrega existen en la dimensión (fechas sin dimensión = 0)',0,0,'OK'),(16,'2026-11-22 16:12:14','CARGA','fact_ventas','Filas = líneas de detalle de staging',0,0,'OK'),(17,'2026-11-22 16:12:14','CARGA','fact_ventas','Suma de cantidad = staging',NULL,NULL,'ERROR'),(18,'2026-11-22 16:12:14','CARGA','fact_ventas','Suma de importe_venta = staging (redondeado)',NULL,NULL,'ERROR'),(19,'2026-11-22 16:12:14','CARGA','fact_ventas','Pedidos distintos con detalle = staging',0,0,'OK'),(20,'2026-11-22 16:12:14','CARGA','fact_ventas','Cliente duplicado reasignado: líneas sin cliente válido',0,0,'OK'),(21,'2026-11-22 16:12:14','CARGA','fact_ventas','Identidad contable: importe_venta - costo_total = margen (filas incoherentes)',0,0,'OK');
/*!40000 ALTER TABLE `etl_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `map_cliente_canonico`
--

DROP TABLE IF EXISTS `map_cliente_canonico`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `map_cliente_canonico` (
  `id_cliente` int NOT NULL,
  `id_canonico` int DEFAULT NULL,
  PRIMARY KEY (`id_cliente`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `map_cliente_canonico`
--

LOCK TABLES `map_cliente_canonico` WRITE;
/*!40000 ALTER TABLE `map_cliente_canonico` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_cliente_canonico` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `map_pais`
--

DROP TABLE IF EXISTS `map_pais`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `map_pais` (
  `pais_origen` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pais_normalizado` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`pais_origen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `map_pais`
--

LOCK TABLES `map_pais` WRITE;
/*!40000 ALTER TABLE `map_pais` DISABLE KEYS */;
INSERT INTO `map_pais` VALUES ('Australia','Australia'),('EEUU','EEUU'),('España','España'),('France','Francia'),('Francia','Francia'),('Inglaterra','Reino Unido'),('Japón','Japón'),('Spain','España'),('United Kingdom','Reino Unido'),('USA','EEUU');
/*!40000 ALTER TABLE `map_pais` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `map_pedido_calidad`
--

DROP TABLE IF EXISTS `map_pedido_calidad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `map_pedido_calidad` (
  `id_pedido` int NOT NULL,
  `calidad_fecha` varchar(25) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`id_pedido`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `map_pedido_calidad`
--

LOCK TABLES `map_pedido_calidad` WRITE;
/*!40000 ALTER TABLE `map_pedido_calidad` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_pedido_calidad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_categoria_producto`
--

DROP TABLE IF EXISTS `stg_categoria_producto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_categoria_producto` (
  `Id_Categoria` int DEFAULT NULL,
  `Desc_Categoria` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_categoria_producto`
--

LOCK TABLES `stg_categoria_producto` WRITE;
/*!40000 ALTER TABLE `stg_categoria_producto` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_categoria_producto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_cliente`
--

DROP TABLE IF EXISTS `stg_cliente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_cliente` (
  `ID_cliente` int DEFAULT NULL,
  `nombre_cliente` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciudad` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `region` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pais` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ID_empleado_rep_ventas` int DEFAULT NULL,
  `limite_credito` decimal(15,2) DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_cliente`
--

LOCK TABLES `stg_cliente` WRITE;
/*!40000 ALTER TABLE `stg_cliente` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_cliente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_detalle_pedido`
--

DROP TABLE IF EXISTS `stg_detalle_pedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_detalle_pedido` (
  `ID_pedido` int DEFAULT NULL,
  `ID_producto` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cantidad` int DEFAULT NULL,
  `precio_unidad` decimal(15,2) DEFAULT NULL,
  `numero_linea` smallint DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_detalle_pedido`
--

LOCK TABLES `stg_detalle_pedido` WRITE;
/*!40000 ALTER TABLE `stg_detalle_pedido` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_detalle_pedido` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_empleado`
--

DROP TABLE IF EXISTS `stg_empleado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_empleado` (
  `ID_empleado` int DEFAULT NULL,
  `nombre` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apellido1` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apellido2` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ID_oficina` int DEFAULT NULL,
  `ID_jefe` int DEFAULT NULL,
  `puesto` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_empleado`
--

LOCK TABLES `stg_empleado` WRITE;
/*!40000 ALTER TABLE `stg_empleado` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_empleado` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_oficina`
--

DROP TABLE IF EXISTS `stg_oficina`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_oficina` (
  `ID_oficina` int DEFAULT NULL,
  `Descripcion` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciudad` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pais` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `region` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_oficina`
--

LOCK TABLES `stg_oficina` WRITE;
/*!40000 ALTER TABLE `stg_oficina` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_oficina` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_pago`
--

DROP TABLE IF EXISTS `stg_pago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_pago` (
  `ID_cliente` int DEFAULT NULL,
  `forma_pago` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_transaccion` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_pago` date DEFAULT NULL,
  `total` decimal(15,2) DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_pago`
--

LOCK TABLES `stg_pago` WRITE;
/*!40000 ALTER TABLE `stg_pago` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_pago` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_pedido`
--

DROP TABLE IF EXISTS `stg_pedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_pedido` (
  `ID_pedido` int DEFAULT NULL,
  `fecha_pedido` date DEFAULT NULL,
  `fecha_esperada` date DEFAULT NULL,
  `fecha_entrega` date DEFAULT NULL,
  `estado` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ID_cliente` int DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_pedido`
--

LOCK TABLES `stg_pedido` WRITE;
/*!40000 ALTER TABLE `stg_pedido` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_pedido` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stg_producto`
--

DROP TABLE IF EXISTS `stg_producto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stg_producto` (
  `ID_producto` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nombre` varchar(70) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Categoria` int DEFAULT NULL,
  `proveedor` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cantidad_en_stock` smallint DEFAULT NULL,
  `precio_venta` decimal(15,2) DEFAULT NULL,
  `precio_proveedor` decimal(15,2) DEFAULT NULL,
  `id_lote` int DEFAULT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `origen` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'jardineria'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stg_producto`
--

LOCK TABLES `stg_producto` WRITE;
/*!40000 ALTER TABLE `stg_producto` DISABLE KEYS */;
/*!40000 ALTER TABLE `stg_producto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'jardineria_staging'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-24 21:50:41
