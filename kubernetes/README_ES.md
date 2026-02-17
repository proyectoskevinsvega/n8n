# n8n en Kubernetes - Guía Profesional

## 🎯 Descripción General

Este directorio contiene **manifiestos YAML listos para producción** para desplegar **n8n en Kubernetes**, la plataforma de orquestación de contenedores más potente para entornos empresariales.

**Kubernetes (K8s)** proporciona:
- ✅ Orquestación automática de contenedores
- ✅ Auto-escalado horizontal y vertical
- ✅ Alta disponibilidad y tolerancia a fallos
- ✅ Gestión automática de recursos
- ✅ Self-healing y recuperación
- ✅ Rolling updates sin downtime

---

## 📋 Contenido del Directorio

```
kubernetes/
├── README.md                                    # Documentación original (en inglés)
├── namespace.yaml                              # Namespace de n8n
├── postgres-secret.yaml                        # Secretos PostgreSQL
├── postgres-configmap.yaml                     # ConfigMap con script init
├── postgres-deployment.yaml                    # Deployment de PostgreSQL
├── postgres-service.yaml                       # Service de PostgreSQL
├── postgres-claim0-persistentvolumeclaim.yaml  # PVC para datos PostgreSQL
├── n8n-deployment.yaml                         # Deployment de n8n
├── n8n-service.yaml                            # Service de n8n
├── n8n-claim0-persistentvolumeclaim.yaml       # PVC para datos n8n
└── LICENSE                                     # Licencia
```

---

## 🏗️ Arquitectura de Kubernetes

```
┌────────────────────────────────────────────────────────────┐
│                   KUBERNETES CLUSTER                       │
│                                                            │
│  ┌────────────────────────────────────────────────────┐  │
│  │  Namespace: n8n                                    │  │
│  │                                                    │  │
│  │  ┌─────────────────────┐  ┌──────────────────┐   │  │
│  │  │  n8n Deployment    │  │ PostgreSQL Pod   │   │  │
│  │  │                     │  │                  │   │  │
│  │  │ ┌───────────────┐  │  │ ┌──────────────┐ │   │  │
│  │  │ │  n8n Container│  │  │ │PostgreSQL DB │ │   │  │
│  │  │ │ Port: 5678    │  │  │ │Port: 5432    │ │   │  │
│  │  │ └───────────────┘  │  │ └──────────────┘ │   │  │
│  │  └─────────────────────┘  └──────────────────┘   │  │
│  │           │                      │               │  │
│  │           ▼                      ▼               │  │
│  │  ┌──────────────────────┐  ┌──────────────┐    │  │
│  │  │ PersistentVolume     │  │ PersistentVol│    │  │
│  │  │ n8n-claim0 (2Gi)     │  │ PostgreSQL   │    │  │
│  │  │                      │  │ (300Gi)      │    │  │
│  │  └──────────────────────┘  └──────────────┘    │  │
│  │                                                    │  │
│  │  ┌─────────────────────────────────────────────┐ │  │
│  │  │ Services (Ingress points)                   │ │  │
│  │  │ ├─ n8n-service (LoadBalancer)              │ │  │
│  │  │ └─ postgres-service (ClusterIP)            │ │  │
│  │  └─────────────────────────────────────────────┘ │  │
│  └────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────┘
```

---

## 📂 Análisis Detallado de Manifiestos

### 1. **namespace.yaml** - Espacio de Nombres

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: n8n
```

**Propósito:**
- Aislar n8n en su propio namespace
- Evitar conflictos con otros aplicaciones
- Facilitar RBAC (control de acceso)
- Organizar recursos lógicamente

**Verificar:**
```bash
kubectl get namespace n8n
kubectl describe namespace n8n
```

---

### 2. **postgres-secret.yaml** - Secretos PostgreSQL

```yaml
apiVersion: v1
kind: Secret
metadata:
  namespace: n8n
  name: postgres-secret
type: Opaque
stringData:
  POSTGRES_USER: changeUser
  POSTGRES_PASSWORD: changePassword
  POSTGRES_DB: n8n
  POSTGRES_NON_ROOT_USER: changeUser
  POSTGRES_NON_ROOT_PASSWORD: changePassword
