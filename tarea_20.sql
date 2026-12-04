-- Tarea 20: resúmenes separados del catálogo y del grafo de prueba.
WITH RECURSIVE real AS (
 SELECT unit_id,parent_unit_id,0 AS depth FROM core.review_units WHERE parent_unit_id IS NULL
 UNION ALL
 SELECT u.unit_id,u.parent_unit_id,r.depth+1 FROM core.review_units u JOIN real r ON u.parent_unit_id=r.unit_id
)
CYCLE unit_id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows,MAX(depth) AS max_depth,
       COUNT(*) FILTER(WHERE is_cycle) AS cycle_rows FROM real;

WITH RECURSIVE edges(source_id,target_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), sample(node,depth) AS (
 VALUES (1,0)
 UNION ALL
 SELECT e.target_id,s.depth+1 FROM sample s JOIN edges e ON e.source_id=s.node
)
CYCLE node SET is_cycle USING path
SELECT COUNT(*) AS visited_rows,MAX(depth) AS max_depth,
       COUNT(*) FILTER(WHERE is_cycle) AS cycle_rows FROM sample;
-- Controles esperados: 4/2/0 para el catálogo y 5/3/1 para la muestra aislada.