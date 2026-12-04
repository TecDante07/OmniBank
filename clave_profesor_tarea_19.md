Clave Tar. 19 - Extensión de Jerarquía explícita de
unidades de revisión



Day 19 Answer
Key — Extensión
de Jerarquía
explícita de
unidades de
revisión
Expected Result
El linaje contiene 4, 2 y 1 con profundidades 0, 1 y 2. No se inventa una jerarquía de
sucursales desde accounts.


Reference Solution
   WITH RECURSIVE lineage AS (

 SELECT unit_id,parent_unit_id,unit_name,0 AS depth
 FROM core.review_units WHERE unit_id=4
 UNION ALL
 SELECT parent.unit_id,parent.parent_unit_id,parent.unit_name,lineage.depth+1
 FROM core.review_units parent JOIN lineage ON
lineage.parent_unit_id=parent.unit_id
 WHERE lineage.depth < 10
)
SELECT unit_id,unit_name,depth FROM lineage ORDER BY depth;
Lectura de la solución: Una auditoría necesita reconstruir la cadena ascendente
de una unidad concreta hasta la raíz, mientras que la actividad recorrió la
organización desde arriba hacia abajo. La tarea invierte el sentido de la recursión
sobre el mismo catálogo y documenta el significado de la profundidad.


Common Valid Variations
Puede usarse una columna de ruta textual o un arreglo para presentar el linaje si las
unidades visitadas y las profundidades permanecen correctas.


Common Mistakes
Invertir el JOIN padre-hijo devuelve otra dirección de recorrido; consultar un
catálogo nunca creado oculta una dependencia que la actividad debía construir.


Grading Rubric
    ● 35%: Parte de la unidad 4 como ancla y sigue parent_unit_id hacia la fila
      padre mediante JOIN de la CTE recursiva con core.review_units.
    ● 30%: Muestra id, nombre y profundidad desde la unidad consultada; detén
      naturalmente el recorrido cuando ya no exista padre.
    ● 20%: Comprueba el resultado con datos reproducibles: El linaje contiene 4, 2
      y 1 con profundidades 0, 1 y 2. No se inventa una jerarquía de sucursales
      desde accounts.
    ● 15%: Reconoce y evita este error: Invertir el JOIN padre-hijo devuelve otra
      dirección de recorrido; consultar un catálogo nunca creado oculta una
      dependencia que la actividad debía construir.