```

**Componentes:**
| Variable | Propósito |
|----------|-----------|
| `POSTGRES_USER` | Usuario root de PostgreSQL |
| `POSTGRES_PASSWORD` | Contraseña del usuario root |
| `POSTGRES_DB` | Base de datos a crear |
| `POSTGRES_NON_ROOT_USER` | Usuario limitado (mejor seguridad) |
| `POSTGRES_NON_ROOT_PASSWORD` | Contraseña usuario limitado |

**⚠️ Consideraciones de Seguridad:**
- Nunca commitear secretos al repositorio
- Usar `kubectl create secret` para crear dinámicamente
- Considerar Sealed Secrets o External Secrets en producción
- Encriptar etcd en cluster

**Generar Secreto desde Línea de Comandos:**
```bash
# Opción 1: Interactivo
kubectl create secret generic postgres-secret \
  --from-literal=POSTGRES_USER=postgres \
  --from-literal=POSTGRES_PASSWORD=$(openssl rand -base64 32) \
  --from-literal=POSTGRES_DB=n8n \
  --from-literal=POSTGRES_NON_ROOT_USER=n8n_user \
  --from-literal=POSTGRES_NON_ROOT_PASSWORD=$(openssl rand -base64 32) \
  --namespace=n8n \
  --dry-run=client -o yaml > postgres-secret.yaml

# Opción 2: Aplicar directamente
kubectl apply -f postgres-secret.yaml
```

**Verificar Secreto:**
```bash
kubectl get secrets -n n8n
kubectl describe secret postgres-secret -n n8n
```

---

### 3. **postgres-configmap.yaml** - Configuración PostgreSQL

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: init-data
  namespace: n8n
data:
  init-data.sh: |
    #!/bin/bash
    set -e
    if [ -n "${POSTGRES_NON_ROOT_USER:-}" ] && [ -n "${POSTGRES_NON_ROOT_PASSWORD:-}" ]; then
        psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
            CREATE USER "${POSTGRES_NON_ROOT_USER}" WITH PASSWORD '${POSTGRES_NON_ROOT_PASSWORD}';
            GRANT ALL PRIVILEGES ON DATABASE ${POSTGRES_DB} TO "${POSTGRES_NON_ROOT_USER}";
            GRANT ALL ON SCHEMA public TO "${POSTGRES_NON_ROOT_USER}";
        EOSQL
    else
        echo "SETUP INFO: No Environment variables given!"
    fi
```

**Propósito:**
- Script que se ejecuta en el primer inicio de PostgreSQL
- Crea usuario no-root con permisos limitados
- Implementa principio de mínimos privilegios

**Montaje:**
```yaml
volumeMounts:
  - name: init-data
    mountPath: /docker-entrypoint-initdb.d/init-n8n-user.sh
    subPath: init-data.sh
```

**Verificar:**
```bash
kubectl get configmap -n n8n
kubectl describe configmap init-data -n n8n
```

---

### 4. **postgres-deployment.yaml** - Despliegue PostgreSQL

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    service: postgres-n8n
  name: postgres
  namespace: n8n
spec:
  replicas: 1
  selector:
    matchLabels:
      service: postgres-n8n
  # ... configuración del pod ...
```

**Características Principales:**

**Image y Versión:**
```yaml
image: postgres:18  # PostgreSQL 18 (última versión estable)
```

**Recursos:**
```yaml
resources:
  limits:
    cpu: "4"
    memory: 4Gi        # Máximo 4 CPU y 4GB RAM
  requests:
    cpu: "1"
    memory: 2Gi        # Solicitar mínimo 1 CPU y 2GB RAM
```

**Estrategia de Actualización:**
```yaml
strategy:
  rollingUpdate:
    maxSurge: 1        # Máximo 1 pod adicional durante update
    maxUnavailable: 1  # Máximo 1 pod no disponible
```

**Variables de Entorno:**
- Se inyectan desde `postgres-secret.yaml`
- Se referencian en el deployment

**Volumes:**
```yaml
volumeMounts:
  - name: postgresql-pv
    mountPath: /var/lib/postgresql/data  # Datos persistentes
  - name: init-data
    mountPath: /docker-entrypoint-initdb.d/init-n8n-user.sh
```

**Verificar:**
```bash
kubectl get deployment -n n8n
kubectl describe deployment postgres -n n8n
kubectl logs -n n8n -l service=postgres-n8n
```

---

### 5. **postgres-service.yaml** - Servicio PostgreSQL

```yaml
apiVersion: v1
kind: Service
metadata:
  name: postgres-service
  namespace: n8n
spec:
  clusterIP: None      # Headless Service (sin IP virtual)
  ports:
    - port: 5432
      targetPort: 5432
  selector:
    service: postgres-n8n
