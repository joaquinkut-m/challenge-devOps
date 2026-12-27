# Kambista DevOps Challenge

👋 Somos **Kambista** y estamos en la búsqueda de un nuevo miembro para nuestro equipo de tech que nos ayude a seguir ofreciendo la mejor experiencia de cambio. Para esto hemos preparado un reto técnico que consiste en **contenerizar, desplegar y diagnosticar** una API.

Te entregamos la API ya programada: no tienes que modificar su código.

## 📂 Estructura del repositorio

| Ruta | Contenido |
| --- | --- |
| `src/` | API de reportes |
| `test/` | Pruebas de la API |
| `api-application/` | Colección de Bruno para probar los endpoints |
| `.dist.env` | Ejemplo de variables de entorno |
| Rama `broken-deployment` | Manifiestos para la parte de troubleshooting |

## 🧰 Herramientas a usar

| Para | Herramienta |
| --- | --- |
| Aplicación | Node.js 24 · Express · MongoDB |
| Contenedores | Docker |
| Orquestación | Kubernetes (kind o Minikube) |
| CI/CD | GitHub Actions · Skaffold |
| Automatización | Bash |
| Nube (bonus) | GCP: Artifact Registry, GKE y Cloud Storage |
| Observabilidad (bonus) | Datadog; como alternativa, Prometheus y Grafana |

## ▶️ Cómo ejecutar la API

Necesitas una instancia de MongoDB (un contenedor o MongoDB Atlas).

```bash
npm ci
cp .dist.env .env
npm start
```

Para las pruebas y el lint:

```bash
npm test
npm run lint
```

## 🌐 API

| Endpoint | Qué hace |
| --- | --- |
| `GET /health` | Indica que el proceso está vivo |
| `GET /ready` | Indica que la conexión con MongoDB funciona |
| `POST /reports` | Genera un reporte y lo guarda en disco local o en Cloud Storage |

Ejemplo de body para `POST /reports`:

```json
{
  "title": "Reporte de prueba",
  "description": "Ejemplo de reporte"
}
```

## ⚙️ Variables de entorno

| Variable | Uso |
| --- | --- |
| `PORT` | Puerto de la API |
| `MONGODB_URI` | Conexión a MongoDB |
| `APP_ENV` | Nombre del ambiente |
| `REPORTS_BUCKET` | Bucket de Cloud Storage (opcional) |

## 🗺️ Dónde se ejecuta cada parte

La parte obligatoria no necesita una cuenta de nube. Algunos puntos del bonus sí, con tu propia cuenta y posibles costos.

MongoDB debe correr dentro del clúster, tanto en el local como en el del workflow; no necesitas MongoDB Atlas.

| Parte | Dónde |
| --- | --- |
| Docker, Kubernetes y troubleshooting | En tu máquina (kind o Minikube) |
| Workflow de despliegue | En GitHub Actions, sobre un clúster kind temporal |
| Imagen publicada | De preferencia Artifact Registry de GCP (bonus); si no tienes cuenta, GitHub Container Registry |
| Ambientes `qa` y `production` | Simulados dentro del workflow |

## 🚀 Requerimientos

1. **Docker:** crea la imagen de la API aplicando buenas prácticas y ejecútala localmente.
2. **Kubernetes:** Namespace, Deployment, Service y ConfigMap, preparados para mantener la API disponible y saludable.
3. **Workflow de despliegue reutilizable:** con `workflow_call`, recibe `service_name` y `environment` (`qa` o `production`) y falla si el ambiente no es válido.
4. **Disparadores:** QA se despliega con cada push a `feature/**` y `fix/**`; producción, con cada push a `main`. Ambos se pueden lanzar a mano.
5. **Etapas:** construir la imagen y publicarla de preferencia en Artifact Registry (o en GitHub Container Registry), generar y validar los manifiestos con Skaffold, desplegar en un clúster kind creado dentro del workflow y verificar el rollout.
6. **Versionado:** cada imagen publicada lleva una versión incremental (`v1`, `v2`, `v3`…). No se usa `latest`.
7. **Rollback:** explica o automatiza cómo volver a una versión anterior, en tu clúster local o redesplegando desde el workflow una versión ya publicada.
8. **Scripting:** al menos un script en Bash para automatizar una tarea del despliegue.
9. **Observabilidad:** explica cómo revisar logs, eventos y el estado de pods y deployments.

## 🚨 Troubleshooting

La rama `broken-deployment` tiene manifiestos con errores intencionales dentro de la carpeta `broken-deployment/`. Tráelos a tu rama:

```bash
git checkout origin/broken-deployment -- broken-deployment
```

Aplícalos con tu imagen en tu clúster local y corrígelos. **Se considera resuelto cuando todos los pods están listos y `GET /ready` responde 200 a través del Service.**

Sube los manifiestos corregidos a tu rama y, para cada error, documenta en **Mi solución**:

