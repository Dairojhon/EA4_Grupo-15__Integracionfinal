/* ============================================================
   00. PREPARACIÓN DE LAS PRUEBAS DE CALIDAD DE DATOS
   Crea el esquema jardineria_dq (independiente de staging y DM, para que
   el re-despliegue del ETL no borre el historial de pruebas) y abre una
   nueva ejecución. Prerrequisito: haber corrido el ETL completo
   (sql/staging, sql/etl) para que existan jardineria_staging y jardineria_dm.
   ============================================================ */
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS jardineria_dq
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS jardineria_dq.dq_ejecucion (
  id_ejecucion INT AUTO_INCREMENT PRIMARY KEY,
  fecha_inicio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  observacion  VARCHAR(100) NULL
);

CREATE TABLE IF NOT EXISTS jardineria_dq.dq_resultados (
  id_resultado    INT AUTO_INCREMENT PRIMARY KEY,
  id_ejecucion    INT          NOT NULL,
  id_prueba       VARCHAR(12)  NOT NULL,
  capa            VARCHAR(10)  NOT NULL,   -- STAGING / DATA MART
  dimension       VARCHAR(25)  NOT NULL,   -- dimensión de calidad
  objeto          VARCHAR(60)  NOT NULL,
  descripcion     VARCHAR(200) NOT NULL,
  severidad       VARCHAR(5)   NOT NULL,   -- ERROR (bloqueante) / WARN (anomalía conocida)
  filas_evaluadas BIGINT       NOT NULL,
  filas_error     BIGINT       NOT NULL,
  resultado       VARCHAR(4) AS (CASE WHEN filas_error = 0 THEN 'PASS'
                                      WHEN severidad = 'ERROR' THEN 'FAIL'
                                      ELSE 'WARN' END) VIRTUAL,
  fecha_hora      DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_ejecucion) REFERENCES dq_ejecucion (id_ejecucion)
);

INSERT INTO jardineria_dq.dq_ejecucion (observacion)
VALUES ('Pruebas de calidad de datos - proceso ETL Jardineria');
SELECT LAST_INSERT_ID() AS id_ejecucion_actual;
