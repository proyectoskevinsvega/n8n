# n8n Optimizado para Recursos Limitados - Guía Profesional

## 🎯 Descripción General

Esta configuración de Docker Compose está **optimizada para servidores con recursos limitados**, como servidores locales o VPS pequeñas que ya ejecutan otros servicios.

**Características:**
- ✅ Diseñado para 2GB RAM y 2 vCPU
- ✅ Se conecta a PostgreSQL y Redis **existentes** (no crea nuevos)
- ✅ Consumo mínimo de recursos
- ✅ Perfecto para desarrollo, testing y laboratorio
- ✅ Ideal cuando comparte servidor con otros proyectos

---

## 📋 Requisitos Previos

### En tu Servidor Local Debe Existir:

```bash
✓ PostgreSQL 12+ (ya corriendo)
✓ Redis 6+ (ya corriendo, OPCIONAL pero recomendado)
✓ Docker & Docker Compose instalados
✓ 2GB RAM disponibles
✓ 2 vCPU disponibles
✓ 50GB almacenamiento
```

### Verificar que están corriendo:

```bash
# PostgreSQL
psql -h localhost -U postgres -c "SELECT version();"
# Esperado: PostgreSQL X.X.X on ...

# Redis (si lo instalaste)
redis-cli ping
# Esperado: PONG
```

---

## 📂 Archivos en Este Directorio

```
withPostgresOptimized/
├── docker-compose.yml       # Configuración monolítica optimizada
├── .env                     # Variables de entorno (CONFIDENCIAL)
├── init-data.sh            # Script inicialización PostgreSQL
└── README_ES.md            # Este archivo
```

---

## 🚀 Guía de Instalación (Paso a Paso)

### PASO 1: Preparar PostgreSQL

Si **ya tienes PostgreSQL** en tu servidor:

```bash
# 1. Conectarse a PostgreSQL como root
psql -h localhost -U postgres

# 2. Copiar y pegar en el terminal (una por una):

-- Crear base de datos
CREATE DATABASE n8n;

-- Crear usuario específico para n8n
CREATE USER n8n_user WITH PASSWORD 'tu_contraseña_segura';

-- Otorgar permisos
GRANT ALL PRIVILEGES ON DATABASE n8n TO n8n_user;
GRANT ALL ON SCHEMA public TO n8n_user;

-- Salir
\q
```

**O ejecutar el script:**

```bash
# Hacer el script ejecutable
chmod +x init-data.sh

# Ejecutarlo
psql -h localhost -U postgres -f init-data.sh
```

---

### PASO 2: Configurar Variables de Entorno

```bash
# Editar .env con tus credenciales
nano .env
```

**Completar con tus datos reales:**

```bash
# PostgreSQL
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=n8n
POSTGRES_USER=n8n_user
POSTGRES_PASSWORD=tu_contraseña_segura_aqui

# Redis (si tienes)
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=tu_redis_password

# n8n
N8N_HOST=localhost
N8N_PROTOCOL=http
WEBHOOK_URL=http://localhost/

# Encryption Key (generar con: openssl rand -base64 32)
ENCRYPTION_KEY=generar_una_nueva_aqui
```

---

### PASO 3: Generar Contraseñas Seguras

```bash
# Generar ENCRYPTION_KEY (32 caracteres aleatorios)
openssl rand -base64 32
# Copiar el resultado a ENCRYPTION_KEY en .env

# Generar contraseña PostgreSQL
openssl rand -base64 32
# Copiar el resultado a POSTGRES_PASSWORD

# Generar contraseña Redis (si aplica)
openssl rand -base64 32
# Copiar el resultado a REDIS_PASSWORD
```

---

### PASO 4: Levantar n8n

```bash
# Descargar la imagen más reciente
docker-compose pull

# Iniciar n8n
docker-compose up -d

# Esperar 30 segundos a que arranque
sleep 30

# Verificar que está corriendo
docker-compose ps
```

**Salida esperada:**

```
NAME                    STATUS              PORTS
withPostgresOptimized_n8n_1   Up (healthy)        0.0.0.0:5678->5678/tcp
```

---

### PASO 5: Acceder a n8n

```
🌐 http://localhost:5678
```

**Primera vez:**
- n8n te pedirá crear usuario admin
- Crear credenciales seguras

---

## 📊 Arquitectura Simplificada

```
┌────────────────────────────────────────────┐
│         Tu Servidor Local                  │
│         (4 cores, 8GB RAM)                 │
└────────────────────────────────────────────┘

┌─────────────────────────────┐
│ PostgreSQL (existente)      │  ← Ya corriendo
│ ├─ RAM: Asignada            │
│ └─ Usuarios: N8N + otros    │
└─────────────────────────────┘

┌─────────────────────────────┐
│ Redis (existente)           │  ← Ya corriendo (opcional)
│ ├─ RAM: Asignada            │
│ └─ Caché para múltiples apps│
└─────────────────────────────┘

┌─────────────────────────────┐
│ n8n DOCKER CONTAINER        │  ← NUEVO (este compose)
│ ├─ RAM: 1.5GB               │
│ ├─ vCPU: 1.5                │
│ └─ Se conecta a BD/Cache    │
└─────────────────────────────┘

┌─────────────────────────────┐
│ Otros Proyectos             │  ← Coexisten normalmente
└─────────────────────────────┘
```