- El síntoma.
- Los comandos que usaste.
- La causa.
- La corrección.

## 📤 Instrucciones de entrega

1. Haz **fork** del repositorio [challenge-devOps](https://github.com/kambista/challenge-devOps). Desmarca la opción **Copy the main branch only** para que incluya todas las ramas.
2. Clona tu fork:

   ```bash
   git clone git@github.com:USERNAME/challenge-devOps.git
   ```

3. En tu fork, entra a la pestaña **Actions** y habilita los workflows.
4. Crea una rama con tu nombre:

   ```bash
   git checkout -b feature/nombre-apellido
   ```

5. Desarrolla tu solución y documenta en este `README.md`, en una sección **Mi solución**: arquitectura, cómo ejecutar y desplegar, problemas comunes y troubleshooting.
6. Realiza commits con mensajes semánticos.
7. Integra tu rama en el `main` de tu fork para demostrar el despliegue a producción.
8. Crea un **Pull Request** hacia `main` de `kambista/challenge-devOps`, incluye los enlaces a las ejecuciones de QA y producción y notifica a talentohumano@kambista.com.

Tienes **5 días calendario** para completar la prueba desde que la recibes. En la siguiente etapa se realizará una entrevista técnica para revisar la solución. Puedes usar documentación e IA, pero deberás explicar lo que entregues. Si no terminas algo, explica cómo lo harías.

## 🏆 Criterios de evaluación

- **Automatización:** despliegue claro, repetible y con versiones identificables.
- **Buenas prácticas:** en contenedores, Kubernetes y pipelines.
- **Diagnóstico:** capacidad para encontrar la causa de un problema y explicarla.
- **Mantenibilidad:** legibilidad, con una estructura de archivos clara y consistente.
- **Documentación:** otra persona puede reproducir tu solución.

## ⭐ Bonus (opcional)

No es obligatorio, pero **se valorará mucho** y puede marcar la diferencia en la selección. Preferimos pocos puntos y bien resueltos.

- ☁️ Publicar en Artifact Registry (preferido) y desplegar en GKE.
- 📊 Métricas, logs o alertas, de preferencia con Datadog; como alternativa, Prometheus y Grafana.
- 🔔 Notificar el resultado del despliegue en Slack.
- 🖥️ Ejecutar el pipeline en un runner self-hosted.
- 🗂️ Guardar los reportes en Cloud Storage.
- 🛡️ Ingress, HPA, NetworkPolicy o PodDisruptionBudget.
- 📝 Agregar en la documentación las decisiones técnicas relevantes.

---

Para cualquier duda o consulta, contacta a talentohumano@kambista.com.

¡Muchos éxitos! 🚀

## Mi solución

### Arquitectura y decisiones

Cada ambiente usa su propio namespace (`reports-qa` o `reports-production`). El Service `reports-api` recibe tráfico interno en el puerto 80 y lo dirige al 3000 de dos réplicas de Node 24. La API usa la dirección `mongodb:27017` del Service de MongoDB dentro del mismo namespace. El ConfigMap contiene parámetros sin credenciales. El código de la API permanece intacto.

La imagen instala dependencias de producción desde el lockfile en una etapa separada y ejecuta Node como UID 1000. En Kubernetes, la API escribe en un volumen temporal bajo `/tmp`. Cada pod tiene sus propios reportes. MongoDB tiene una sola réplica con almacenamiento efímero y sin autenticación, para un clúster de laboratorio aislado. Para datos reales usaría almacenamiento persistente, autenticación con secretos, copias de seguridad y un bucket compartido para los archivos.

Las sondas de arranque y vida usan `/health`. Si MongoDB deja de responder, `/ready` permite retirar el pod del tráfico sin reiniciar un proceso sano. El despliegue permite una réplica adicional y cero indisponibles durante actualizaciones. El PodDisruptionBudget exige una disponible ante desalojos voluntarios. Un fallo del único nodo de kind puede afectar a ambas.

### Ejecución local

Desde la raíz con Bash (en Windows recomiendo WSL2), Git, Docker con Compose v2, Node 24, ShellCheck, Skaffold 2.16.1, kind y kubectl. En una copia extraída de ZIP, ejecutar primero `chmod +x scripts/*.sh`.

```bash
npm ci --ignore-scripts
scripts/check.sh
docker compose up --build -d --wait
curl -fsS http://127.0.0.1:3000/health
curl -fsS http://127.0.0.1:3000/ready
curl -fsS -H 'Content-Type: application/json' -d '{"title":"Prueba","description":"Prueba local"}' http://127.0.0.1:3000/reports
docker compose down
kind create cluster --name kambista --wait 120s
scripts/deploy.sh qa reports-api reports-api:v1
```

Compose deja la imagen local para kind. También se puede construir con `docker build -t reports-api:v1 .`. Para simular producción, cambiar `qa` por `production` en deploy.sh. El script comprueba el contexto, carga la imagen, aplica el namespace y valida el YAML generado por Skaffold en `.artifacts/` con `kubectl apply --dry-run=server --validate=strict` antes de aplicar los recursos. Espera ambos rollouts y ejecuta peticiones desde un pod por DNS del Service. Se esperan 200, 200 y 201, con identificador, ubicación y ambiente correctos. Cada verificación crea un reporte.

### Automatización y rollback

Habilitar Actions en el fork y permitir escritura en paquetes. Un único workflow Kambista llama a deploy.yml mediante `workflow_call`. Los pushes a `feature/**` y `fix/**` seleccionan QA y los de `main` seleccionan producción. Se rechaza cualquier otro ambiente. Cada ejecución crea un kind temporal. QA prueba además el escenario corregido en `devops-test`.

El workflow publica en `ghcr.io/<propietario>/reports-api:vN` con GITHUB_TOKEN. N es el número de ejecución del workflow llamador, compartido entre ambientes. Puede haber saltos por fallos y despliegues manuales. El resumen registra imagen y digest. Un reintento recupera la imagen y verifica la revisión. Si falló antes de publicar, iniciar otra ejecución. Ante un 403 revisar permisos del paquete para el fork.

Para volver atrás desde Actions, con el workflow ya en main, abrir Kambista → Run workflow, elegir ambiente e indicar una etiqueta publicada y verificada, por ejemplo `v2`. Se descarga esa imagen y se aplican los manifiestos de la referencia seleccionada. Dejar la versión vacía genera una nueva. El rollback de imagen no restaura datos. En un clúster local con historial disponible y la imagen anterior cargada se puede usar:

```bash
kubectl -n reports-qa rollout history deployment/reports-api
kubectl -n reports-qa rollout undo deployment/reports-api
scripts/verify.sh reports-qa reports-api qa
```

### Diagnóstico y troubleshooting

`scripts/diagnose.sh reports-qa` reúne estado, eventos, descripciones y logs actuales y anteriores. En Actions revisar también el artefacto evidence. Para ImagePullBackOff comprobar etiqueta, contexto y carga con kind. Ante un 503 en /ready revisar primero los logs y los EndpointSlices de MongoDB.

Los siguientes síntomas de Kubernetes son los esperados por inspección de la rama original. La reproducción completa requiere Docker y kind. En un fork con todas las ramas y un clúster de laboratorio recién creado, usar la imagen local anterior. El script lee los originales con git show sin sobrescribir las correcciones. Sustituye `reports-api:v0` por `reports-api:v1` para aislar los fallos de configuración.

```bash
git fetch origin broken-deployment:refs/remotes/origin/broken-deployment
scripts/troubleshoot.sh original
scripts/diagnose.sh devops-test
kubectl -n devops-test get configmap reports-api -o yaml
```

1. **Fallo de arranque.** Los reinicios pueden terminar en CrashLoopBackOff. Revisar los logs anteriores con diagnose.sh. El original entrega MONGO_URL y src/config.js exige MONGODB_URI. Corregí la clave y reinicio el Deployment para que los nuevos procesos reciban la variable.

```bash
scripts/troubleshoot.sh config
kubectl -n devops-test describe pods -l app=reports-api
kubectl -n devops-test get events --sort-by=.metadata.creationTimestamp
```

2. **Pod activo sin estar listo.** La sonda consulta /readiness, que devuelve 404. Cambié la ruta a /ready, que comprueba MongoDB. Esperar a que termine el rollout antes de comparar el puerto directo y el Service.

```bash
scripts/troubleshoot.sh probe
kubectl -n devops-test get svc reports-api -o yaml
kubectl -n devops-test get endpointslices -o wide
for host in localhost:3000 reports-api:80; do
  kubectl -n devops-test exec deployment/reports-api -- node -e "fetch('http://$host/ready',{signal:AbortSignal.timeout(5000)}).then(r=>console.log(r.status))"
done
```

3. **Pods listos pero Service inaccesible.** Se espera 200 directo y fallo de conexión por Service. El targetPort original apunta a 8080 y Node escucha en 3000. Conservé el puerto 80 del Service y corregí el destino a 3000.

```bash
scripts/troubleshoot.sh fixed
kubectl -n devops-test get pods
```

La etapa fixed funciona también sin la rama remota. El criterio de cierre es que todos los pods estén Ready y que /ready devuelva 200 por el Service. Guardar la salida antes de eliminar el clúster de pruebas con `kind delete cluster --name kambista`.

### Alcance verificado durante la preparación

Pasaron las tres pruebas de la API, lint, ShellCheck, actionlint, render de ambos ambientes y validación de esquema Kubernetes 1.32. Se reprodujeron el 404 de /readiness y el 503 de /ready sin MongoDB. La prueba con MongoDB simulado no cubre el despliegue real. Quedan pendientes Compose, kind con MongoDB real, los síntomas y la corrección en el clúster, publicación en GHCR y ejecuciones de QA y producción.
