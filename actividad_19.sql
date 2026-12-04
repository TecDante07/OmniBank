-- Actividad 19: catálogo auxiliar explícito de unidades de revisión.
CREATE TABLE IF NOT EXISTS core.review_units (
 unit_id integer PRIMARY KEY,
 parent_unit_id integer REFERENCES core.review_units(unit_id),
 unit_name text NOT NULL
);
INSERT INTO core.review_units(unit_id,parent_unit_id,unit_name)
VALUES (1,NULL,'Central'),(2,1,'Revisión norte'),(3,1,'Revisión sur'),(4,2,'Equipo de cuentas')
ON CONFLICT(unit_id) DO NOTHING;

WITH RECURSIVE jerarquia AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth,ARRAY[unit_id] AS route
 FROM core.review_units WHERE parent_unit_id IS NULL
 UNION ALL
 SELECT h.unit_id,h.parent_unit_id,h.unit_name,j.depth+1,j.route||h.unit_id
 FROM core.review_units h JOIN jerarquia j ON h.parent_unit_id=j.unit_id
)
SELECT unit_id,parent_unit_id,unit_name,depth,route
FROM jerarquia ORDER BY depth,unit_id;

SELECT COUNT(*) AS unidades_catalogadas FROM core.review_units;
SELECT unit_id,unit_name,parent_unit_id FROM core.review_units WHERE unit_id=4;