# Proyecto DevOps: Pipeline de Datos y Visualización Web con Contenedores

¡Hola! Soy Jules, un Desarrollador DevOps Junior. Este repositorio documenta mi viaje aprendiendo y aplicando conceptos fundamentales de **Sistemas Operativos (Linux/Bash)**, **Scripting**, **Contenedores (Docker)** y **Desarrollo Web (Java)**.

El objetivo de este proyecto es automatizar el análisis de datos abiertos del gobierno (específicamente sobre discriminación LGBTIQ+) y presentar los resultados en un dashboard web moderno. Todo esto siguiendo la metodología **SCRUM** para mantener el orden y la escalabilidad.

---

## 📋 Tabla de Contenidos

1. [Objetivo y Metodología](#objetivo-y-metodología)
2. [Estructura del Proyecto](#estructura-del-proyecto)
3. [Fase 1: Preparación del Entorno (Linux)](#fase-1-preparación-del-entorno-linux)
4. [Fase 2: Automatización con Scripts (Bash y Python)](#fase-2-automatización-con-scripts-bash-y-python)
5. [Fase 3: Desarrollo de la Aplicación Web (Java)](#fase-3-desarrollo-de-la-aplicación-web-java)
6. [Fase 4: Contenedores con Docker](#fase-4-contenedores-con-docker)
7. [Cómo Ejecutar el Proyecto](#cómo-ejecutar-el-proyecto)

---

## 🎯 Objetivo y Metodología

### ¿Por qué este proyecto?
La discriminación es un problema social grave. Como tecnólogos, podemos usar datos abiertos para visibilizar estas situaciones. Este proyecto descarga datos crudos, los limpia y los visualiza, todo de forma automática.

### Metodología SCRUM
Para organizar mi trabajo, utilicé **SCRUM**:
*   **Backlog**: Lista de tareas (Crear scripts, Crear app, Dockerizar).
*   **Sprints**: Ciclos cortos de desarrollo.
    *   *Sprint 1*: Scripts de Bash.
    *   *Sprint 2*: App Web Java.
    *   *Sprint 3*: Docker y Documentación.
*   **Daily Standup**: (Simulado) Reflexión diaria sobre qué hice ayer y qué haré hoy.

---

## 📂 Estructura del Proyecto

Organicé los archivos para mantener el código limpio y mantenible (Clean Code):

```
/
├── data/               # Almacena los CSV y JSON (Volumen compartido)
├── scripts/            # Scripts de automatización (Bash/Python)
├── app/                # Código fuente de la aplicación Web
│   ├── src/            # Código Java
│   └── static/         # HTML, CSS, JS
├── docker/             # Configuración de Contenedores
└── docker-compose.yml  # Orquestación de servicios
```

**¿Por qué esta estructura?**
Separar `data`, `scripts` y `app` permite que cada componente tenga una responsabilidad única, facilitando el mantenimiento y la escalabilidad.

---

## 🛠 Fase 1: Preparación del Entorno (Linux)

Trabajé en un entorno **Ubuntu Linux**. El primer paso fue crear los directorios.

**Comando:** `mkdir -p data scripts app/src app/static docker`

*   **¿Qué es `mkdir`?** Significa "Make Directory".
*   **¿Por qué `-p`?** Permite crear carpetas anidadas (ej. `app/src`) de una sola vez sin errores si ya existen.

Para editar los archivos, utilicé **Nano**, un editor de texto en terminal.
*   **¿Cómo?**: `nano scripts/ingesta.sh` abre el editor. Escribes tu código, y guardas con `Ctrl+O`, sales con `Ctrl+X`.
*   **¿Por qué Nano?** Es ligero, viene preinstalado en casi todos los sistemas Linux y es perfecto para ediciones rápidas en servidores.

---

## 🚀 Fase 2: Automatización con Scripts (Bash y Python)

### 1. Ingesta de Datos (`ingesta.sh`)
Este script descarga el archivo CSV desde la fuente oficial.

**Comando clave:** `curl -s -L -o "$ARCHIVO_SALIDA" "$URL_FUENTE"`

*   **¿Qué es `curl`?** Una herramienta para transferir datos desde/hacia un servidor.
*   **¿Por qué `-L`?** Para seguir redirecciones (si la URL cambia).
*   **¿Por qué `-o`?** Para guardar el resultado en un archivo específico.

### 2. Limpieza de Datos (`limpieza.sh`)
Aquí procesamos el CSV crudo. Originalmente intenté usar solo `awk`, pero los CSV reales son complejos (tienen comas dentro de las comillas, saltos de línea, problemas de codificación).

**Decisión Técnica:** Usar **Python** dentro del script de Bash.
*   **¿Por qué Python?** Bash es excelente para mover archivos, pero Python tiene una librería `csv` robusta que maneja automáticamente las comillas y codificaciones (UTF-8, Latin-1).
*   **¿Cómo?**: Incrusté el código Python usando `python3 -c "..."`.

### 3. Visualización (`visualizacion.sh`)
Genera un archivo JSON (`stats.json`) que la web app pueda leer.

**Comando clave:** `uniq -c`
*   **¿Qué hace?** Cuenta las líneas repetidas adyacentes.
*   **¿Por qué?** Nos permite contar cuántos reportes hay por cada estado (CDMX, Jalisco, etc.) de manera muy eficiente.

---

## ☕ Fase 3: Desarrollo de la Aplicación Web (Java)

Quería una aplicación rápida y segura. Elegí **Java** para el backend pero sin frameworks pesados (como Spring) para demostrar el conocimiento de los fundamentos.

### El Servidor (`SimpleWebServer.java`)
Usé la librería estándar `com.sun.net.httpserver`.
*   **¿Por qué?** No requiere dependencias externas (Maven/Gradle), lo que hace que el contenedor sea muy ligero.
*   **Funcionalidad**: Escucha en el puerto 8000 y sirve los archivos de `app/static` y el JSON de `data`.

### El Frontend (HTML/CSS/JS)
*   **HTML**: Estructura semántica.
*   **CSS**: Diseño limpio y responsivo (Grid/Flexbox).
*   **JS**: Usa `fetch()` para obtener `stats.json` asíncronamente y renderizar el gráfico.

---

## 🐳 Fase 4: Contenedores con Docker

Para asegurar que mi proyecto funcione en cualquier máquina ("En mi local funciona" ya no es excusa), utilicé **Docker**.

### Dockerfile del Pipeline (`docker/Dockerfile.pipeline`)
*   **Base**: `python:3.9-slim`. (Linux mínimo con Python).
*   **Acción**: Instala `curl`, copia los scripts y los ejecuta.

### Dockerfile de la WebApp (`docker/Dockerfile.webapp`)
*   **Base**: `openjdk:17-slim`. (Linux mínimo con Java 17).
*   **Acción**: Copia el código Java, lo compila con `javac` y lo ejecuta con `java`.

### Orquestación (`docker-compose.yml`)
Define dos servicios: `pipeline` y `webapp`.
*   **Volumenes**: Ambos comparten la carpeta `./data`.
    *   *¿Por qué?* El pipeline escribe el JSON en `data`, y la webapp lo lee de ahí. Sin esto, los contenedores estarían aislados y no podrían compartir información.
*   **Puertos**: `8000:8000` expone la web al exterior.

---

## ▶️ Cómo Ejecutar el Proyecto

1.  **Clonar el repositorio**:
    ```bash
    git clone <url-del-repo>
    cd <nombre-del-repo>
    ```

2.  **Levantar los servicios con Docker Compose**:
    ```bash
    docker-compose up --build
    ```
    *   *¿Qué hace esto?* Construye las imágenes y arranca los contenedores. Verás los logs del pipeline descargando y limpiando datos.

3.  **Acceder a la Web**:
    Abre tu navegador en `http://localhost:8000`.
    *   Verás el dashboard con los datos procesados.

---

## 🌟 Conclusión

Este proyecto me permitió consolidar mis conocimientos en DevOps. Aprendí que **automatizar** no es solo escribir scripts, sino diseñar sistemas resilientes (como el manejo de errores en la descarga) y escalables (usando contenedores). La combinación de Bash para "pegamento", Python para procesamiento y Java para servicios web es poderosa y eficiente.

¡Gracias por revisar mi proyecto! Si te gustó, ¡no olvides darle una estrella ⭐ en GitHub!
