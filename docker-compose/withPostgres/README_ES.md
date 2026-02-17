# n8n con PostgreSQL - Guía Profesional

## 📋 Descripción General

Este directorio contiene una configuración Docker Compose **simple y monolítica** para desplegar **n8n con PostgreSQL**, ideal para:

- ✅ Desarrollo y testing
- ✅ Entornos pequeños y medianos
- ✅ Implementaciones sin necesidad de escalabilidad horizontal
- ✅ Reducción de complejidad operacional

**Componentes principales:**
- **PostgreSQL 16**: Base de datos relacional
- **n8n Server**: Servidor monolítico (servidor web + ejecutor de flujos integrado)

---

## 📂 Archivos en este Directorio

### 1. **docker-compose.yml**
Orquesta dos servicios principales:

```yaml
- postgres     → Base de datos PostgreSQL 16
- n8n          → Servidor n8n monolítico (UI + Motor de ejecución)
```

**Características:**
- Ejecución sincrónica (sin Redis/Worker separado)
- Configuración mínima y directa
- Ideal para cargas no críticas

### 2. **init-data.sh**
Script bash que se ejecuta al iniciar PostgreSQL por primera vez:

```bash
✓ Crear usuario limitado: ${POSTGRES_NON_ROOT_USER}
✓ Establecer contraseña de acceso
✓ Otorgar permisos sobre BD ${POSTGRES_DB}
✓ Implementar principio de seguridad (mínimos privilegios)
```

### 3. **.env**
Variables de entorno (CONFIDENCIAL - NO versionar):

```
POSTGRES_USER=postgres                      # Usuario root
POSTGRES_PASSWORD=<contraseña_segura>       # Contraseña root
POSTGRES_DB=n8n                             # Nombre BD
POSTGRES_NON_ROOT_USER=n8n_user             # Usuario limitado
POSTGRES_NON_ROOT_PASSWORD=<contraseña>     # Contraseña usuario limitado
```

**⚠️ Nota:** No incluye ENCRYPTION_KEY porque n8n puede generarla automáticamente

### 4. **README.md**
Documentación original en inglés.

---

## 🚀 Guía de Instalación

### Paso 1: Preparación

```bash
# Clonar repositorio
git clone https://github.com/n8n-io/n8n-hosting.git
cd n8n-hosting/docker-compose/withPostgres
```

### Paso 2: Configurar Variables de Entorno

```bash
# Editar archivo .env con valores SEGUROS
nano .env
```

**Generar contraseñas seguras:**
```bash
openssl rand -base64 32  # Ejecutar 2 veces para las 2 contraseñas
```

**Ejemplo de .env configurado:**
```
POSTGRES_USER=postgres
POSTGRES_PASSWORD=9mK3pL8qR2sT5uV7wX0yZ1aB4cD6eF9gH1iJ3kL5mN7oP0
POSTGRES_DB=n8n
POSTGRES_NON_ROOT_USER=n8n_user
POSTGRES_NON_ROOT_PASSWORD=oP0aB2cD4eF6gH8iJ0kL2mN4oP6qR8sT0uV2wX4yZ6aB8
```

### Paso 3: Iniciar los Servicios

```bash
# Levantar contenedores
docker-compose up -d

# Esperar ~10-15 segundos a que PostgreSQL esté listo
sleep 15

# Verificar estado
docker-compose ps
```

**Salida esperada:**
```
NAME                        STATUS              PORTS
withPostgres_postgres_1     Up (healthy)        5432/tcp
withPostgres_n8n_1          Up                  0.0.0.0:5678->5678/tcp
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
                    │   (Monolítico)          │
                    │                         │
                    │ ✓ Web UI                │
                    │ ✓ API                   │
                    │ ✓ Motor de ejecución    │
                    │ ✓ Procesamiento sync    │
                    └────────────┬────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │   PostgreSQL 16         │
                    │   (Persistencia)        │
                    │                         │
                    │ ✓ Flujos                │
                    │ ✓ Credenciales          │
                    │ ✓ Ejecuciones          │
                    │ ✓ Configuración         │
                    └─────────────────────────┘
```

---

## 📊 Diferencias: withPostgres vs withPostgresAndWorker

| Aspecto | **withPostgres** | **withPostgresAndWorker** |
|---------|-----------------|--------------------------|
| **Servicios** | 2 (PostgreSQL + n8n) | 4 (PostgreSQL + Redis + n8n + Worker) |
| **Modo ejecución** | Sincrónico | Asincrónico con colas |
| **Escalabilidad** | Limitada | Horizontal (múltiples workers) |
| **Complejidad** | Baja | Media-Alta |
| **Uso de recursos** | Bajo (~500MB) | Alto (~2GB+) |
| **Ideal para** | Desarrollo/Testing | Producción |
| **Latencia de UI** | Mayor (bloquea en ejecución) | Menor (no-bloqueante) |
| **Concurrencia** | 1 flujo a la vez | Múltiples flujos simultáneos |

