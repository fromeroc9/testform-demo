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

## CI por tipo de recurso

El workflow [`pr.yml`](.github/workflows/pr.yml) publica el resultado de `testform validate` como comentario en el PR y actualiza su comentario en ejecuciones posteriores. Los errores siguen haciendo fallar el check. Requiere permiso `pull-requests: write`; en PR de forks, el resultado queda en los logs porque el token nativo no permite comentar.

Cada pull request hacia `main` o `release/*` ejecuta cuatro controles independientes:

| Workflow | Recurso |
| :--- | :--- |
| [`ci-testcase.yml`](.github/workflows/ci-testcase.yml) | `testcase` |
| [`ci-testrun.yml`](.github/workflows/ci-testrun.yml) | `testrun` |
| [`ci-testplan.yml`](.github/workflows/ci-testplan.yml) | `testplan` |
| [`ci-bug.yml`](.github/workflows/ci-bug.yml) | `bug` |

Cada control limita `plan` y `diff --remote` mediante `-target`. El plan acepta cambios pendientes y solo falla ante errores de planificación. La auditoría remota usa `-detailed-exitcode` para bloquear ante drift o errores de comprobación, y se ejecuta incluso si falla el plan. El plan usa `-refresh=false` para no actualizar el estado compartido desde estos jobs paralelos.

Los cuatro workflows requieren el secret `TESTFORM_TOKEN` con acceso al backend y al provider, y Testform 1.1.5 con soporte para `diff -detailed-exitcode`. Un plan con cambios pendientes no bloquea por sí solo el PR.

## Estructura

```text
testform-demo/
├── main.yml
├── .github/workflows/
├── testcase/
├── testruns/
├── testplans/
├── bugs/
├── attachments/
└── testform.state
```

