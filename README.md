# Testform Demo

Workspace de demostración de Testform con casos, ejecuciones, planes y defectos en Gherkin.

- **CLI y SDK:** `@fromeroc9/testform`
- **Studio local:** `testform-studio` en `http://localhost:3000`
- **Studio publicado:** https://testform-studio.vercel.app
- **Provider:** GitHub (`fromeroc9/testform-demo`)
- **Estado remoto:** `fromeroc9/testform-state`, rama `main`, archivo `testform-demo.state`

## Requisitos

- Node.js 22.23.4 o superior.
- Testform CLI:

  ```bash
  npm install -g @fromeroc9/testform
  testform --version
  ```

- Un token de GitHub con:
  - `Contents: Read and write` en `fromeroc9/testform-state`.
  - `Issues: Read and write` en `fromeroc9/testform-demo`.
  - Permiso de lectura/escritura sobre Projects V2 si se sincroniza el Project configurado.

No guardes el token dentro de este repositorio.

## Configurar credenciales

PowerShell:

```powershell
$env:GITHUB_TOKEN = "github_pat_..."
```

Bash:

```bash
export GITHUB_TOKEN="github_pat_..."
```

También puedes guardar las credenciales de forma local:

```bash
testform login github.com
```

## Ejecutar la demo con el CLI

Desde `testform-demo`:

```bash
testform init
testform validate
testform plan -lock=false
```

Revisa el plan antes de modificar recursos remotos. Para reconciliar:

```bash
testform apply -auto-approve
```

Otros comandos útiles:

```bash
testform diff
testform show
testform report testcase-summary -format=markdown
```

`main.yml` configura `backend.github`. El estado autoritativo se almacena en:

https://github.com/fromeroc9/testform-state/blob/main/testform-demo.state

El archivo local `testform.state` es una copia/semilla del workspace; no sustituye el backend GitHub durante las operaciones inicializadas.

## Abrir la demo en Testform Studio

Para que Studio pueda leer este workspace local y ejecutar el CLI, inicia Studio desde un checkout local:

```bash
cd ../testform-studio
npm ci
npm run dev
```

Abre http://localhost:3000 y agrega la carpeta `testform-demo`.

Ejecuta Studio desde una terminal que tenga `GITHUB_TOKEN` o las credenciales de `testform login`. Así las acciones **Init**, **Validate**, **Plan**, **Apply**, **Import** y **Report** usarán el mismo provider y backend GitHub que el CLI.

La versión alojada en Vercel sirve como demostración de la interfaz. Una sesión web remota no hereda tokens, ejecutables ni permisos del equipo local; para el recorrido completo con GitHub usa Studio en `localhost`.

## Flujo sugerido para la demo

1. Abre un caso dentro de `testcase/`.
2. Ejecuta `validate` y revisa el resultado.
3. Modifica un campo o añade un escenario.
4. Ejecuta `plan` y revisa el diff desde Studio.
5. Ejecuta `apply -auto-approve` con un token autorizado.
6. Confirma el cambio en el repositorio de estado remoto.
7. Importa resultados o genera reportes desde Studio.

## Biblioteca de workflows

Los ejemplos en [`examples/workflows/`](examples/workflows/) son plantillas de GitHub Actions y no se ejecutan automáticamente. Usan Node.js 22.23.4 y Testform 1.1.4; actualiza las versiones explícitamente al adaptar una plantilla.

| Plantilla | Uso | Secretos y efectos |
| :--- | :--- | :--- |
| [`validate-pr.yml`](examples/workflows/validate-pr.yml) | Valida las especificaciones en cada pull request con `testform validate`. | No requiere secretos de Testform ni modifica el estado remoto. |
| [`report-saucedemo.yml`](examples/workflows/report-saucedemo.yml) | Genera manualmente un resumen Markdown del plan SauceDemo (`@tp-5`) y lo sube como artefacto. | No requiere secretos de Testform ni modifica el estado remoto. Lee los archivos locales con `--from-files`. |

Para activar una plantilla, copia su archivo a `.github/workflows/` y súbelo al repositorio. La validación se ejecutará en los pull requests; el reporte se inicia desde **Actions > Testform - Reporte SauceDemo > Run workflow** y se descarga desde los artefactos de la ejecución.

El reporte utiliza datos simulados a partir de los archivos `.feature`, no del estado remoto consolidado. En la versión 1.1.4, el resumen simulado puede mostrar cero resultados aprobados o fallidos incluso cuando las corridas contienen esos estados; no lo uses como informe oficial de ejecución. Para otros proyectos, cambia el target `@tp-5` por el identificador de su plan.

La validación completa de este demo actualmente detecta dos escenarios de defectos de Magento sin el campo obligatorio `project`, por lo que el workflow fallará hasta que se corrijan esas especificaciones.

## Estructura

```text
testform-demo/
├── main.yml
├── examples/workflows/
├── testcase/
├── testruns/
├── testplans/
├── bugs/
├── attachments/
└── testform.state
```