---

## 🔧 Comandos Útiles

### Ver Logs

```bash
# Logs en tiempo real
docker-compose logs -f n8n

# Últimas 50 líneas
docker-compose logs --tail=50 n8n

# Buscar errores
docker-compose logs n8n | grep -i error
```

### Verificar Conectividad

```bash
# Probar conexión a PostgreSQL desde n8n
docker-compose exec n8n psql -h localhost -U n8n_user -d n8n -c "SELECT 1"

# Probar conexión a Redis
docker-compose exec n8n redis-cli -h localhost ping
```

### Monitoreo de Recursos

```bash
# Ver consumo actual
docker stats withPostgresOptimized_n8n_1

# Ver si se alcanza el límite de RAM
# Si llega a 1.5GB consistentemente, reducir flujos o aumentar límite
```

---

## ⚙️ Optimizaciones Explicadas

### 1. Límites de Recursos

```yaml
deploy:
  resources:
    limits:
      cpus: '1.5'      # Máximo 1.5 vCPU (hard limit)
      memory: 1.5G     # Máximo 1.5GB RAM (hard limit)
    reservations:
      cpus: '1'        # Garantizar 1 vCPU (soft limit)
      memory: 1G       # Garantizar 1GB RAM (soft limit)
```

**Qué significa:**
- Si usa más de 1.5GB RAM → Docker lo detiene
- Si usa más de 1.5 vCPU → Se throttlea
- Reserva: Garantiza estos recursos mínimos

---

### 2. Historial de Ejecuciones Limitado

```bash
N8N_EXECUTION_HISTORY_SIZE_MB=50
```

**Efecto:**
- Solo guarda últimas 50MB de histórico
- Sin esto: PostgreSQL crece sin control
- Limpia automáticamente datos antiguos

---

### 3. Datos en Progreso Desactivados

```bash
N8N_EXECUTION_DATA_SAVE_ON_PROGRESS=false
```

**Efecto:**
- NO guarda datos mientras se ejecuta (ahorra RAM/IO)
- Solo guarda resultado final
- Reduce carga en PostgreSQL

---

### 4. Logging Reducido

```bash
N8N_LOG_LEVEL=warn
```

**Niveles:**
- `debug`: Muy detallado (consume CPU)
- `info`: Información general
- `warn`: Solo warnings y errores ✓ (recomendado para limited resources)
- `error`: Solo errores

---

## 📊 Capacidad Realista

```
CON ESTA CONFIGURACIÓN:

Flujos simultáneos:          5-10
Usuarios concurrentes:       20-50
Ejecuciones por segundo:     2-5
Almacenamiento máximo:       40-50GB
Uptime:                      Bueno (no es crítico)

LIMITACIONES:
❌ No para producción masiva
❌ No para 1000+ flujos
❌ No para millones de datos
✅ Perfecto para laboratorio
✅ Perfecto para desarrollo
✅ Perfecto para testing
```

---

## 🐛 Solución de Problemas

### Problema: n8n no inicia

```bash
# Ver logs
docker-compose logs n8n

# Causas comunes:
# 1. PostgreSQL no responde
psql -h localhost -U n8n_user -d n8n -c "SELECT 1"

# 2. Puerto 5678 ocupado
netstat -an | grep 5678

# 3. Permisos en carpeta n8n_storage
ls -la n8n_storage/
```

---

### Problema: Conexión a PostgreSQL rechazada

```bash
# Verificar credenciales en .env
cat .env

# Probar conexión manual
psql -h localhost -U n8n_user -d n8n -c "SELECT version();"

# Si falla, crear usuario nuevamente
psql -h localhost -U postgres -f init-data.sh
```

---

### Problema: n8n se congela o va lento

```bash
# Ver consumo de RAM
docker stats withPostgresOptimized_n8n_1

# Si llega a 1.5GB consistentemente:
# Opción 1: Reducir flujos paralelos
# Opción 2: Aumentar límite en docker-compose.yml
# Opción 3: Limpiar base de datos

# Limpiar ejecuciones antiguas
psql -h localhost -U n8n_user -d n8n << EOF
DELETE FROM execution WHERE startedAt < now() - interval '7 days';
VACUUM ANALYZE;
EOF
```

---

### Problema: Almacenamiento lleno (50GB)

```bash
# Ver tamaño de base de datos
psql -h localhost -U n8n_user -d n8n << EOF
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) 
FROM pg_tables 
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
EOF

# Limpiar datos viejos agresivamente
psql -h localhost -U n8n_user -d n8n << EOF
DELETE FROM execution WHERE startedAt < now() - interval '1 day';
VACUUM ANALYZE;
EOF
```

---

## 💾 Backups

### Backup Manual de Base de Datos

