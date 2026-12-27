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

Las sondas de arranque y vida usan `/health`. Si MongoDB deja de responder, `/ready` permite retirar el pod del tráfico sin reiniciar un proceso sano. El despliegue permite una réplica adicional y cero indisponibles durante actualizaciones. Como la API cierra el puerto en cuanto recibe SIGTERM, un `preStop` de 5 segundos da tiempo a retirar el pod del Service. En dos rollouts seguidos bajo carga (`scripts/load-test.sh reports-qa`) pasé de 18 conexiones rechazadas a 0 en unas 71 000 peticiones. El PodDisruptionBudget exige una disponible ante desalojos voluntarios. Un fallo del único nodo de kind puede afectar a ambas.

### Ejecución local

Desde la raíz con Bash (en Windows recomiendo WSL2), Git, Docker con Compose v2, Node 24, ShellCheck, Skaffold 2.16.1, kind 0.31.0 (Kubernetes 1.35) y un kubectl compatible. En una copia extraída de ZIP, ejecutar primero `chmod +x scripts/*.sh`.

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

El workflow publica en `ghcr.io/<propietario>/reports-api:vN` con GITHUB_TOKEN. N es el número de ejecución del workflow llamador, compartido entre ambientes. Puede haber saltos por fallos y despliegues manuales. El resumen registra imagen y digest. Una etiqueta publicada nunca se sobrescribe: un reintento reutiliza la imagen si es del mismo commit, la construye si aún no existe y falla si pertenece a otro commit. Producción solo se acepta desde `main`, también al lanzarla a mano. Ante un 403 revisar permisos del paquete para el fork.

Para volver atrás desde Actions, con el workflow ya en main, abrir Kambista → Run workflow, elegir ambiente (para producción, desde la rama `main`) e indicar una etiqueta publicada y verificada, por ejemplo `v2`. Se descarga esa imagen y se aplican los manifiestos de la referencia seleccionada. Dejar la versión vacía genera una nueva. El rollback de imagen no restaura datos. En el clúster local, tras desplegar `v1`, publicar una segunda versión y volver a la primera:

```bash
docker build -t reports-api:v2 .
scripts/deploy.sh qa reports-api reports-api:v2
kubectl -n reports-qa rollout history deployment/reports-api
kubectl -n reports-qa rollout undo deployment/reports-api
scripts/verify.sh reports-qa reports-api qa
```

### Diagnóstico y troubleshooting

`scripts/diagnose.sh reports-qa` reúne estado, eventos, descripciones y logs actuales y anteriores. En Actions revisar también el artefacto evidence. Para ImagePullBackOff comprobar etiqueta, contexto y carga con kind. Ante un 503 en /ready revisar primero los logs y los EndpointSlices de MongoDB.

Reproduje los errores en kind 0.31.0 (Kubernetes 1.35) aplicando los manifiestos originales sin cambios. Cada fallo oculta al siguiente, por eso los corregí de uno en uno. Se necesita un clúster de laboratorio y la imagen local `reports-api:v1`. El script lee los originales con `git show`, sin sobrescribir los corregidos.

```bash
git fetch origin broken-deployment:refs/remotes/origin/broken-deployment
scripts/troubleshoot.sh original
```

| # | Síntoma | Causa | Corrección |
|---|---|---|---|
| 1 | `ErrImagePull` / `ImagePullBackOff` | `deployment.yaml` usa `reports-api:v0`, una imagen que no existe en el nodo ni en Docker Hub | `image: reports-api:v1`, cargada con `kind load` |
| 2 | `CrashLoopBackOff` | El ConfigMap define `MONGO_URL` y `src/config.js` exige `MONGODB_URI` | Renombrar la clave en `configmap.yaml` |
| 3 | `Running` pero `0/1` | La readiness consulta `/readiness`, que no existe en la API | `path: /ready` en `deployment.yaml` |
| 4 | Pods `1/1`, Service con `ECONNREFUSED` | `targetPort: 8080` y Node escucha en 3000 | `targetPort: 3000` en `service.yaml` |

**1. La imagen no se descarga.** Los eventos muestran `Failed to pull image "reports-api:v0" ... pull access denied, repository does not exist`.

```bash
kubectl -n devops-test get pods
kubectl -n devops-test get events --sort-by=.metadata.creationTimestamp
scripts/troubleshoot.sh image    # corrige y pasa al siguiente fallo
```

**2. El proceso termina al arrancar.** El log dice `Error: Falta la variable de entorno MONGODB_URI`. Un cambio en el ConfigMap no llega a procesos ya iniciados, así que también hay que reiniciar el Deployment.

```bash
kubectl -n devops-test get pods    # elegir el pod en CrashLoopBackOff
kubectl -n devops-test logs <pod> --previous
kubectl -n devops-test get configmap reports-api -o yaml
scripts/troubleshoot.sh config
```

**3. El pod corre pero no está listo.** El evento es `Readiness probe failed: HTTP probe failed with statuscode: 404`. Dentro del pod, `/health` y `/ready` responden 200 y `/readiness` responde 404: falla la sonda, no la API.

```bash
kubectl -n devops-test describe pods -l app=reports-api
scripts/troubleshoot.sh probe
```

**4. Los pods están listos pero el Service no responde.** `localhost:3000/ready` da 200 dentro del pod y `reports-api:80/ready` da `ECONNREFUSED`. Los EndpointSlices tienen las IP correctas con el puerto 8080: el selector funciona y el error está en el puerto.

```bash
kubectl -n devops-test get endpointslices
for host in localhost:3000 reports-api:80; do
  kubectl -n devops-test exec deployment/reports-api -- node -e "fetch('http://$host/ready').then(r=>console.log('$host',r.status)).catch(e=>console.log('$host',e.cause.code))"
done
scripts/troubleshoot.sh fixed
```

**Resultado.** Los tres pods quedan `1/1` y `verify.sh` obtiene por el Service `/health` 200, `/ready` 200 y `POST /reports` 201. La etapa `fixed` funciona también sin la rama remota. Para borrar el laboratorio: `kind delete cluster --name kambista`.

### Alcance verificado

| Prueba | Resultado |
|---|---|
| Pruebas de la API, ESLint, ShellCheck, actionlint y render de ambos ambientes | Correcto |
| Compose con MongoDB real | 200, 200 y 201 |
| Despliegue de QA y producción en kind local | Correcto |
| Rollback local de `v2` a `v1` con `rollout undo` | Correcto |
| Cuatro fallos de `broken-deployment` | Reproducidos y corregidos |
| Publicación en GHCR y ejecuciones de QA y producción en Actions | Pendiente |