```

**Tipos de Service:**
- **ClusterIP** (None/Headless): Acceso interno sin IP balanceada
- **LoadBalancer**: Expone externamente (n8n lo usa)
- **NodePort**: Puerto en el nodo
- **ExternalName**: Apunta a un DNS externo

**DNS Interno:**
```
postgres-service.n8n.svc.cluster.local:5432
```

**Verificar:**
```bash
kubectl get service -n n8n
kubectl describe service postgres-service -n n8n
```

---

### 6. **postgres-claim0-persistentvolumeclaim.yaml** - Almacenamiento PostgreSQL

```yaml
kind: PersistentVolumeClaim
apiVersion: v1
metadata:
  name: postgresql-pv
  namespace: n8n
spec:
  accessModes:
    - ReadWriteOnce    # Solo un nodo puede leer y escribir
  resources:
    requests:
      storage: 300Gi   # 300 GB de almacenamiento
```

**Modos de Acceso:**
- `ReadWriteOnce` (RWO): Un nodo, lectura/escritura
- `ReadOnlyMany` (ROX): Múltiples nodos, solo lectura
- `ReadWriteMany` (RWX): Múltiples nodos, lectura/escritura

**Requisitos de Almacenamiento:**
- La clase de almacenamiento disponible debe soportar RWO
- 300GB es un espacio generoso para datos de n8n
- Ajustar según necesidad real

**Verificar:**
```bash
kubectl get pvc -n n8n
kubectl describe pvc postgresql-pv -n n8n
```

---

### 7. **n8n-deployment.yaml** - Despliegue n8n

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: n8n
  namespace: n8n
spec:
  replicas: 1
  strategy:
    type: Recreate    # Elimina pod anterior antes de crear nuevo
```

**Init Container (Permisos):**
```yaml
initContainers:
  - name: volume-permissions
    image: busybox:1.36
    command: ["sh", "-c", "chown 1000:1000 /data"]
```
- Cambia propietario de /data a UID 1000 (usuario n8n)
- Se ejecuta ANTES del contenedor principal

**Delay de Inicio:**
```yaml
args:
  - -c
  - sleep 5; n8n start  # Espera 5 segundos antes de iniciar
```
- Da tiempo a PostgreSQL para estar listo
- Evita errores de conexión

**Variables de Entorno:**
```yaml
- name: DB_TYPE
  value: postgresdb
- name: DB_POSTGRESDB_HOST
  value: postgres-service.n8n.svc.cluster.local
```

**Recursos:**
```yaml
resources:
  requests:
    memory: "250Mi"    # Mínimo 250MB RAM
  limits:
    memory: "500Mi"    # Máximo 500MB RAM
```

**Verificar:**
```bash
kubectl get deployment -n n8n
kubectl describe deployment n8n -n n8n
kubectl logs -n n8n -l service=n8n
```

---

### 8. **n8n-service.yaml** - Servicio n8n

```yaml
apiVersion: v1
kind: Service
metadata:
  name: n8n
  namespace: n8n
spec:
  type: LoadBalancer    # Expone externamente
  ports:
    - port: 5678
      targetPort: 5678
  selector:
    service: n8n
```

**LoadBalancer:**
- Obtiene IP externa automáticamente
- En cloud (AWS, GCP, Azure): IP pública asignada
- En on-premise: Requiere MetalLB u otro controller

**Acceso:**
```bash
# Obtener IP externa
kubectl get service n8n -n n8n

# Acceder a n8n
http://<EXTERNAL-IP>:5678
```

**Verificar:**
```bash
kubectl get service -n n8n
kubectl describe service n8n -n n8n
```

---

### 9. **n8n-claim0-persistentvolumeclaim.yaml** - Almacenamiento n8n

```yaml
kind: PersistentVolumeClaim
metadata:
  name: n8n-claim0
  namespace: n8n
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 2Gi      # 2GB para datos de n8n
```

**Almacena:**
- Configuración de n8n
- Flujos guardados (workflows)
- Credenciales encriptadas
- Historial de ejecuciones

**Verificar:**
```bash
kubectl get pvc -n n8n
kubectl describe pvc n8n-claim0 -n n8n
```

---

## 🚀 Guía de Despliegue

### Requisitos Previos

```bash
# Verificar Kubernetes está instalado
kubectl version --client

# Verificar acceso al cluster
kubectl cluster-info

# Verificar nodos disponibles
kubectl get nodes

# Verificar storage classes
kubectl get storageclass
```

