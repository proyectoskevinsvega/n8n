# n8n con PostgreSQL y Worker - Guía Profesional

## 📋 Descripción General

Este directorio contiene una configuración completa de Docker Compose para desplegar **n8n en modo distribuido** utilizando:

- **PostgreSQL 16**: Base de datos relacional para almacenar flujos, credenciales y ejecuciones
- **Redis 6-Alpine**: Sistema de colas (Bull Queue) para procesamiento asincrónico
- **n8n Server**: Servidor principal con interfaz web
- **n8n Worker**: Contenedor dedicado a ejecutar flujos de trabajo

---

## 📂 Archivos en este Directorio

### 1. **docker-compose.yml**
Orquesta los cuatro servicios principales con configuración de volúmenes, variables de entorno y health checks.

**Componentes:**
- `postgres`: Base de datos PostgreSQL 16
- `redis`: Sistema de colas en memoria
- `n8n`: Servidor principal (puerto 5678)
- `n8n-worker`: Worker para ejecutar flujos

### 2. **init-data.sh**
Script bash que se ejecuta automáticamente en el primer inicio de PostgreSQL. Su función es:

```bash
✓ Crear usuario no-root: ${POSTGRES_NON_ROOT_USER}
✓ Asignar contraseña segura
✓ Otorgar permisos sobre la BD ${POSTGRES_DB}
✓ Implementar principio de mínimos privilegios
```

### 3. **.env** 
Variables de entorno sensibles (CONFIDENCIAL - NO versionar):

```
POSTGRES_USER=postgres                      # Usuario root PostgreSQL
POSTGRES_PASSWORD=<contraseña_segura>       # Contraseña root
POSTGRES_DB=n8n                             # Nombre BD
POSTGRES_NON_ROOT_USER=n8n_user             # Usuario limitado
POSTGRES_NON_ROOT_PASSWORD=<contraseña>     # Contraseña usuario limitado
ENCRYPTION_KEY=<clave_aleatoria>            # Encriptación de datos sensibles
```

### 4. **README.md**
Documentación original en inglés.

---

## 🚀 Guía de Instalación

### Paso 1: Preparación Inicial

```bash
# Clonar repositorio
git clone https://github.com/n8n-io/n8n-hosting.git
cd n8n-hosting/docker-compose/withPostgresAndWorker
```

### Paso 2: Configurar Variables de Entorno

```bash
# Editar archivo .env con valores SEGUROS y ÚNICOS
nano .env
```

**Generar contraseñas seguras:**
```bash
openssl rand -base64 32  # Ejecutar 3 veces para obtener 3 contraseñas
```

**Ejemplo de .env configurado:**
```
POSTGRES_USER=postgres
POSTGRES_PASSWORD=7K9mP2qX4wL8vN3rS5tU6yZ1aB0cD9eF2gH4iJ6kL8mN0
POSTGRES_DB=n8n
POSTGRES_NON_ROOT_USER=n8n_user
POSTGRES_NON_ROOT_PASSWORD=5tU6yZ1aB0cD9eF2gH4iJ6kL8mN0oP3qR5sT7uV9wX1
ENCRYPTION_KEY=mN0oP3qR5sT7uV9wX1yZ2aB4cD6eF8gH0iJ2kL4mN6oP8
```

### Paso 3: Iniciar los Servicios

```bash
# Levantar todos los contenedores
docker-compose up -d

# Esperar ~15 segundos a que PostgreSQL y Redis estén listos
sleep 15

# Verificar estado
docker-compose ps
```

**Salida esperada:**
```
NAME                   STATUS              PORTS
withPostgresAndWorker_postgres_1   Up (healthy)  5432/tcp
withPostgresAndWorker_redis_1      Up (healthy)  6379/tcp
withPostgresAndWorker_n8n_1        Up            0.0.0.0:5678->5678/tcp
withPostgresAndWorker_n8n-worker_1 Up            
```

### Paso 4: Acceder a n8n

```
🌐 http://localhost:5678
```

---

## 🏗️ Arquitectura del Sistema

```
                    ┌─────────────────────────┐
                    │   USUARIO (Navegador)   │
                    │  http://localhost:5678  │
                    └────────────┬────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │   n8n Server            │
                    │   (Puerto 5678)         │
                    │   - Web UI              │
                    │   - API                 │
                    │   - Orquestador         │
                    └────────────┬────────────┘
                                 │
                ┌────────────────┼────────────────┐
                │                │                │
    ┌───────────▼──────┐ ┌──────▼───────┐ ┌────▼─────────┐
    │   PostgreSQL     │ │   Redis      │ │  n8n-worker  │
    │   (Persistencia) │ │   (Colas)    │ │  (Ejecutor)  │
    │                  │ │              │ │              │
    │ ✓ Flujos         │ │ ✓ Bull Queue │ │ ✓ Ejecuta    │
    │ ✓ Credenciales   │ │ ✓ Resultados │ │ ✓ Procesa    │
    │ ✓ Ejecuciones    │ │              │ │              │
    └──────────────────┘ └──────────────┘ └──────────────┘
```

