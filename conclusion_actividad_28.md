# Conclusión — Actividad 28

La vista de flujo mantiene una fila por transacción, calcula el signo desde la perspectiva de la cuenta asociada y separa flujo neto de volumen bruto acumulado. La ventana de 72 horas cuenta eventos recientes sin confundirlos con saldo. El resumen preagrega medidas por titular y conserva a quienes no tienen cuentas mediante LEFT JOIN. La deduplicación se ilustra en staging aislado, sin insertar duplicados en core.
