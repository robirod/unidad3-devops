# AgendaTurnos — Portal Web de Información y Solicitud de Horas Médicas

Proyecto de portafolio técnico para la **Unidad 3 (DevOps - IACC)** que implementa un portal web estático con **Nginx + Docker + Docker Compose**, integrado a un pipeline reproducible de **CI/CD con GitHub Actions** y prácticas de monitoreo y análisis mediante `docker logs` y `docker stats`.

## Contexto

**AgendaTurnos** representa el portal informativo de una red de centros de atención ambulatoria. Permite visualizar:
- Estado general del servicio.
- Especialidades médicas disponibles.
- Horarios disponibles simulados.
- Formulario estático (no funcional, sin API ni base de datos) para solicitud referencial de hora médica.
- Ruta dedicada de verificación funcional en `/verificacion.html`.

## Estructura del proyecto

```text
agendaTurnos/
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # Pipeline CI/CD (build, test, deploy) con comentarios explicativos
├── src/
│   ├── index.html             # Portal principal de AgendaTurnos
│   ├── styles.css             # Hoja de estilos del portal
│   └── verificacion.html      # Ruta de verificación operativa del servicio
├── evidencias/                # Carpeta de apoyo para evidencias locales y artefactos del pipeline
├── Dockerfile                 # Definición de imagen Nginx sobre Alpine Linux
├── compose.yaml               # Orquestación local/simulada con healthcheck, límites y rotación de logs
├── .gitignore                 # Exclusiones de archivos temporales y credenciales
└── README.md                  # Documentación de ejecución y monitoreo
```

## Requisitos previos

- Docker Desktop instalado y en ejecución.
- Docker Compose (`docker compose version`).
- Git y cuenta en GitHub (para ejecutar GitHub Actions).
- Navegador web y terminal (`curl` disponible).

## Ejecución local con Docker Compose

1. Validar la sintaxis y configuración de `compose.yaml`:
   ```bash
   docker compose config
   ```

2. Construir la imagen y levantar el servicio en segundo plano:
   ```bash
   docker compose up -d --build
   ```

3. Verificar el estado del contenedor y su `healthcheck`:
   ```bash
   docker compose ps
   ```

4. Comprobar la disponibilidad en el navegador o desde terminal:
   - Portal principal: `http://localhost:8080/`
   - Ruta de verificación: `http://localhost:8080/verificacion.html`
   ```bash
   curl --fail --silent http://localhost:8080/verificacion.html
   ```

## Comandos de monitoreo y pruebas (Actividades 3, 4 y 5)

- **Logs con marcas temporales:**
  ```bash
  docker logs --timestamps agendaturnos-web
  ```

- **Métrica puntual de recursos (`docker stats`):**
  ```bash
  docker stats --no-stream agendaturnos-web
  ```

- **Generar carga controlada (mínimo 20 solicitudes):**
  ```bash
  for i in $(seq 1 25); do
    curl -s -o /dev/null -w "req=$i status=%{http_code} time=%{time_total}s\n" http://localhost:8080/
  done
  ```

- **Probar ruta inexistente (respuesta 404 esperada):**
  ```bash
  curl -i http://localhost:8080/ruta-inexistente
  ```

- **Finalizar y limpiar recursos:**
  ```bash
  docker compose down --volumes
  ```

## Pipeline CI/CD (`.github/workflows/ci-cd.yml`)

El workflow automatiza tres etapas diferenciadas mediante `jobs` dependientes:
1. **`build`**: Descarga el código (`actions/checkout`), valida `compose.yaml`, construye la imagen Docker y la comparte como artefacto temporal.
2. **`test`** (`needs: build`): Verifica la presencia de los archivos requeridos, carga la imagen construida, levanta un contenedor de prueba y valida que `/` y `/verificacion.html` respondan HTTP `200` con el contenido esperado, además de comprobar que una ruta inexistente devuelva `404`.
3. **`deploy`** (`needs: test`, solo en `main` o ejecución manual): Simula el despliegue controlado en el entorno `development` levantando el servicio con Docker Compose, comprobando `/verificacion.html`, ejecutando solicitudes controladas, recopilando `docker compose ps`, `docker logs` y `docker stats --no-stream` como artefacto en `evidencias/`, y limpiando el entorno con `docker compose down --volumes`.