---

## 📊 Flujo de Ejecución de Tareas

```
1. Usuario crea flujo en n8n Web UI
         ↓
2. n8n Server valida y almacena en PostgreSQL
         ↓
3. Usuario dispara ejecución
         ↓
4. n8n Server publica tarea en Redis Queue
         ↓
5. n8n-worker recibe tarea de la cola
         ↓
6. Worker ejecuta cada paso del flujo
         ↓
7. Resultados se guardan en PostgreSQL
         ↓
8. n8n Server recupera resultados
         ↓
9. Web UI muestra resultado al usuario
```

---

## 🔧 Comandos Comunes

### Gestión de Servicios

```bash
# Ver estado de todos los servicios
docker-compose ps

# Ver logs en tiempo real (servidor n8n)
docker-compose logs -f n8n

# Ver logs del worker
docker-compose logs -f n8n-worker

# Ver logs de PostgreSQL
docker-compose logs -f postgres

# Reiniciar un servicio específico
docker-compose restart n8n-worker

# Detener todos los servicios (mantiene datos)
docker-compose stop

# Iniciar después de parar
docker-compose start

# Detener y eliminar contenedores (mantiene volúmenes)
docker-compose down

# ⚠️ CUIDADO: Eliminar TODO incluyendo datos
docker-compose down -v
```

### Acceso a Bases de Datos

```bash
# Conectarse a PostgreSQL
docker-compose exec postgres psql -U n8n_user -d n8n

# Listar tablas en PostgreSQL
docker-compose exec postgres psql -U n8n_user -d n8n -c "\dt"

# Hacer backup de la BD
docker-compose exec postgres pg_dump -U n8n_user -d n8n > backup_$(date +%Y%m%d).sql

# Conectarse a Redis
docker-compose exec redis redis-cli

# Ver tareas en cola de Redis
docker-compose exec redis redis-cli KEYS "bull:*"
```

### Verificación de Salud

```bash
# Probar conectividad n8n ↔ Redis
docker-compose exec n8n redis-cli -h redis ping

# Probar conectividad n8n ↔ PostgreSQL
docker-compose exec n8n psql -h postgres -U n8n_user -d n8n -c "SELECT 1"

# Ver recursos consumidos
docker stats
```

---

## 🔒 Variables de Entorno Explicadas

| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| `POSTGRES_USER` | Usuario root de PostgreSQL | `postgres` |
| `POSTGRES_PASSWORD` | Contraseña del usuario root | `changeme_root` |
| `POSTGRES_DB` | Nombre de la base de datos | `n8n` |
| `POSTGRES_NON_ROOT_USER` | Usuario limitado (seguridad) | `n8n_user` |
| `POSTGRES_NON_ROOT_PASSWORD` | Contraseña del usuario limitado | `changeme_n8n` |
| `ENCRYPTION_KEY` | Clave para encriptar credenciales | `random_32_chars` |

**🔐 Consideraciones de Seguridad:**
- **NUNCA** usar valores por defecto en producción
- Usar mínimo **32 caracteres aleatorios** para contraseñas
- Almacenar `.env` en **gestor de secretos** (Vault, AWS Secrets Manager)
- Nunca commitear `.env` a Git (agregar a `.gitignore`)
- Rotar contraseñas **cada 90 días** en producción

---

## 🔄 Servicios Individuales

### PostgreSQL 16
- **Función**: Almacenamiento persistente de flujos y datos
- **Puerto interno**: 5432
- **Volumen**: `db_storage` (datos persistentes)
- **Health Check**: `pg_isready` cada 5 segundos
- **Usuario**: `postgres` (root) y `n8n_user` (limitado)

### Redis 6-Alpine
- **Función**: Cola de mensajes para ejecutar tareas
- **Puerto interno**: 6379
- **Volumen**: `redis_storage` (caché persistente)
- **Health Check**: `redis-cli ping` cada 5 segundos
- **Driver**: Bull Queue (procesamiento de tareas)

### n8n Server
- **Función**: Servidor principal y interfaz web
- **Puerto expuesto**: 5678
- **Modo**: `queue` (usa Redis para tareas)
- **Conecta a**: PostgreSQL + Redis
- **Almacenamiento**: `n8n_storage` (/home/node/.n8n)

### n8n-Worker
- **Función**: Ejecuta flujos de trabajo
- **Puerto**: Sin exposición (interno)
- **Comando**: `worker`
- **Conecta a**: PostgreSQL + Redis
- **Escalabilidad**: Agregar múltiples workers según demanda

---

## 📈 Escalabilidad Horizontal

Para procesar más flujos simultáneamente, agregar workers adicionales en `docker-compose.yml`:

```yaml
n8n-worker-2:
  <<: *shared
  command: worker
  depends_on:
    - n8n

n8n-worker-3:
  <<: *shared
  command: worker
  depends_on:
    - n8n
```

Luego aplicar cambios:
```bash
docker-compose up -d
```

