#!/usr/bin/env bash
# Ejecuta de extremo a extremo: origen -> staging -> ETL/Data Mart -> pruebas de calidad.
#
# Uso:   ./scripts/ejecutar_pipeline.sh
#        MYSQL_ARGS="-u usuario -pclave -h host" ./scripts/ejecutar_pipeline.sh
#
# Nota: los scripts fueron desarrollados en Windows (nombres de tabla sin distinguir
# mayúsculas). En Linux, iniciar MySQL con lower_case_table_names=1 o los scripts
# 03 y 04 fallarán al referirse a "Categoria_producto".
set -eu
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
MYSQL_ARGS="${MYSQL_ARGS:--uroot}"
q() { mysql ${MYSQL_ARGS} --default-character-set=utf8mb4 "$@"; }

echo "1/6 Origen (crea y puebla la BD jardineria)";           q < "$RAIZ/sql/origen/creacion_jardineria_mysql.sql"
echo "2/6 Staging: estructura";                               q < "$RAIZ/sql/staging/01_estructura_staging.sql"
echo "3/6 Staging: extracción desde el origen";               q jardineria_staging < "$RAIZ/sql/staging/02_insercion_staging.sql"
echo "4/6 Staging: validaciones de la extracción";            q -t jardineria_staging < "$RAIZ/sql/staging/03_validaciones_staging.sql"
echo "5/6 ETL: transformación + Data Mart";                   q < "$RAIZ/sql/etl/04_etl_jardineria.sql" > /dev/null
echo "6/6 Pruebas de calidad de datos";                       "$RAIZ/tests/calidad_datos/run_tests.sh"
