Clave Act. 20 - CYCLE y rutas seguras en grafos



Day 20 Answer
Key — CYCLE y
rutas seguras en
grafos
Expected Result
El catálogo real tiene cuatro nodos sin ciclo. La prueba aislada marca la vuelta a 1 y
termina sin ampliar indefinidamente esa rama.


Reference Solution
   -- Catálogo real: ningún nodo debería quedar marcado como ciclo.

WITH RECURSIVE walk AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth
 FROM core.review_units WHERE unit_id=1
 UNION ALL
 SELECT u.unit_id,u.parent_unit_id,u.unit_name,w.depth+1
 FROM core.review_units u JOIN walk w ON u.parent_unit_id=w.unit_id
)
CYCLE unit_id SET is_cycle USING path
SELECT unit_id,unit_name,depth,is_cycle,path FROM walk ORDER BY depth,unit_id;


-- Control positivo aislado; las aristas no se insertan en core.
WITH RECURSIVE edges(parent_id,child_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), walk(id,depth) AS (
 SELECT 1,0
 UNION ALL
 SELECT e.child_id,w.depth+1
 FROM edges e JOIN walk w ON e.parent_id=w.id
)
CYCLE id SET is_cycle USING path
SELECT id,depth,is_cycle,path FROM walk ORDER BY depth,id;
Lectura de la solución: Antes de utilizar la jerarquía en reportes de cumplimiento,
el equipo quiere demostrar que el recorrido termina aun si un conjunto de enlaces
de prueba contiene una vuelta a un nodo ya visitado. El catálogo real de unidades
creado el día 19 es acíclico; la anomalía se modela en una CTE VALUES aislada y
no se inserta en el proyecto.


Common Valid Variations
Se acepta resumir el recorrido real y la muestra en dos bloques SQL separados o en
un resultado etiquetado, siempre que el catálogo no se modifique para fabricar un
ciclo.


Common Mistakes
Entregar únicamente la muestra VALUES no extiende el artefacto OmniBank; un
cero de ciclos real y un control positivo aislado deben interpretarse por separado.


Grading Rubric
    ● 35%: Recorre core.review_units con WITH RECURSIVE y CYCLE para
      obtener ruta y marca de ciclo de cada unidad real.
    ● 30%: Comprueba que las cuatro unidades del catálogo se visitan y que
      ninguna fila real queda marcada como cíclica.
    ● 20%: Comprueba el resultado con datos reproducibles: El catálogo real tiene
      cuatro nodos sin ciclo. La prueba aislada marca la vuelta a 1 y termina sin
      ampliar indefinidamente esa rama.
    ● 15%: Reconoce y evita este error: Entregar únicamente la muestra VALUES
      no extiende el artefacto OmniBank; un cero de ciclos real y un control positivo
      aislado deben interpretarse por separado.