Los nuevos workers automáticamente:
- ✓ Se conectan a PostgreSQL
- ✓ Se conectan a Redis
- ✓ Comienzan a procesar tareas de la cola

---

## 💾 Estrategia de Backups

### Backup Manual de PostgreSQL
```bash
docker-compose exec postgres pg_dump -U n8n_user -d n8n \
  | gzip > backup_n8n_$(date +%Y%m%d_%H%M%S).sql.gz
```

### Backup Manual de Volumen n8n
```bash
docker run --rm \
  -v withpostgresandworker_n8n_storage:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/n8n_$(date +%Y%m%d).tar.gz /data
```

### Restaurar desde Backup
```bash
# PostgreSQL
gunzip < backup_n8n_20240115_120000.sql.gz | \
  docker-compose exec -T postgres psql -U n8n_user -d n8n
```

---

## 🐛 Solución de Problemas

### Problema: "Connection refused" en n8n
```bash
# Causa: PostgreSQL no está listo
# Solución:
docker-compose logs postgres
docker-compose restart postgres
```

### Problema: Worker no procesa tareas
```bash
# Causa probable: Redis no responde
# Verificar:
docker-compose exec n8n-worker redis-cli -h redis ping
# Esperado: PONG

# Reiniciar:
docker-compose restart n8n-worker redis
```

### Problema: Puerto 5678 ya está en uso
```bash
# Modificar en docker-compose.yml:
ports:
  - "5679:5678"  # Usar puerto 5679 en lugar de 5678

# Luego:
docker-compose up -d
```

### Problema: "No space left on device"
```bash
# Limpiar volúmenes no usados
docker volume prune

# Ver tamaño de volúmenes
du -sh /var/lib/docker/volumes/*/

# Backup y eliminación de datos viejos
docker-compose exec postgres psql -U n8n_user -d n8n \
  -c "DELETE FROM executions WHERE startedAt < now() - interval '30 days';"
```

---

## 📋 Checklist Pre-Producción

- [ ] Contraseñas mínimo 32 caracteres aleatorios
- [ ] ENCRYPTION_KEY única y segura
- [ ] `.env` agregado a `.gitignore`
- [ ] Imágenes Docker actualizadas: `docker-compose pull`
- [ ] Health checks configurados y funcionando
- [ ] Backups automáticos configurados (cron job)
- [ ] Monitoreo de logs habilitado
- [ ] SSL/TLS configurado en reverse proxy
- [ ] Límites de recursos definidos
- [ ] Plan de recuperación ante desastres documentado
- [ ] Auditoría de permisos completada
- [ ] Pruebas de carga realizadas

---

## 📚 Variables de Entorno Adicionales (Opcionales)

Para casos de uso avanzado, agregar en `.env`:

```bash
# Node
NODE_ENV=production

# n8n Específico
N8N_LOG_LEVEL=info
N8N_PROTOCOL=http
N8N_SECURE_COOKIE=true

# Base de datos
DB_LOGGING_ENABLED=false
DB_SYNCHRONIZE=false

# Queue
QUEUE_RECOVERY_INTERVAL=60000
EXECUTIONS_DATA_SAVE_ON_PROGRESS=true
```

---

## 🔗 Diagrama de Dependencias

```
docker-compose up -d
        │
        ├─→ postgres (5432)
        │   └─→ Ejecuta init-data.sh
        │       └─→ Crea usuario n8n_user
        │
        ├─→ redis (6379)
        │   └─→ Health check OK
        │
        ├─→ n8n (5678)
        │   ├─→ Espera postgres
        │   ├─→ Espera redis
        │   └─→ Interfaz web lista
        │
        └─→ n8n-worker
            ├─→ Espera n8n
            ├─→ Se conecta a postgres
            ├─→ Se conecta a redis
            └─→ Escucha colas
```

---

## 📞 Recursos Adicionales

- **Documentación oficial n8n**: https://docs.n8n.io/
- **Docker Compose**: https://docs.docker.com/compose/
- **PostgreSQL Docs**: https://www.postgresql.org/docs/16/
- **Redis Documentation**: https://redis.io/documentation
- **GitHub n8n**: https://github.com/n8n-io/n8n

---

## 📝 Notas Importantes

⚠️ **ANTES DE USAR EN PRODUCCIÓN:**

1. **Seguridad**: Cambiar TODAS las contraseñas en `.env`
2. **SSL/TLS**: Configurar certificados (Let's Encrypt recomendado)
3. **Firewall**: Exponer solo puerto 443 (HTTPS) al internet
4. **Backups**: Automatizar respaldos diarios de PostgreSQL
5. **Monitoreo**: Configurar alertas para fallos de servicios
6. **Logs**: Centralizar logs (ELK, DataDog, etc.)
7. **Actualizaciones**: Plan regular de actualización de imágenes
8. **Capacidad**: Dimensionar recursos según carga esperada

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Responsable**: Equipo de Infraestructura  
**Estado**: Producción-Ready ✓

