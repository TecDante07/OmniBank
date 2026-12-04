-- Actividad 20: detección de ciclos en el catálogo real.
WITH RECURSIVE recorrido AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth
 FROM core.review_units WHERE parent_unit_id IS NULL
 UNION ALL
 SELECT h.unit_id,h.parent_unit_id,h.unit_name,r.depth+1
 FROM core.review_units h JOIN recorrido r ON h.parent_unit_id=r.unit_id
)
CYCLE unit_id SET is_cycle USING cycle_path
SELECT unit_id,parent_unit_id,unit_name,depth,is_cycle,cycle_path
FROM recorrido ORDER BY depth,unit_id;

-- Grafo aislado: 1->2, 2->3, 3->1 cierra un ciclo; 1->4 es otra rama.
WITH RECURSIVE edges(source_id,target_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), walk(node,depth) AS (
 VALUES (1,0)
 UNION ALL
 SELECT e.target_id,w.depth+1 FROM walk w JOIN edges e ON e.source_id=w.node
)
CYCLE node SET is_cycle USING path
SELECT node,depth,is_cycle,path FROM walk ORDER BY depth,node;