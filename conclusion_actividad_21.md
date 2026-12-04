# Conclusión — Actividad 21

La vista de actividad proporciona métricas por cuenta y conserva cuentas sin movimientos mediante LEFT JOIN. La vista materializada almacena el volumen mensual por cuenta para consultas analíticas repetidas. El índice único sobre cuenta y mes identifica cada agregado y permite las operaciones de actualización concurrente cuando corresponda.
