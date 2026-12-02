# Ejemplo: conservar el `+` de un correo

Ejemplo ilustrativo para el encargo del README. El proyecto tiene una función de normalización y una suite de pruebas. El operador autoriza dos tareas y commits locales.

1. El conductor comprueba el commit base y consulta `orchestrator_capabilities`. Lanza `delegate_task` con rol `implementation`, aislamiento `worktree` y sin `target`: «En la normalización de signup, conserva `ana+ventas@example.org`. Añade una regresión y ejecuta la suite de signup. Limita el diff al normalizador y sus pruebas. Haz commit local e informa del SHA y de la salida; no publiques».
2. T3 entrega el informe: `DONE`, rama y SHA, y «12 pruebas pasaron». El conductor lee el diff entre base y SHA; constata que la prueba compara la dirección completa. Hasta ver la salida de la suite, los 12 pases son un resultado comunicado por el autor.
3. En una segunda tarea con rol `review`, otro agente recibe la base, el SHA y los criterios. Puede leer `git diff <base> <sha>` desde el repositorio compartido aunque su checkout no tenga los cambios aplicados. Revisa el diff y los resultados de pruebas de esa revisión. Devuelve `LAND` para ese SHA, o `HOLD` con la línea y el caso que falla.
4. Si hay `LAND` y evidencia de las pruebas, el conductor entrega rama, SHA y resultado verificado. La rama sigue siendo local. Si hay `HOLD`, entrega el hallazgo y pide presupuesto para corregir y volver a revisar: las dos tareas autorizadas ya se consumieron.