### Paso 1: Preparar Secretos

```bash
# Crear secreto con valores seguros
kubectl create secret generic postgres-secret \
  --from-literal=POSTGRES_USER=postgres \
  --from-literal=POSTGRES_PASSWORD=$(openssl rand -base64 32) \
  --from-literal=POSTGRES_DB=n8n \
  --from-literal=POSTGRES_NON_ROOT_USER=n8n_user \
  --from-literal=POSTGRES_NON_ROOT_PASSWORD=$(openssl rand -base64 32) \
  --namespace=n8n \
  --dry-run=client -o yaml > postgres-secret-generated.yaml

# Revisar el archivo generado
cat postgres-secret-generated.yaml
```

### Paso 2: Desplegar Namespace

```bash
kubectl apply -f namespace.yaml

# Verificar
kubectl get namespace n8n
```

### Paso 3: Desplegar Secretos

```bash
# Opción A: Usar archivo generado con valores seguros
kubectl apply -f postgres-secret-generated.yaml

# Opción B: O editar el archivo default (NO RECOMENDADO para producción)
kubectl apply -f postgres-secret.yaml

# Verificar
kubectl get secrets -n n8n
```

### Paso 4: Desplegar ConfigMap

```bash
kubectl apply -f postgres-configmap.yaml

# Verificar
kubectl get configmap -n n8n
```

### Paso 5: Desplegar PersistentVolumeClaim

```bash
# PostgreSQL
kubectl apply -f postgres-claim0-persistentvolumeclaim.yaml

# n8n
kubectl apply -f n8n-claim0-persistentvolumeclaim.yaml

# Verificar
kubectl get pvc -n n8n
```

### Paso 6: Desplegar PostgreSQL

```bash
# Deployment
kubectl apply -f postgres-deployment.yaml

# Service
kubectl apply -f postgres-service.yaml

# Verificar
kubectl get deployment -n n8n
kubectl get pods -n n8n
kubectl logs -n n8n -l service=postgres-n8n
```

### Paso 7: Esperar a que PostgreSQL esté Listo

```bash
# Esperar a que PostgreSQL esté Running
kubectl wait --for=condition=Ready pod \
  -l service=postgres-n8n \
  -n n8n \
  --timeout=300s

# Verificar logs
kubectl logs -n n8n -l service=postgres-n8n | tail -20
```

### Paso 8: Desplegar n8n

```bash
# Deployment
kubectl apply -f n8n-deployment.yaml

# Service
kubectl apply -f n8n-service.yaml

# Verificar
kubectl get deployment -n n8n
kubectl get pods -n n8n
kubectl get service -n n8n
```

### Paso 9: Esperar a que n8n esté Listo

```bash
# Esperar a que n8n esté Running
kubectl wait --for=condition=Ready pod \
  -l service=n8n \
  -n n8n \
  --timeout=300s

# Verificar logs
kubectl logs -n n8n -l service=n8n
```

### Paso 10: Obtener URL de Acceso

```bash
# Obtener IP externa
kubectl get service n8n -n n8n

# Esperar a que asigne IP (puede tardar)
kubectl get service n8n -n n8n --watch

# Una vez que tenga IP EXTERNAL
curl -I http://<EXTERNAL-IP>:5678
```

---

## 🔧 Comandos Comunes Kubernetes

### Monitoreo

```bash
# Ver todos los pods
kubectl get pods -n n8n

# Ver pods con más detalles
kubectl get pods -n n8n -o wide

# Ver estado de pods
kubectl describe pod <pod-name> -n n8n

# Ver logs en tiempo real
kubectl logs -n n8n -l service=n8n -f

# Ver recursos consumidos
kubectl top pods -n n8n
kubectl top nodes
```

### Diagnóstico

```bash
# Ejecutar comando en pod
kubectl exec -it <pod-name> -n n8n -- /bin/bash

# Probar conectividad a PostgreSQL desde n8n
kubectl exec -it <n8n-pod-name> -n n8n -- \
  psql -h postgres-service -U n8n_user -d n8n -c "SELECT 1"

# Ver eventos del cluster
kubectl describe events -n n8n

# Ver descriptionción detallada de deployment
kubectl describe deployment n8n -n n8n
```

### Escalado

```bash
# Aumentar replicas de n8n
kubectl scale deployment n8n --replicas=3 -n n8n

# Ver cambio en tiempo real
kubectl get deployment n8n -n n8n --watch
```