---

## 📊 Flujo de Ejecución de Tareas

```
1. Usuario crea flujo en n8n Web UI
         ↓
2. n8n valida y almacena en PostgreSQL
         ↓
3. Usuario dispara ejecución
         ↓
4. n8n Server ejecuta directamente (SINCRÓNICO)
         ↓
5. Cada paso del flujo se ejecuta secuencial
         ↓
6. Resultados se guardan en PostgreSQL
         ↓
7. Web UI muestra resultado
         ↓
   ⏱️ NOTA: Usuario espera durante toda la ejecución
```

**⚠️ Comportamiento importante:**
- Las ejecuciones son **bloqueantes**: la UI espera mientras se ejecuta
- No es ideal para flujos que tarden más de unos minutos
- Solo se ejecuta **1 flujo a la vez**

---

## 🔧 Comandos Comunes

### Gestión de Servicios

```bash
# Ver estado de servicios
docker-compose ps

# Ver logs en tiempo real (n8n)
docker-compose logs -f n8n

# Ver logs de PostgreSQL
docker-compose logs -f postgres

# Reiniciar un servicio específico
docker-compose restart n8n

# Detener todos los servicios (mantiene datos)
docker-compose stop

# Iniciar después de parar
docker-compose start

# Detener y eliminar contenedores (mantiene volúmenes)
docker-compose down

# ⚠️ CUIDADO: Eliminar TODO incluyendo datos
docker-compose down -v
```

### Acceso a PostgreSQL

```bash
# Conectarse a PostgreSQL desde host
docker-compose exec postgres psql -U n8n_user -d n8n

# Ver todas las tablas
docker-compose exec postgres psql -U n8n_user -d n8n -c "\dt"

# Contar flujos almacenados
docker-compose exec postgres psql -U n8n_user -d n8n \
  -c "SELECT COUNT(*) as total_workflows FROM workflow;"

# Ver últimas ejecuciones
docker-compose exec postgres psql -U n8n_user -d n8n \
  -c "SELECT id, workflowId, startedAt, stoppedAt FROM execution ORDER BY startedAt DESC LIMIT 10;"

# Hacer backup de la BD
docker-compose exec postgres pg_dump -U n8n_user -d n8n > backup_$(date +%Y%m%d).sql

# Restaurar desde backup
docker-compose exec -T postgres psql -U n8n_user -d n8n < backup_20240115.sql
```

### Verificación de Conectividad

```bash
# Verificar conexión n8n ↔ PostgreSQL
docker-compose exec n8n psql -h postgres -U n8n_user -d n8n -c "SELECT 1"

# Ver logs de conexión
docker-compose logs n8n | grep -i "database\|connection"

# Verificar recursos consumidos
docker stats
```

---

## 🔒 Variables de Entorno Explicadas

| Variable | Descripción | Requerido | Ejemplo |
|----------|-------------|-----------|---------|
| `POSTGRES_USER` | Usuario root PostgreSQL | ✅ | `postgres` |
| `POSTGRES_PASSWORD` | Contraseña usuario root | ✅ | `changeme_root` |
| `POSTGRES_DB` | Nombre de la BD | ✅ | `n8n` |
| `POSTGRES_NON_ROOT_USER` | Usuario limitado (recomendado) | ✅ | `n8n_user` |
| `POSTGRES_NON_ROOT_PASSWORD` | Contraseña usuario limitado | ✅ | `changeme_n8n` |

**🔐 Consideraciones de Seguridad:**
- Usar **mínimo 32 caracteres aleatorios** para contraseñas
- **NUNCA** usar valores por defecto en producción
- Nunca commitear `.env` a Git (agregar a `.gitignore`)
- Almacenar en **gestor de secretos** (Vault, AWS Secrets Manager)
- Rotar contraseñas **cada 90 días** en producción

---

## 📂 Servicio PostgreSQL

### Características
- **Versión**: PostgreSQL 16 (última estable)
- **Puerto interno**: 5432
- **Volumen persistente**: `db_storage`
- **Health Check**: `pg_isready` cada 5 segundos

### Usuarios
```
┌──────────────────┬──────────────────────────────┐
│ Usuario          │ Privilegios                  │
├──────────────────┼──────────────────────────────┤
│ postgres (root)  │ Todos (superusuario)         │
│ n8n_user         │ Solo tabla n8n (recomendado) │
└──────────────────┴──────────────────────────────┘
```

