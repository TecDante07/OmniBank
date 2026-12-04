# Conclusión — Actividad 17

Los marcos ROWS permiten definir con precisión qué movimientos participan en una suma o promedio de ventana. La exclusión de la fila actual calcula el promedio de los demás movimientos de la partición, por lo que deben considerarse los casos en que no existan otras filas. El orden por fecha e identificador mantiene resultados reproducibles.
