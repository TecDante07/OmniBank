-- Tarea 19: reconstrucción ascendente del linaje de la unidad 4.
WITH RECURSIVE linaje AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth,ARRAY[unit_id] AS route
 FROM core.review_units WHERE unit_id=4
 UNION ALL
 SELECT p.unit_id,p.parent_unit_id,p.unit_name,l.depth+1,l.route||p.unit_id
 FROM core.review_units p JOIN linaje l ON p.unit_id=l.parent_unit_id
)
SELECT unit_id,unit_name,parent_unit_id,depth,route FROM linaje ORDER BY depth;

WITH RECURSIVE l AS (
 SELECT unit_id,parent_unit_id,0 AS depth FROM core.review_units WHERE unit_id=4
 UNION ALL
 SELECT p.unit_id,p.parent_unit_id,l.depth+1 FROM core.review_units p JOIN l ON p.unit_id=l.parent_unit_id
)
SELECT COUNT(*) AS nodos_del_linaje FROM l;
-- Resultado esperado: unidad 4 (0), 2 (1), 1 (2); la raíz termina al tener padre NULL.