### Inicialización (init-data.sh)
```bash
# Se ejecuta SOLO en el primer inicio
# Crea usuario limitado con permisos necesarios
CREATE USER n8n_user WITH PASSWORD 'xxx';
GRANT ALL PRIVILEGES ON DATABASE n8n TO n8n_user;
GRANT CREATE ON SCHEMA public TO n8n_user;
```

---

## 📂 Servicio n8n

### Características
- **Versión**: Latest (se actualiza con `docker pull`)
- **Puerto expuesto**: 5678
- **Modo de ejecución**: Sincrónico (integrado)
- **Almacenamiento**: `n8n_storage` (/home/node/.n8n)

### Variables de Entorno
```bash
DB_TYPE=postgresdb                    # Tipo de BD
DB_POSTGRESDB_HOST=postgres           # Host de PostgreSQL
DB_POSTGRESDB_PORT=5432               # Puerto PostgreSQL
DB_POSTGRESDB_DATABASE=n8n            # Nombre de BD
DB_POSTGRESDB_USER=n8n_user           # Usuario para BD
DB_POSTGRESDB_PASSWORD=xxx            # Contraseña
```

### Generación Automática de Encryption Key
n8n crea automáticamente `N8N_ENCRYPTION_KEY` si no existe, permitiendo encriptar credenciales.

---

## 💾 Estrategia de Backups

### Backup Manual de PostgreSQL
```bash
# Backup completo
docker-compose exec postgres pg_dump -U n8n_user -d n8n \
  > backup_n8n_$(date +%Y%m%d_%H%M%S).sql

# Backup comprimido
docker-compose exec postgres pg_dump -U n8n_user -d n8n \
  | gzip > backup_n8n_$(date +%Y%m%d).sql.gz

# Backup de solo flujos (tabla workflow)
docker-compose exec postgres pg_dump -U n8n_user -d n8n \
  -t workflow > workflows_$(date +%Y%m%d).sql
```

### Backup de Volumen n8n
```bash
docker run --rm \
  -v withpostgres_n8n_storage:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/n8n_config_$(date +%Y%m%d).tar.gz /data
```

### Restaurar desde Backup
```bash
# PostgreSQL
docker-compose exec -T postgres psql -U n8n_user -d n8n \
  < backup_n8n_20240115.sql

# Desde backup comprimido
gunzip < backup_n8n_20240115.sql.gz | \
  docker-compose exec -T postgres psql -U n8n_user -d n8n
```

### Automatizar Backups (Linux/Mac)
Crear archivo `backup.sh`:
```bash
#!/bin/bash
BACKUP_DIR="/backups/n8n"
mkdir -p $BACKUP_DIR

cd /ruta/del/docker-compose
docker-compose exec postgres pg_dump -U n8n_user -d n8n | \
  gzip > $BACKUP_DIR/backup_$(date +%Y%m%d_%H%M%S).sql.gz

# Mantener solo últimos 30 días
find $BACKUP_DIR -name "backup_*.sql.gz" -mtime +30 -delete
```

Agregar a crontab:
```bash
crontab -e
# Backup diario a las 2 AM
0 2 * * * /backups/scripts/backup.sh
```

---

## 🐛 Solución de Problemas

### Problema: "Connection refused" al iniciar n8n
```bash
# Causa: PostgreSQL no ha completado el health check
# Solución:
docker-compose logs postgres    # Ver logs PostgreSQL
docker-compose restart postgres # Reiniciar
docker-compose up -d n8n       # Iniciar n8n nuevamente
```

### Problema: n8n no responde en http://localhost:5678
```bash
# Verificar que el contenedor está corriendo
docker-compose ps

# Ver logs para errores
docker-compose logs -f n8n

# Verificar puerto 5678 no esté en uso
netstat -an | grep 5678

# Cambiar puerto si está ocupado (en docker-compose.yml):
ports:
  - "5679:5678"  # Usar 5679 en lugar de 5678
```

### Problema: Error "password authentication failed"
```bash
# Causa: Credenciales en .env incorrectas
# Verificar .env:
cat .env | grep POSTGRES

# Verificar que se creó el usuario:
docker-compose exec postgres psql -U postgres -d n8n \
  -c "SELECT * FROM pg_user WHERE usename = 'n8n_user';"

# Recrear: eliminar volumen y levantar nuevamente
docker-compose down -v
docker-compose up -d
```

### Problema: "No space left on device"
```bash
# Ver tamaño de volúmenes
du -sh /var/lib/docker/volumes/*/

# Limpiar volúmenes no usados
docker volume prune

# Eliminar ejecuciones viejas (PostgreSQL)
docker-compose exec postgres psql -U n8n_user -d n8n \
  -c "DELETE FROM execution WHERE startedAt < now() - interval '30 days';"
```

