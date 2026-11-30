-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: jardineria_dm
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
-- Table structure for table `dim_cliente`
--

DROP TABLE IF EXISTS `dim_cliente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_cliente` (
  `sk_cliente` int NOT NULL AUTO_INCREMENT,
  `id_cliente_origen` int NOT NULL,
  `nombre_cliente` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ciudad` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `region` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pais` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `limite_credito` decimal(15,2) DEFAULT NULL,
  `rango_credito` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`sk_cliente`),
  UNIQUE KEY `uk_cliente_origen` (`id_cliente_origen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_cliente`
--

LOCK TABLES `dim_cliente` WRITE;
/*!40000 ALTER TABLE `dim_cliente` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_cliente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_empleado`
--

DROP TABLE IF EXISTS `dim_empleado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_empleado` (
  `sk_empleado` int NOT NULL AUTO_INCREMENT,
  `id_empleado_origen` int NOT NULL,
  `nombre_completo` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `puesto` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `oficina` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciudad_oficina` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pais_oficina` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jefe` varchar(160) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`sk_empleado`),
  UNIQUE KEY `uk_empleado_origen` (`id_empleado_origen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_empleado`
--

LOCK TABLES `dim_empleado` WRITE;
/*!40000 ALTER TABLE `dim_empleado` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_empleado` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_estado_pedido`
--

DROP TABLE IF EXISTS `dim_estado_pedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_estado_pedido` (
  `sk_estado` int NOT NULL AUTO_INCREMENT,
  `estado` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `es_venta_efectiva` tinyint NOT NULL,
  PRIMARY KEY (`sk_estado`),
  UNIQUE KEY `uk_estado` (`estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_estado_pedido`
--

LOCK TABLES `dim_estado_pedido` WRITE;
/*!40000 ALTER TABLE `dim_estado_pedido` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_estado_pedido` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_producto`
--

DROP TABLE IF EXISTS `dim_producto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_producto` (
  `sk_producto` int NOT NULL AUTO_INCREMENT,
  `codigo_producto` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(70) COLLATE utf8mb4_unicode_ci NOT NULL,
  `categoria` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `proveedor` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `precio_venta_lista` decimal(15,2) DEFAULT NULL,
  `precio_proveedor` decimal(15,2) DEFAULT NULL,
  PRIMARY KEY (`sk_producto`),
  UNIQUE KEY `uk_producto_origen` (`codigo_producto`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_producto`
--

LOCK TABLES `dim_producto` WRITE;
/*!40000 ALTER TABLE `dim_producto` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_producto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_tiempo`
--

DROP TABLE IF EXISTS `dim_tiempo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_tiempo` (
  `sk_tiempo` int NOT NULL,
  `fecha` date DEFAULT NULL,
  `anio` smallint DEFAULT NULL,
  `semestre` tinyint DEFAULT NULL,
  `trimestre` tinyint DEFAULT NULL,
  `mes` tinyint DEFAULT NULL,
  `nombre_mes` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dia` tinyint DEFAULT NULL,
  `dia_semana` tinyint DEFAULT NULL,
  `nombre_dia` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `es_fin_de_semana` tinyint DEFAULT NULL,
  PRIMARY KEY (`sk_tiempo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_tiempo`
--

LOCK TABLES `dim_tiempo` WRITE;
/*!40000 ALTER TABLE `dim_tiempo` DISABLE KEYS */;
INSERT INTO `dim_tiempo` VALUES (0,NULL,NULL,NULL,NULL,NULL,'Sin definir',NULL,NULL,'Sin definir',NULL);
/*!40000 ALTER TABLE `dim_tiempo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fact_ventas`
--

DROP TABLE IF EXISTS `fact_ventas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fact_ventas` (
  `sk_venta` int NOT NULL AUTO_INCREMENT,
  `id_pedido` int NOT NULL,
  `numero_linea` smallint NOT NULL,
  `sk_tiempo_pedido` int NOT NULL,
  `sk_tiempo_entrega` int NOT NULL,
  `sk_cliente` int NOT NULL,
  `sk_producto` int NOT NULL,
  `sk_empleado` int NOT NULL,
  `sk_estado` int NOT NULL,
  `cantidad` int NOT NULL,
  `precio_unidad` decimal(15,2) NOT NULL,
  `importe_venta` decimal(17,2) NOT NULL,
  `costo_total` decimal(17,2) NOT NULL,
  `margen` decimal(17,2) NOT NULL,
  `dias_entrega` int DEFAULT NULL,
  `calidad_fecha` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`sk_venta`),
  KEY `ix_pedido_linea` (`id_pedido`,`numero_linea`),
  KEY `sk_tiempo_pedido` (`sk_tiempo_pedido`),
  KEY `sk_tiempo_entrega` (`sk_tiempo_entrega`),
  KEY `sk_cliente` (`sk_cliente`),
  KEY `sk_producto` (`sk_producto`),
  KEY `sk_empleado` (`sk_empleado`),
  KEY `sk_estado` (`sk_estado`),
  CONSTRAINT `fact_ventas_ibfk_1` FOREIGN KEY (`sk_tiempo_pedido`) REFERENCES `dim_tiempo` (`sk_tiempo`),
  CONSTRAINT `fact_ventas_ibfk_2` FOREIGN KEY (`sk_tiempo_entrega`) REFERENCES `dim_tiempo` (`sk_tiempo`),
  CONSTRAINT `fact_ventas_ibfk_3` FOREIGN KEY (`sk_cliente`) REFERENCES `dim_cliente` (`sk_cliente`),
  CONSTRAINT `fact_ventas_ibfk_4` FOREIGN KEY (`sk_producto`) REFERENCES `dim_producto` (`sk_producto`),
  CONSTRAINT `fact_ventas_ibfk_5` FOREIGN KEY (`sk_empleado`) REFERENCES `dim_empleado` (`sk_empleado`),
  CONSTRAINT `fact_ventas_ibfk_6` FOREIGN KEY (`sk_estado`) REFERENCES `dim_estado_pedido` (`sk_estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fact_ventas`
--

LOCK TABLES `fact_ventas` WRITE;
/*!40000 ALTER TABLE `fact_ventas` DISABLE KEYS */;
/*!40000 ALTER TABLE `fact_ventas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'jardineria_dm'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-24 21:52:40