### Actualizaciones

```bash
# Actualizar imagen de n8n
kubectl set image deployment/n8n \
  n8n=n8nio/n8n:1.0.0 \
  -n n8n

# Ver rollout status
kubectl rollout status deployment/n8n -n n8n

# Rollback si hay problema
kubectl rollout undo deployment/n8n -n n8n
```

### Limpiar Recursos

```bash
# Eliminar todos los recursos de n8n
kubectl delete namespace n8n

# O eliminar recursos individuales
kubectl delete deployment n8n -n n8n
kubectl delete service n8n -n n8n
kubectl delete pvc n8n-claim0 -n n8n
```

---

## 🔐 Seguridad en Kubernetes

### NetworkPolicy (Firewall K8s)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: n8n-network-policy
  namespace: n8n
spec:
  podSelector:
    matchLabels:
      service: n8n
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              name: n8n
      ports:
        - protocol: TCP
          port: 5678
```

### RBAC (Control de Acceso)

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: n8n-role
  namespace: n8n
rules:
  - apiGroups: [""]
    resources: ["pods", "services"]
    verbs: ["get", "list", "watch"]
```

### Pod Security Policy

```yaml
apiVersion: policy/v1beta1
kind: PodSecurityPolicy
metadata:
  name: n8n-restricted
spec:
  privileged: false
  allowPrivilegeEscalation: false
  requiredDropCapabilities:
    - ALL
  volumes:
    - 'configMap'
    - 'emptyDir'
    - 'projected'
    - 'secret'
    - 'downwardAPI'
    - 'persistentVolumeClaim'
  hostNetwork: false
  hostIPC: false
  hostPID: false
  runAsUser:
    rule: 'MustRunAsNonRoot'
  seLinux:
    rule: 'MustRunAs'
```

---

## 📊 Monitoreo y Logging

### Prometheus + Grafana

```bash
# Ver métricas de pods
kubectl top pods -n n8n
kubectl top nodes

# Describir node
kubectl describe node <node-name>
```

### ELK Stack (Elasticsearch, Logstash, Kibana)

```bash
# Centralizar logs
kubectl logs -n n8n -l service=n8n --timestamps=true
```

### Alertas

```yaml
# Crear alert si n8n no está Running
apiVersion: v1
kind: Pod
metadata:
  name: n8n-alerting
spec:
  containers:
    - name: watcher
      image: busybox
      command: ['sh', '-c', 'while true; do kubectl get pods -n n8n; sleep 60; done']
```

---

## 🐛 Solución de Problemas

### Pod no inicia

```bash
# Ver logs
kubectl logs -n n8n <pod-name>

# Ver eventos
kubectl describe pod -n n8n <pod-name>

# Causas comunes:
# - ImagePullBackOff: Imagen no encontrada
# - Pending: No hay recursos
# - CrashLoopBackOff: Contenedor falla al iniciar
```

### PostgreSQL no responde

```bash
# Verificar pod
kubectl get pods -n n8n -l service=postgres-n8n

# Ver logs
kubectl logs -n n8n -l service=postgres-n8n

# Probar conexión
kubectl exec -it <n8n-pod> -n n8n -- \
  psql -h postgres-service -U n8n_user -d n8n -c "SELECT version()"
```

### PVC en Pending

```bash
# Ver detalles
kubectl describe pvc postgresql-pv -n n8n

# Verificar storage class
kubectl get storageclass

# Si no hay, crear una:
kubectl apply -f - <<EOF
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: standard
provisioner: kubernetes.io/aws-ebs
parameters:
  type: gp2
  iops: "3000"
  throughput: "125"
EOF
```

### LoadBalancer sin IP Externa

```bash
# En on-premise, instalar MetalLB
kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/main/config/manifests/metallb-native.yaml

# Configurar rango de IPs
kubectl apply -f - <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  namespace: metallb-system
  name: config
data:
  config: |
    address-pools:
    - name: default
      protocol: layer2
      addresses:
      - 192.168.1.240-192.168.1.250
EOF
```

---

## 📈 Escalabilidad Horizontal

### Aumentar Replicas de n8n

```bash
# Editar deployment
kubectl edit deployment n8n -n n8n

# O usar scale
kubectl scale deployment n8n --replicas=3 -n n8n

# Verificar
kubectl get deployment n8n -n n8n
kubectl get pods -n n8n -l service=n8n
```