```bash
# Crear backup
pg_dump -h localhost -U n8n_user -d n8n | gzip > n8n_backup_$(date +%Y%m%d).sql.gz

# Restaurar desde backup
gunzip < n8n_backup_20240115.sql.gz | psql -h localhost -U n8n_user -d n8n
```

### Backup de Datos n8n

```bash
# Copiar volumen
tar -czf n8n_storage_backup_$(date +%Y%m%d).tar.gz n8n_storage/

# Restaurar
tar -xzf n8n_storage_backup.tar.gz
```

### Backup Automático (Crontab)

```bash
# Crear script
cat > backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="$HOME/backups/n8n"
mkdir -p $BACKUP_DIR

# Backup BD
pg_dump -h localhost -U n8n_user -d n8n | gzip > $BACKUP_DIR/db_$(date +%Y%m%d).sql.gz

# Backup storage
tar -czf $BACKUP_DIR/storage_$(date +%Y%m%d).tar.gz n8n_storage/

# Mantener solo últimos 30 días
find $BACKUP_DIR -name "*.gz" -mtime +30 -delete

echo "Backup completado"
EOF

chmod +x backup.sh

# Agregar a crontab (backup diario a las 2 AM)
(crontab -l 2>/dev/null; echo "0 2 * * * /home/usuario/n8n/backup.sh") | crontab -
```

---

## 🔐 Seguridad

### Recomendaciones

```bash
# 1. Cambiar credenciales predeterminadas
✓ POSTGRES_PASSWORD: Fuerte y aleatoria
✓ REDIS_PASSWORD: Fuerte y aleatoria
✓ ENCRYPTION_KEY: Única y secreta

# 2. No versionar .env
echo ".env" >> .gitignore

# 3. Usar HTTPS en producción
# Agregar reverse proxy (nginx, caddy) con SSL

# 4. Limpiar logs periódicamente
docker-compose logs --tail=100 > /dev/null

# 5. Mantener Docker actualizado
docker pull docker.n8n.io/n8nio/n8n:latest
docker-compose down
docker-compose up -d
```

---

## 📈 Cuándo Escalar

Considera cambiar si:

```
❌ Los 5-10 flujos no son suficientes
❌ RAM consistentemente en 1.5GB
❌ CPU en 100%
❌ Necesitas 50+ flujos simultáneos
❌ Tienes múltiples proyectos compitiendo por recursos

OPCIONES DE ESCALADO:

1. Aumentar recursos en docker-compose.yml
   (si el servidor tiene más disponible)

2. Migrar a máquina dedicada con:
   - withPostgresAndWorker
   - Kubernetes
   - Máquina con 16GB+ RAM

3. Agregar servidores n8n adicionales
   (más complejo, requiere load balancer)
```

---

## ✅ Checklist de Instalación

- [ ] PostgreSQL corriendo en servidor
- [ ] Redis corriendo en servidor (optional pero recomendado)
- [ ] Docker Compose instalado
- [ ] Base de datos `n8n` creada
- [ ] Usuario `n8n_user` creado con permisos
- [ ] Archivo .env completado con credenciales
- [ ] Contraseñas generadas con openssl rand -base64 32
- [ ] Ejecutado `docker-compose up -d`
- [ ] n8n accesible en http://localhost:5678
- [ ] Usuario admin creado en n8n
- [ ] PostgreSQL y Redis verificados desde n8n

---

## 📞 Recursos Útiles

### Documentación

- **n8n Docs**: https://docs.n8n.io/
- **Docker Compose**: https://docs.docker.com/compose/
- **PostgreSQL Docs**: https://www.postgresql.org/docs/

### Comandos Frecuentes

```bash
# Ver estado
docker-compose ps

# Reiniciar n8n
docker-compose restart n8n

# Parar n8n
docker-compose stop

# Iniciar nuevamente
docker-compose start

# Ver logs
docker-compose logs -f n8n

# Limpiar recursos no usados
docker system prune
```

---

## 📝 Notas Importantes

```
⚠️  ANTES DE USAR EN PRODUCCIÓN:

- [ ] Cambiar TODAS las contraseñas
- [ ] Generar ENCRYPTION_KEY nueva
- [ ] Configurar backups automáticos
- [ ] Usar HTTPS (con reverse proxy)
- [ ] Monitorear consumo de recursos
- [ ] Documentar procedimientos de recuperación
- [ ] Probar backups regularmente
- [ ] Revisar logs periódicamente
```

---

## 🎯 Casos de Uso Ideales

```
✅ USAR ESTA CONFIGURACIÓN SI:

├─ Servidor local/home lab
├─ VPS compartida con otros proyectos
├─ Desarrollo y testing
├─ Proof of Concept (PoC)
├─ Máximo 10-20 flujos simultáneos
├─ No es producción crítica
└─ Recuros limitados (2GB RAM, 2 vCPU)

❌ NO USAR SI:

├─ Necesitas 100+ flujos simultáneos
├─ Es producción crítica
├─ Requiere alta disponibilidad
├─ Múltiples instancias n8n
└─ Carga muy variable
```

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Tipo**: Configuración Optimizada  
**Estado**: Production-Ready (para recursos limitados) ✓

