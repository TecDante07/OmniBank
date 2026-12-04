Clave Act. 19 - Jerarquía explícita de unidades de revisión



Day 19 Answer
Key — Jerarquía
explícita de
unidades de
revisión
Expected Result
El recorrido descendente muestra las cuatro unidades. El catálogo auxiliar existe
antes de su primera consulta y ninguna tabla core se redefine.


Reference Solution
    CREATE TABLE IF NOT EXISTS core.review_units (

 unit_id integer PRIMARY KEY,
 parent_unit_id integer REFERENCES core.review_units(unit_id),
 unit_name text NOT NULL
);
INSERT INTO core.review_units(unit_id,parent_unit_id,unit_name) VALUES
 (1,NULL,'Central'),(2,1,'Revisión norte'),(3,1,'Revisión sur'),(4,2,'Equipo de
cuentas')
ON CONFLICT (unit_id) DO NOTHING;
WITH RECURSIVE tree AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth,ARRAY[unit_id] AS path
 FROM core.review_units WHERE parent_unit_id IS NULL
 UNION ALL
 SELECT
child.unit_id,child.parent_unit_id,child.unit_name,tree.depth+1,tree.path||
child.unit_id
 FROM core.review_units child JOIN tree ON child.parent_unit_id=tree.unit_id
 WHERE tree.depth < 10
)
SELECT unit_id,parent_unit_id,unit_name,depth,path FROM tree ORDER BY path;
Lectura de la solución: El área de cumplimiento organiza cuatro unidades
internas de revisión y necesita mostrar su cadena de responsabilidad. Ese dato
organizacional no está en customers, accounts, loans ni transactions. La actividad
crea antes de usarlo un catálogo auxiliar explícito, con propósito y relaciones
propios; después lo recorre con una CTE recursiva.


Common Valid Variations
Puede usarse una columna de ruta textual o un arreglo para presentar el linaje si las
unidades visitadas y las profundidades permanecen correctas.


Common Mistakes
Invertir el JOIN padre-hijo devuelve otra dirección de recorrido; consultar un
catálogo nunca creado oculta una dependencia que la actividad debía construir.


Grading Rubric
     ● 35%: Revisa el DDL propuesto para core.review_units y sus cuatro filas
       iniciales. Crea la tabla auxiliar y su vínculo parent_unit_id sin modificar las
       cuatro tablas financieras.
  ● 30%: Construye una CTE recursiva con una fila ancla para la unidad raíz y
    una parte recursiva que siga parent_unit_id hacia las unidades
    descendientes.
  ● 20%: Comprueba el resultado con datos reproducibles: El recorrido
    descendente muestra las cuatro unidades. El catálogo auxiliar existe antes de
    su primera consulta y ninguna tabla core se redefine.
  ● 15%: Reconoce y evita este error: Invertir el JOIN padre-hijo devuelve otra
    dirección de recorrido; consultar un catálogo nunca creado oculta una
    dependencia que la actividad debía construir.
