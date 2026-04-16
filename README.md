# Guía Completa: Agentes Self-Hosted de Azure DevOps con Docker

En esta guía aprenderás a configurar tu propio **Agente Self-Hosted (auto-hospedado)** para Azure DevOps utilizando **Docker**.

## 📋 Prerrequisitos

Antes de comenzar, asegúrate de cumplir con los siguientes requisitos:

1.  **Cuenta de Azure DevOps:** Debes tener una cuenta activa en Azure DevOps ([dev.azure.com](https://dev.azure.com)).
2.  **Proyecto en Azure DevOps:** Debes tener una Organización (*Organization*) y un Proyecto (*Project*) creados.
3.  **Docker Desktop Instalado:**
    *   [Descargar para Windows](https://docs.docker.com/desktop/windows/install/)
    *   [Descargar para macOS](https://docs.docker.com/desktop/mac/install/)
    *   *Verificar la instalación:* Abre tu terminal (PowerShell/CMD en Windows, Terminal en macOS) y ejecuta `docker --version`. Si muestra un número de versión, ¡estás listo!

---

## Paso 1: Crear un Token de Acceso Personal (PAT / *Personal Access Token*)

Tu agente self-hosted necesita permisos para comunicarse con tu cuenta de Azure DevOps. Otorgamos estos permisos usando un PAT (*Personal Access Token*).

1. Inicia sesión en tu organización de Azure DevOps.
2. En la esquina superior derecha, haz clic en el **icono de configuración de usuario** (*User settings*, se ve como un engranaje con una persona) y selecciona **Tokens de acceso personal** (*Personal access tokens*).
3. Haz clic en el botón **+ Nuevo Token** (*+ New Token*).
4. Completa los detalles:
    *   **Nombre (*Name*):** `Docker Agent Token` (o algo similar)
    *   **Organización (*Organization*):** Selecciona tu organización.
    *   **Expiración (*Expiration*):** Configura un período apropiado (ej. 30 o 90 días).
    *   **Alcances (*Scopes*):** Desplázate hacia abajo, busca **Agent Pools** y marca **Read & manage** (Leer y administrar).
5. Haz clic en **Crear** (*Create*).
6. **🛑 IMPORTANTE:** Copia el token que aparece y guárdalo en un lugar seguro inmediatamente. ¡No podrás verlo de nuevo una vez que cierres la ventana!

---

## Paso 2: Crear un Pool de Agentes (*Agent Pool*)

Un Pool de Agentes es simplemente una agrupación lógica de agentes en Azure DevOps.

1. Ve a la configuración de tu Organización (*Organization settings*, esquina inferior izquierda de la página principal de tu organización) O a la configuración de tu Proyecto (*Project settings*).
2. En la sección **Pipelines**, haz clic en **Agent pools** (Grupos de agentes).
3. Haz clic en **Agregar grupo** (*Add pool*) en la esquina superior derecha.
4. Selecciona **Self-hosted** como tipo de pool.
5. Nómbralo de forma descriptiva, por ejemplo `DockerLocalAgents`.
6. Haz clic en **Crear** (*Create*).

---

## Paso 3: Preparar el Entorno Docker

Los archivos principales son:

### Archivo 1: `start.sh`
Este es el script que se encarga de registrar tu agente en Azure DevOps. No necesitas editar este archivo.

*(Nota para usuarios de macOS/Linux: asegúrate de que el archivo sea ejecutable. Ejecuta `chmod +x start.sh` en tu terminal dentro de esa carpeta).*

### Archivo 2: `Dockerfile`
El Dockerfile es el plano de construcción para nuestro contenedor. Contiene todas las herramientas que se instalarán automáticamente.

**Personalizar tu Agente:**
Si tu código requiere herramientas específicas (como Node.js, Java, etc.), puedes añadirlas fácilmente a tu `Dockerfile`. Ya sea que ejecutes comandos directamente con `RUN` o un ejecutando un script de instalación en la carpeta `scripts/`.

Por defecto, la imagen incluye:
- Ubuntu 24.04
- PowerShell
- Azure CLI
- Docker in Docker (DinD)
---

## Paso 4: Construir tu Imagen de Agente

Ahora le diremos a Docker que lea el `Dockerfile` y construya nuestra imagen.

1. Abre tu terminal (PowerShell/CMD en Windows, Terminal en macOS).
2. Navega a la carpeta del repositorio donde se encuentra el `Dockerfile`:
   ```bash
   cd ruta/al/repositorio/
   ```
3. Ejecuta el siguiente comando para construir la imagen:
   ```bash
   docker build -t azdo-agent:latest .
   ```
   *Docker descargará Ubuntu e instalará todas las dependencias solicitadas. Esto puede tomar unos minutos.*

---

## Paso 5: Configurar y Ejecutar el Agente Docker

Ejecutaremos el contenedor y le pasaremos los datos necesarios para conectarse a Azure. Para facilitar esto, usamos un archivo de configuración de entorno.

1.  En la carpeta root del repositorio, copia el archivo `templates/agent.template.env` y renómbralo a `agent.env` en la raíz del repositorio, luego completa tus datos:
    *   `AZP_URL`: La URL de tu organización (ej. `https://dev.azure.com/mi-organizacion`)
    *   `AZP_TOKEN`: El PAT que creaste en el Paso 1.
    *   `AZP_POOL`: `DockerLocalAgents` (o como hayas nombrado tu pool en el Paso 2).

Ahora, ejecuta el siguiente comando para iniciar el agente en segundo plano:

*   **macOS / Linux:**
    ```bash
    docker run --name azdo-agent-01 \
      --env-file agent.env \
      -v /var/run/docker.sock:/var/run/docker.sock \
      -d azdo-agent:latest
    ```

*   **Windows (PowerShell):**
    ```powershell
    docker run --name azdo-agent-01 `
      --env-file agent.env `
      -v //var/run/docker.sock:/var/run/docker.sock `
      -d azdo-agent:latest
    ```

> **Nota:** El parámetro `-v /var/run/docker.sock:...` permite que tu agente pueda construir imágenes Docker dentro de los pipelines. Si no lo necesitas, puedes omitirlo.

**¿Funcionó?**
Regresa a tu ventana de Azure DevOps. Navega a **Configuración del Proyecto** (**Project Settings**) > **Agent pools**. Haz clic en `DockerLocalAgents` (o el nombre de tu pool), luego en la pestaña **Agentes** (*Agents*). ¡Deberías ver un agente con el nombre del ID del contenedor en verde y marcado como **En línea** (*Online*)!

---

## Paso 6: Probar tu Agente con un Pipeline

¡Vamos a decirle a un pipeline que use el nuevo pool con tus agentes!

En vista clásica, ve a **Pipelines** > **Pipelines** y haz clic en **New pipeline**. Selecciona **Use the classic editor**. Luego selecciona **Empty job**. En la sección **Agent pool**, selecciona **DockerLocalAgents** (o el nombre de tu pool). En la sección **Agent job**, agrega un paso para ejecutar un script de prueba. Por ejemplo, un paso para ejecutar Powershell: 

```yaml
- task: PowerShell@2
  inputs:
    targetType: 'inline'
    script: |
      Write-Host "¡Ejecutando desde Agente en Docker!"
      git --version
      python3 --version
      pwsh --version
      docker --version
      az version
  displayName: 'Verify tools in agent'
```

---

## 🛠️ Solución de Problemas

**"Authentication failed" o "Error: could not determine a matching Azure Pipelines agent"**
*   Tu PAT podría haber expirado.
*   Tu PAT podría no tener los permisos correctos (debe ser literalmente `Agent Pools (Read & manage)`).
*   Tu `AZP_URL` podría ser incorrecto. Debe ser la URL base de la organización, ej. `https://dev.azure.com/NOMBRE-DE-TU-ORGANIZACION`. Revisa que no tenga errores ortográficos.

**El comando `docker build` falla**
*   Asegúrate de estar en el directorio correcto. Escribe `ls` (macOS) o `dir` (Windows) para verificar que `Dockerfile` y `start.sh` sean visibles.
*   Asegúrate de que Docker Desktop esté abierto y ejecutándose en segundo plano.

**El agente nunca aparece "En línea" (*Online*) en Azure DevOps**
*   Usa `docker ps` para encontrar el ID de tu contenedor.
*   Usa `docker logs <container-id>` para ver si el script lanzó un error dentro del contenedor.

**"docker: command not found" en el pipeline**
*   Asegúrate de haber ejecutado el contenedor con el parámetro `-v /var/run/docker.sock:/var/run/docker.sock`.
*   Verifica que Docker Desktop esté ejecutándose.

---

## 🚀 Bonus: ¡Ejecutar Múltiples Agentes!

¿Qué pasa si quieres ejecutar 2, 3 o hasta 5 agentes en la misma máquina para correr pipelines en paralelo?

Intentar manejar 5 comandos `docker run` diferentes es complicado. En su lugar, podemos usar **Docker Compose**.

1.  Abre tu terminal en la carpeta del repositorio. Ya hemos incluido un archivo `docker-compose.yml`.

2.  Ejecuta el siguiente comando, especificando cuántos agentes quieres. Por ejemplo, para levantar **3 agentes**:

    ```bash
    docker compose up --scale azdo-agent=3 -d
    ```

Docker levantará instantáneamente 3 contenedores separados, todos conectándose a tu Pool de Agentes simultáneamente. Puedes verificarlo revisando tu Agent Pool en Azure DevOps, donde verás tres agentes con nombres únicos en verde. Para detenerlos, simplemente ejecuta `docker compose down`.
