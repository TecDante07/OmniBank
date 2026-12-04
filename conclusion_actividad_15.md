# Conclusión — Actividad 15

Las funciones de ventana permiten conservar una fila por movimiento y añadir métricas de contexto. La media particionada por cuenta no reduce el detalle, mientras que el acumulado necesita un orden estable por fecha e identificador y un marco explícito de filas. El acumulado representa volumen bruto registrado, no el saldo disponible. El control con GROUP BY sirve para contrastar las cifras sin reemplazar el reporte cronológico.
