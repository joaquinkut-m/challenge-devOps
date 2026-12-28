#!/usr/bin/env bash
set -euo pipefail
ns=${1:?namespace}
service=${2:-reports-api}
env_name=${3:-qa}
k=(kubectl -n "$ns")
# rollout status ya exige réplicas nuevas disponibles e ignora los pods en Terminating.
for name in mongodb "$service"; do
  "${k[@]}" rollout status "deployment/$name" --timeout=240s
done
# El Deployment nace con una réplica y el HPA sube al mínimo: hay que esperar a que lo haga.
min=$("${k[@]}" get hpa "$service" --ignore-not-found -o jsonpath='{.spec.minReplicas}')
for _ in {1..30}; do
  ready=$("${k[@]}" get deployment "$service" -o jsonpath='{.status.readyReplicas}')
  if (( ${ready:-0} >= ${min:-1} )); then break; fi
  sleep 3
done
(( ${ready:-0} >= ${min:-1} )) || { echo "Solo hay ${ready:-0} réplicas listas de ${min:-1}" >&2; exit 1; }
"${k[@]}" get pods,svc,endpointslices
# El cliente usa la red del pod y el DNS del Service, sin port-forward.
"${k[@]}" exec -i "deployment/$service" -- node - "$service" "$env_name" <<'JS'
const [service,env]=process.argv.slice(2);
async function request(path, expected, options) {
  const r=await fetch('http://'+service+':80'+path,{signal:AbortSignal.timeout(6000),...options});
  console.log(path,r.status);
  if(r.status!==expected) throw Error(await r.text());
  return r.json();
}
(async()=>{
  await request('/health',200);
  const ready=await request('/ready',200);
  if(ready.status!=='ready') throw Error('Respuesta inesperada');
  const report=await request('/reports',201,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({title:'Smoke test',description:'Verificación de escritura'})});
  if(!report.id || !report.location || report.environment!==env) throw Error(JSON.stringify(report));
  console.log(report.environment,report.id,report.location);
})().catch(e=>{console.error(e);process.exitCode=1});
JS
