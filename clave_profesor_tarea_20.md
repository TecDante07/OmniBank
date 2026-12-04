Clave Tar. 20 - Extensión de CYCLE y rutas seguras en
grafos



Day 20 Answer
Key — Extensión
de CYCLE y rutas
seguras en grafos
Expected Result
El catálogo real visita cuatro unidades, llega a profundidad 2 y tiene cero ciclos. La
muestra aislada visita cinco filas, llega a profundidad 3 y marca un ciclo.


Reference Solution
   -- Entrega principal: control de la jerarquía real de OmniBank.

WITH RECURSIVE walk AS (
 SELECT unit_id,parent_unit_id,0 AS depth
 FROM core.review_units WHERE unit_id=1
 UNION ALL
 SELECT u.unit_id,u.parent_unit_id,w.depth+1
 FROM core.review_units u JOIN walk w ON u.parent_unit_id=w.unit_id
) CYCLE unit_id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows, MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM walk;


-- Control positivo aislado: una arista regresa al nodo inicial.
WITH RECURSIVE edges(parent_id,child_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), walk(id,depth) AS (
 SELECT 1,0
 UNION ALL
 SELECT e.child_id,w.depth+1 FROM edges e JOIN walk w ON e.parent_id=w.id
) CYCLE id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows, MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM walk;
Lectura de la solución: El reporte recursivo debe quedar listo para inspección
periódica: además de listar rutas, debe resumir cuántos nodos reales visitó, qué
profundidad alcanzó y cuántos ciclos detectó. La muestra con una vuelta sirve como
control positivo de la cláusula CYCLE; el reporte del catálogo OmniBank es la
entrega principal.


Common Valid Variations
Se acepta resumir el recorrido real y la muestra en dos bloques SQL separados o en
un resultado etiquetado, siempre que el catálogo no se modifique para fabricar un
ciclo.


Common Mistakes
Entregar únicamente la muestra VALUES no extiende el artefacto OmniBank; un
cero de ciclos real y un control positivo aislado deben interpretarse por separado.


Grading Rubric
   ● 35%: Extiende la consulta de la actividad sobre core.review_units y agrega
     COUNT(), MAX(depth) y COUNT() FILTER (WHERE is_cycle). Proyecta los
     tres indicadores en una fila de control.
   ● 30%: Conserva en el mismo archivo una segunda consulta con las aristas
     VALUES del día 20 para comprobar que la marca de ciclo se activa en una
     muestra conocida, sin escribir esas aristas en core.
   ● 20%: Comprueba el resultado con datos reproducibles: El catálogo real visita
     cuatro unidades, llega a profundidad 2 y tiene cero ciclos. La muestra aislada
     visita cinco filas, llega a profundidad 3 y marca un ciclo.
   ● 15%: Reconoce y evita este error: Entregar únicamente la muestra VALUES
     no extiende el artefacto OmniBank; un cero de ciclos real y un control positivo
     aislado deben interpretarse por separado.