### Problema: Lentitud en la ejecución de flujos
```bash
# Causa 1: n8n procesando un flujo (sincrónico)
# Solución: Usar withPostgresAndWorker para escalabilidad

# Causa 2: PostgreSQL sin optimizar
# Verificar índices:
docker-compose exec postgres psql -U n8n_user -d n8n \
  -c "SELECT * FROM pg_stat_user_indexes;"

# Causa 3: Falta de recursos
# Ver consumo:
docker stats
```

---

## 📋 Checklist Pre-Producción

- [ ] Contraseñas mínimo 32 caracteres aleatorios
- [ ] `.env` agregado a `.gitignore`
- [ ] Imágenes actualizadas: `docker-compose pull`
- [ ] Health checks funcionando correctamente
- [ ] Backups automáticos configurados (cron)
- [ ] Monitoreo de logs habilitado
- [ ] SSL/TLS configurado (reverse proxy)
- [ ] Límites de recursos definidos
- [ ] Plan de recuperación ante desastres documentado
- [ ] Rotación de contraseñas planificada (cada 90 días)
- [ ] Política de auditoría de accesos

---

## 🔄 Variables de Entorno Avanzadas (Opcionales)

Agregar en `.env` para casos de uso específicos:

```bash
# Node.js
NODE_ENV=production

# Logging
N8N_LOG_LEVEL=info              # debug|info|warn|error
N8N_LOG_OUTPUT=file             # console|file

# Protocolo y cookies
N8N_PROTOCOL=http               # http|https
N8N_SECURE_COOKIE=true

# Base de datos
DB_LOGGING_ENABLED=false        # Reducir logs SQL
DB_SYNCHRONIZE=false            # No sincronizar automáticamente

# Ejecuciones
EXECUTIONS_DATA_SAVE_ON_PROGRESS=true
```

---

## 📈 Cuándo Migrar a withPostgresAndWorker

Considera migrar si:

- ❌ Los flujos tardan más de 5 minutos
- ❌ Tienes múltiples flujos ejecutándose simultáneamente
- ❌ La UI se congela durante ejecuciones
- ❌ Necesitas escalabilidad horizontal
- ❌ Tienes carga de producción crítica

**Cómo migrar:**
```bash
# 1. Hacer backup
docker-compose exec postgres pg_dump -U n8n_user -d n8n > backup.sql

# 2. Cambiar a directorio withPostgresAndWorker
cd ../withPostgresAndWorker

# 3. Restaurar backup
docker-compose exec -T postgres psql -U n8n_user -d n8n < backup.sql

# 4. Continuar en ese ambiente
```

---

## 🔗 Diagrama de Dependencias

```
docker-compose up -d
        │
        ├─→ postgres (5432)
        │   └─→ Ejecuta init-data.sh
        │       └─→ Crea usuario n8n_user
        │           └─→ Ready (healthy)
        │
        └─→ n8n (5678)
            ├─→ Espera a que postgres esté healthy
            ├─→ Se conecta a PostgreSQL
            ├─→ Carga flujos almacenados
            └─→ Web UI lista en http://localhost:5678
```

---

## 📞 Recursos Adicionales

- **Documentación oficial n8n**: https://docs.n8n.io/
- **Docker Compose**: https://docs.docker.com/compose/
- **PostgreSQL 16 Docs**: https://www.postgresql.org/docs/16/
- **GitHub n8n**: https://github.com/n8n-io/n8n
- **n8n Community Forum**: https://community.n8n.io/

---

## 📝 Notas Importantes

⚠️ **ANTES DE USAR EN PRODUCCIÓN:**

1. **Seguridad**: 
   - Cambiar TODAS las contraseñas en `.env`
   - No exponer puerto 5678 directamente a internet
   
2. **SSL/TLS**: 
   - Usar reverse proxy (nginx, Apache) con certificados
   - Usar Let's Encrypt para certificados gratuitos
   
3. **Backup**: 
   - Automatizar backups diarios de PostgreSQL
   - Almacenar backups en ubicación segura (S3, etc)
   
4. **Monitoreo**: 
   - Configurar alertas para fallos de servicios
   - Monitorear consumo de disco
   
5. **Límites**: 
   - No usar en producción para flujos que tarden +5 minutos
   - Si necesitas escalabilidad, usar `withPostgresAndWorker`
   
6. **Mantenimiento**: 
   - Actualizar imágenes regularmente: `docker-compose pull`
   - Revisar logs periódicamente
   - Documentar cambios realizados

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Responsable**: Equipo de Infraestructura  
**Tipo de Ambiente**: Desarrollo / Testing / Producción Pequeña  
**Estado**: Production-Ready ✓