**Limitaciones:**
- PostgreSQL sigue siendo single (replicas: 1)
- Para HA PostgreSQL, considerar StatefulSet
- n8n con múltiples replicas requiere shared storage

---

## 💾 Backups

### Backup de Base de Datos

```bash
# Conectarse a PostgreSQL
POSTGRES_POD=$(kubectl get pod -n n8n -l service=postgres-n8n -o jsonpath='{.items[0].metadata.name}')

# Hacer dump
kubectl exec -it $POSTGRES_POD -n n8n -- \
  pg_dump -U n8n_user -d n8n | gzip > n8n_backup_$(date +%Y%m%d).sql.gz

# Restaurar
gunzip < n8n_backup.sql.gz | \
  kubectl exec -i $POSTGRES_POD -n n8n -- \
  psql -U n8n_user -d n8n
```

### Backup de PVC

```bash
# Usar volumen snapshot
kubectl apply -f - <<EOF
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: n8n-snapshot
  namespace: n8n
spec:
  volumeSnapshotClassName: default
  source:
    persistentVolumeClaimName: n8n-claim0
EOF

# Ver snapshots
kubectl get volumesnapshot -n n8n
```

---

## 🔄 Rolling Updates

### Actualizar n8n

```bash
# Opción 1: Edit deployment
kubectl edit deployment n8n -n n8n
# Cambiar spec.template.spec.containers[0].image

# Opción 2: Set image
kubectl set image deployment/n8n \
  n8n=n8nio/n8n:1.1.0 \
  -n n8n

# Ver progreso
kubectl rollout status deployment/n8n -n n8n --watch

# Si hay problema, rollback
kubectl rollout undo deployment/n8n -n n8n

# Ver historial
kubectl rollout history deployment/n8n -n n8n
```

---

## 📋 Checklist Pre-Producción

- [ ] Secretos generados con valores seguros
- [ ] Storage class disponible en cluster
- [ ] Recursos suficientes (CPU, RAM, Disk)
- [ ] Backup strategy definida
- [ ] Logging centralizado configurado
- [ ] Monitoring y alertas activas
- [ ] NetworkPolicy implementada
- [ ] RBAC configurado
- [ ] Pod Security Policy aplicada
- [ ] Resource requests/limits definidos
- [ ] Probes de salud (liveness/readiness) configuradas
- [ ] Ingress controller configurado (para HTTPS)

---

## 📞 Recursos Adicionales

### Documentación Oficial

- **Kubernetes Docs**: https://kubernetes.io/docs/
- **kubectl Cheatsheet**: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- **n8n on Kubernetes**: https://docs.n8n.io/hosting/
- **PostgreSQL on K8s**: https://www.postgresql.org/docs/

### Herramientas Útiles

- **Helm**: Gestor de paquetes K8s - https://helm.sh/
- **Kustomize**: Gestor de configuración - https://kustomize.io/
- **ArgoCD**: GitOps para K8s - https://argoproj.github.io/cd/
- **Prometheus**: Monitoreo - https://prometheus.io/
- **Grafana**: Visualización - https://grafana.com/

---

## 🎯 Comparativa: Docker Compose vs Kubernetes

| Aspecto | Docker Compose | Kubernetes |
|--------|---|---|
| **Complejidad** | ⭐ Baja | ⭐⭐⭐⭐ Alta |
| **Escalabilidad** | Media | ✅ Infinita |
| **Auto-scaling** | ❌ | ✅ |
| **Self-healing** | ❌ | ✅ |
| **Balanceo de carga** | Manual | ✅ Automático |
| **Rolling updates** | Manual | ✅ Automático |
| **Ideal para** | Desarrollo | Producción empresarial |
| **Curva aprendizaje** | Rápida | Lenta |
| **Overhead** | Bajo | Medio-Alto |

---

## 🚀 Próximos Pasos para Producción

1. **Helm Chart**: Crear chart para despliegue templado
2. **ArgoCD**: Implementar GitOps
3. **Ingress**: Agregar Ingress Controller para HTTPS
4. **Cert-Manager**: Certificados automáticos (Let's Encrypt)
5. **Monitoring**: Prometheus + Grafana
6. **Logging**: ELK Stack o Loki
7. **Backup Automation**: Velero para backups automáticos
8. **Disaster Recovery**: Plan de recuperación ante desastres

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Kubernetes Versión**: >= 1.19  
**Estado**: Production-Ready ✓

