<img src="assets/icon.svg" width="64" height="64" alt="">

# Agent Conductor para T3 Code

Un hilo de [T3 Code](https://t3.codes) coordina el trabajo: reparte tareas con un objetivo verificable, aísla los cambios en worktrees y encarga la revisión a otro agente. El proveedor y el modelo pueden heredarse del hilo o elegirse entre los que T3 tenga disponibles. No hace falta instalar un CLI de Claude.

## Primer encargo

1. Abre en T3 Code **el proyecto sobre el que quieres trabajar**, en la rama y el commit de partida. Los worktrees de los agentes parten de ese commit; no incluyen cambios locales sin confirmar.
2. Descarga [CONDUCTOR.md](CONDUCTOR.md) y adjúntalo o pega su contenido en un hilo de ese proyecto. Cárgalo solo en el hilo que coordina: si lo instalas como instrucción global, los agentes de implementación podrían intentar delegar también.
3. Envía un objetivo y los permisos. Por ejemplo:

   > Usa CONDUCTOR.md y delega con las herramientas de T3 Code. Corrige el registro de correos con signo `+`. Terminado cuando pase una prueba de regresión y otro agente revise el commit. Presupuesto: una implementación y una revisión. Puedes crear commits locales; no publiques ni fusiones.

El conductor devuelve el resultado, las pruebas que ha podido verificar y cualquier decisión pendiente. Si tu instalación no expone las herramientas de delegación de T3 al hilo, el conductor indicará qué capacidad falta.

[Ejemplo de principio a fin](examples/one-job.md) · [Plantillas de encargo, informe, revisión, estado y relevo](templates/)

## Origen y licencia

Adaptación independiente de [Agent Conductor, de Yonatan Gross](https://github.com/yonatangross/agent-conductor), a partir de la [revisión 211d932](https://github.com/yonatangross/agent-conductor/tree/211d93292c4731cfaca7971451a35e7c2514fba1). Del original se conservan el reparto por encargos, el trabajo aislado, la revisión por otro agente y el relevo del conductor. La delegación y la entrega de resultados usan las herramientas de T3 Code. [Licencia MIT](LICENSE).
