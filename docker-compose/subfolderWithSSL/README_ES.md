# n8n en Subcarpeta con SSL - Guía Profesional

## 📋 Descripción General

Este directorio contiene una configuración Docker Compose **avanzada y segura** para desplegar **n8n en una subcarpeta con SSL/TLS**, utilizando:

- **Traefik**: Reverse proxy y gestor de certificados SSL
- **Let's Encrypt**: Certificados SSL automáticos y gratuitos
- **n8n**: En modo producción con HTTPS habilitado
- **Subfolder**: n8n accesible en `https://tu-dominio.com/subfolder`

**Características principales:**
- ✅ SSL/TLS automático con Let's Encrypt
- ✅ Renovación automática de certificados
- ✅ n8n en subcarpeta (no en dominio raíz)
- ✅ Protecciones de seguridad (HSTS, XSS, etc.)
- ✅ Acceso seguro desde internet
- ✅ Sin base de datos externa (uso de SQLite integrado)

---

## 📂 Archivos en este Directorio

### 1. **docker-compose.yml**
Orquesta tres servicios principales:

```yaml
- traefik       → Reverse proxy con SSL/TLS
- initContainer → Contenedor de inicialización (permisos)
- n8n           → Servidor n8n (no expuesto directamente)
```

**Características especiales:**
- Traefik maneja todos los certificados SSL
- n8n solo expuesto en localhost:5678 (Traefik proxy)
- Configuración de seguridad HTTP avanzada

### 2. **.env**
Variables de entorno (CONFIDENCIAL - NO versionar):

```
SSL_EMAIL=admin@tudominio.com              # Email para Let's Encrypt
DOMAIN_NAME=tudominio.com                  # Dominio principal
DATA_FOLDER=/home/tu-usuario/n8n-data      # Carpeta persistente
SUBFOLDER=n8n                              # Subcarpeta de acceso
N8N_PATH=/n8n                              # Ruta en n8n
```

### 3. **README.md**
Documentación original en inglés.

---

## 🚀 Guía de Instalación Detallada

### Paso 1: Configuración de Dominio

**Requisitos previos:**
- Dominio propio (ej: `tudominio.com`)
- Acceso a DNS del dominio
- Servidor con IP pública
- Puerto 443 (HTTPS) accesible desde internet

**Configurar DNS:**
```bash
# En tu proveedor de DNS, crear registro A:
tudominio.com  →  TU_IP_PUBLICA

# Verificar propagación DNS (puede tardar 24h)
nslookup tudominio.com
```

### Paso 2: Preparar Estructura de Carpetas

```bash
# Crear estructura de directorios
mkdir -p ~/n8n-data/.n8n
mkdir -p ~/n8n-data/letsencrypt

# Dar permisos correctos
chmod 755 ~/n8n-data
chmod 700 ~/n8n-data/letsencrypt

# Clonar el repositorio
git clone https://github.com/n8n-io/n8n-hosting.git
cd n8n-hosting/docker-compose/subfolderWithSSL
```

### Paso 3: Configurar Variables de Entorno

```bash
# Editar archivo .env
nano .env
```

**Configuración completa de .env:**
```
# Email para certificados Let's Encrypt
# Use un email real (Le enviará notificaciones de renovación)
SSL_EMAIL=tu-email@gmail.com

# Tu dominio principal
DOMAIN_NAME=tudominio.com

# Ruta absoluta a carpeta de datos (crear si no existe)
# Ejemplo Linux: /home/usuario/n8n-data
# Ejemplo macOS: /Users/usuario/n8n-data
# Ejemplo Windows: C:\n8n-data (convertir a /c/n8n-data en WSL)
DATA_FOLDER=/home/tu-usuario/n8n-data

# Subcarpeta donde estará n8n
SUBFOLDER=n8n

# Ruta en n8n (normalmente igual a SUBFOLDER con /)
N8N_PATH=/n8n
```

**Ejemplos según sistema operativo:**

**Linux/Mac:**
```
SSL_EMAIL=admin@tudominio.com
DOMAIN_NAME=tudominio.com
DATA_FOLDER=/home/usuario/n8n-datos
SUBFOLDER=n8n
N8N_PATH=/n8n
```

**Windows (WSL):**
```
SSL_EMAIL=admin@tudominio.com
DOMAIN_NAME=tudominio.com
DATA_FOLDER=/mnt/c/Users/usuario/n8n-datos
SUBFOLDER=n8n
N8N_PATH=/n8n
```

### Paso 4: Crear Archivo acme.json (Certificados)

```bash
# Crear archivo de almacenamiento de certificados
touch ~/n8n-data/letsencrypt/acme.json

# Dar permisos restrictivos (Traefik requiere 600)
chmod 600 ~/n8n-data/letsencrypt/acme.json
```

### Paso 5: Iniciar los Servicios

```bash
# Verificar que estás en la carpeta correcta
pwd  # Debe mostrar: .../subfolderWithSSL

# Levantar contenedores
docker-compose up -d

# Esperar ~30 segundos (Traefik obtiene certificado SSL)
sleep 30

# Verificar estado
docker-compose ps
```

**Salida esperada:**
```
NAME                    STATUS              PORTS
subfolderWithSSL_traefik_1      Up              0.0.0.0:80->80/tcp, 0.0.0.0:443->443/tcp
subfolderWithSSL_initContainer_1 Exited (0)     (completó su tarea)
subfolderWithSSL_n8n_1          Up              127.0.0.1:5678->5678/tcp
```

### Paso 6: Verificar Certificado SSL

```bash
# Ver certificados obtenidos por Traefik
docker-compose exec traefik cat /letsencrypt/acme.json | jq '.acme[0].certificates'

# Verificar que n8n está disponible
curl -I https://tudominio.com/n8n  # Debe retornar 200 OK
```

### Paso 7: Acceder a n8n

```
🌐 https://tudominio.com/n8n
🔒 Certificado SSL válido (sin advertencias)
```

---

## 🏗️ Arquitectura del Sistema

```
                    ┌─────────────────────────────────┐
                    │   INTERNET (Internet Público)   │
                    │   tudominio.com:443 (HTTPS)     │
                    └────────────────┬────────────────┘
                                     │
                    ┌────────────────▼────────────────┐
                    │   TRAEFIK (Reverse Proxy)       │
                    │   Puerto 443 (entrada SSL)      │
                    │   Puerto 80 (redirect HTTP)     │
                    │                                 │
                    │ ✓ Obtiene certificado SSL       │
                    │ ✓ Maneja HTTPS                  │
                    │ ✓ Redirige de /subfolder       │
                    │ ✓ Aplica headers de seguridad   │
                    └────────────────┬────────────────┘
                                     │
                    ┌────────────────▼────────────────┐
                    │   n8n (Localhost:5678)          │
                    │   NO accesible directamente     │
                    │                                 │
                    │ ✓ Web UI                        │
                    │ ✓ API                           │
                    │ ✓ SQLite integrado              │
                    │ ✓ Datos persistentes            │
                    └─────────────────────────────────┘
```

---

## 📊 Flujo de Conexión

```
1. Usuario ingresa https://tudominio.com/n8n
         ↓
2. DNS resuelve a IP_PUBLICA del servidor
         ↓
3. Traefik recibe conexión HTTPS (puerto 443)
         ↓
4. Traefik valida certificado SSL válido
         ↓
5. Traefik elimina /n8n del path (stripprefix)
         ↓
6. Traefik proxea a n8n (localhost:5678)
         ↓
7. n8n procesa la solicitud
         ↓
8. Respuesta viaja de vuelta a través de Traefik
         ↓
9. Usuario recibe respuesta HTTPS segura
```

---

## 🔐 Componentes de Seguridad

### Traefik
```yaml
Características:
✓ Obtiene certificados Let's Encrypt automáticamente
✓ Renovación automática 30 días antes del vencimiento
✓ HTTPS obligatorio (redirige HTTP)
✓ TLS 1.2+
```

### Headers de Seguridad HTTP
```
SSLRedirect: true                    # Redirige HTTP a HTTPS
STSSeconds: 315360000               # 10 años HSTS
browserXSSFilter: true              # Protección XSS
contentTypeNosniff: true            # Previene MIME sniffing
forceSTSHeader: true                # Fuerza header HSTS
STSIncludeSubdomains: true          # HSTS incluye subdominios
STSPreload: true                    # Permitir preload HSTS
```

### Subcarpeta vs Dominio
```yaml
Configurado en:
- SUBFOLDER=/n8n              # URL: https://tudominio.com/n8n
- PathPrefix: /n8n            # Solo path /n8n y subrutas
- stripprefix: /n8n           # Elimina /n8n al pasar a n8n
```

---

## 🔧 Comandos Comunes

### Gestión de Servicios

```bash
# Ver estado de servicios
docker-compose ps

# Ver logs en tiempo real (Traefik)
docker-compose logs -f traefik

# Ver logs de n8n
docker-compose logs -f n8n

# Reiniciar todos los servicios
docker-compose restart

# Detener servicios (mantiene datos)
docker-compose stop

# Iniciar nuevamente
docker-compose start

# Detener y eliminar contenedores
docker-compose down

# ⚠️ CUIDADO: Eliminar TODO incluyendo certificados
docker-compose down -v
```

### Certificados SSL

```bash
# Ver información del certificado
docker-compose exec traefik cat /letsencrypt/acme.json | jq

# Ver certificado en formato legible
docker-compose exec traefik cat /letsencrypt/acme.json | \
  jq '.acme[0].certificates[0]'

# Verificar fecha de vencimiento (desde afuera)
openssl s_client -connect tudominio.com:443 -servername tudominio.com | \
  grep -A 4 "Validity"

# Ver dashboard de Traefik
# http://localhost:8080
```

### Dashboard de Traefik

Acceder a: `http://localhost:8080`

**Nota:** Solo accesible localmente (no desde internet por seguridad)

```bash
# Ver rutas configuradas
# Ver health de servicios
# Ver certificados SSL
# Monitorear tráfico
```

### Administración de Datos

```bash
# Ver estructura de datos persistentes
du -sh ~/n8n-data/
ls -la ~/n8n-data/

# Ver permisos de archivos
ls -l ~/n8n-data/letsencrypt/acme.json

# Hacer backup de todos los datos
tar -czf n8n_backup_$(date +%Y%m%d).tar.gz ~/n8n-data/

# Restaurar desde backup
tar -xzf n8n_backup_20240115.tar.gz -C ~/
```

---

## 🔒 Variables de Entorno Explicadas

| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| `SSL_EMAIL` | Email para notificaciones Let's Encrypt | `admin@tudominio.com` |
| `DOMAIN_NAME` | Dominio donde estará n8n | `tudominio.com` |
| `DATA_FOLDER` | Ruta local persistencia de datos | `/home/usuario/n8n-datos` |
| `SUBFOLDER` | Subcarpeta de acceso (sin /) | `n8n` |
| `N8N_PATH` | Ruta en n8n (con /) | `/n8n` |

**🔐 Consideraciones importantes:**
- `SSL_EMAIL`: Usar email REAL (Let's Encrypt enviará notificaciones)
- `DOMAIN_NAME`: Debe tener DNS configurado y ser accesible desde internet
- `DATA_FOLDER`: Ruta ABSOLUTA (no relativa), debe existir
- `SUBFOLDER`: Solo letras/números/guiones (sin caracteres especiales)
- Cambiar estos valores requiere reiniciar contenedores

---

## 📂 Estructura de Servicios

### Traefik
- **Función**: Reverse proxy y gestor de certificados SSL
- **Puerto 80**: Redirección HTTP → HTTPS
- **Puerto 443**: HTTPS (entrada principal)
- **Dashboard**: http://localhost:8080 (solo localhost)
- **Volúmenes**: 
  - `/letsencrypt/acme.json` (certificados)
  - `/var/run/docker.sock` (conecta con Docker)

**Comandos de Traefik:**
```yaml
--api=true                          # Habilitar API
--api.insecure=true                 # Dashboard sin contraseña
--providers.docker=true             # Usar etiquetas Docker
--entrypoints.websecure.address=:443  # Puerto HTTPS
--certificatesresolvers.mytlschallenge.acme.tlschallenge=true
--certificatesresolvers.mytlschallenge.acme.storage=/letsencrypt/acme.json
```

### initContainer (Busybox)
- **Función**: Inicializar permisos de carpetas
- **Comando**: `chown -R 1000:1000 /home/node/.n8n`
- **UID 1000**: Usuario dentro del contenedor n8n
- **Ejecuta una sola vez** al iniciar

### n8n
- **Función**: Servidor web y procesamiento de flujos
- **Modo**: Monolítico (no usa Redis/Worker)
- **Puerto**: 127.0.0.1:5678 (solo localhost, acceso a través de Traefik)
- **Protocolo**: HTTPS (configurado por Traefik)
- **Base de datos**: SQLite integrada
- **Almacenamiento**: `/home/node/.n8n`

**Labels de Traefik:**
```yaml
traefik.enable=true                 # Activar enrutamiento Traefik
traefik.http.routers.n8n.rule       # Host(tudominio.com)
traefik.http.routers.n8n.tls=true   # HTTPS
traefik.http.routers.n8n.tls.certresolver=mytlschallenge  # Certificado
traefik.http.middlewares.n8n-stripprefix  # Eliminar /n8n del path
traefik.http.middlewares.n8n.headers      # Headers de seguridad
```

---

## 💾 Estrategia de Backups

### Backup Manual Completo
```bash
# Backup de todos los datos (incluye certificados)
docker-compose exec -T n8n tar -czf /home/node/.n8n/backup_$(date +%Y%m%d).tar.gz \
  -C /home/node/.n8n --exclude=backup_*.tar.gz .

# Copiar backup a host local
docker cp subfolderWithSSL_n8n_1:/home/node/.n8n/backup_*.tar.gz ~/

# O directamente desde DATA_FOLDER
tar -czf n8n_completo_$(date +%Y%m%d).tar.gz ~/n8n-data/
```

### Backup de Solo Certificados
```bash
# Certificados Let's Encrypt son críticos
cp ~/n8n-data/letsencrypt/acme.json ~/backups/acme_$(date +%Y%m%d).json

# Mantener múltiples copias
cp ~/backups/acme_$(date +%Y%m%d).json ~/backups/acme_$(date +%Y%m%d)_copy.json
```

### Automatizar Backups (Linux/Mac)
Crear archivo `backup.sh`:
```bash
#!/bin/bash
BACKUP_DIR=~/backups/n8n
mkdir -p $BACKUP_DIR

# Backup completo
tar -czf $BACKUP_DIR/n8n_$(date +%Y%m%d_%H%M%S).tar.gz ~/n8n-data/

# Mantener últimos 30 días
find $BACKUP_DIR -name "n8n_*.tar.gz" -mtime +30 -delete

echo "Backup completado: $(ls -lh $BACKUP_DIR | tail -1)"
```

Agregar a crontab:
```bash
crontab -e
# Backup diario a las 3 AM
0 3 * * * ~/backups/backup.sh
```

### Restaurar desde Backup
```bash
# Detener servicios
docker-compose stop

# Restaurar datos
tar -xzf n8n_backup_20240115_120000.tar.gz -C ~/

# Reiniciar
docker-compose up -d
```

---

## 🐛 Solución de Problemas

### Problema: "Certificate error" o "Not secure"
```bash
# Causa 1: Certificado aún no obtenido (tarda ~30 segundos)
# Solución: Esperar más tiempo
sleep 60
docker-compose logs traefik | grep -i certificate

# Causa 2: DNS no propagado
# Verificar:
nslookup tudominio.com
dig tudominio.com

# Causa 3: Puerto 443 bloqueado por firewall
# Verificar:
sudo iptables -L -n | grep 443
# O desde afuera: nc -zv tudominio.com 443
```

### Problema: "Connection refused" en https://tudominio.com/n8n
```bash
# Ver logs de Traefik
docker-compose logs traefik

# Ver logs de n8n
docker-compose logs n8n

# Verificar que n8n está corriendo en localhost:5678
curl -I http://localhost:5678

# Reiniciar Traefik
docker-compose restart traefik
```

### Problema: "Path not found" o ruta incorrecta
```bash
# Verificar configuración de SUBFOLDER
cat .env | grep SUBFOLDER

# Traefik debe mostrar ruta configurada
docker-compose logs traefik | grep "Host"

# Intentar acceder sin subfolder
# ❌ https://tudominio.com/
# ✓ https://tudominio.com/n8n
```

### Problema: Certificado no se renueva
```bash
# Ver logs de Traefik y renovación
docker-compose logs traefik | grep -i renew

# Verificar archivo acme.json
ls -la ~/n8n-data/letsencrypt/acme.json

# Permisos correctos (600)
chmod 600 ~/n8n-data/letsencrypt/acme.json

# Forzar renovación (hacer backup primero)
cp ~/n8n-data/letsencrypt/acme.json ~/n8n-data/letsencrypt/acme.json.bak
rm ~/n8n-data/letsencrypt/acme.json
docker-compose restart traefik
```

### Problema: "Too many requests" de Let's Encrypt
```bash
# Let's Encrypt tiene límites de rate
# Solución 1: Esperar (límite se reinicia en 1 hora)
# Solución 2: Usar staging de Let's Encrypt para pruebas

# Editar docker-compose.yml para usar staging:
# '--certificatesresolvers.mytlschallenge.acme.ca=https://acme-staging-v02.api.letsencrypt.org/directory'

# Después de pruebas, cambiar a producción y reiniciar
docker-compose down
docker-compose up -d
```

### Problema: Dashboard de Traefik no accesible
```bash
# Dashboard solo en localhost:8080
curl http://localhost:8080

# Si no funciona, ver logs
docker-compose logs traefik | grep dashboard

# Reiniciar Traefik
docker-compose restart traefik
```

### Problema: n8n lento o no responde
```bash
# Ver recursos consumidos
docker stats

# Ver logs de n8n
docker-compose logs -f n8n

# Reiniciar n8n
docker-compose restart n8n

# Limpiar caché (regenera):
docker-compose down
docker volume prune  # Cuidado: elimina volúmenes no usados
docker-compose up -d
```

---

## 📋 Checklist Pre-Producción

- [ ] Dominio propio configurado
- [ ] DNS apuntando a IP pública correctamente
- [ ] Puertos 80 y 443 abiertos en firewall
- [ ] DATA_FOLDER existe y tiene permisos correctos
- [ ] SSL_EMAIL es válido y accesible
- [ ] Certificado SSL obtenido correctamente
- [ ] HTTPS funciona sin advertencias
- [ ] Dashboard Traefik accesible (solo localhost)
- [ ] n8n accesible en https://tudominio.com/subfolder
- [ ] Backups automáticos configurados
- [ ] Monitoreo de logs habilitado
- [ ] Plan de recuperación ante desastres documentado
- [ ] Renovación automática de certificados verificada
- [ ] Protecciones de seguridad HTTP activas

---

## 🔄 Variables de Entorno Avanzadas (Opcionales)

Agregar directamente en `docker-compose.yml` en sección `n8n.environment` para casos especiales:

```yaml
environment:
  # Existentes (NO quitar):
  - N8N_HOST=${DOMAIN_NAME}
  - N8N_PORT=5678
  - N8N_PROTOCOL=https
  - NODE_ENV=production
  - N8N_PATH
  - WEBHOOK_URL=https://${DOMAIN_NAME}${N8N_PATH}
  
  # Opcionales:
  - N8N_LOG_LEVEL=info              # debug|info|warn|error
  - N8N_SECURE_COOKIE=true
  - N8N_ENCRYPTION_KEY=<generada-automáticamente>
```

---

## 📈 Cambiar Ubicación de Subcarpeta

Si deseas cambiar de `/n8n` a otra subcarpeta (ej: `/automatizacion`):

```bash
# 1. Actualizar .env
sed -i 's/SUBFOLDER=n8n/SUBFOLDER=automatizacion/g' .env
sed -i 's/N8N_PATH=\/n8n/N8N_PATH=\/automatizacion/g' .env

# 2. Reiniciar servicios
docker-compose restart traefik n8n

# 3. Verificar acceso
# Nueva URL: https://tudominio.com/automatizacion
```

---

## 🔗 Diagrama de Dependencias

```
docker-compose up -d
        │
        ├─→ initContainer (busybox)
        │   └─→ Ejecuta: chown -R 1000:1000 /home/node/.n8n
        │       └─→ Completa exitosamente
        │
        ├─→ traefik (reverse proxy)
        │   ├─→ Carga configuración
        │   ├─→ Intenta obtener certificado SSL
        │   │   └─→ Contacta Let's Encrypt
        │   │       └─→ Valida dominio DNS
        │   │           └─→ Guarda en acme.json
        │   ├─→ Puertos 80 y 443 listos
        │   └─→ Dashboard en http://localhost:8080
        │
        └─→ n8n
            ├─→ Se conecta a localhost:5678
            ├─→ Traefik proxea https://tudominio.com/n8n
            ├─→ Carga BD SQLite
            ├─→ Interfaz web lista
            └─→ Webhooks en https://tudominio.com/n8n
```

---

## 📞 Recursos Adicionales

- **Documentación oficial n8n**: https://docs.n8n.io/
- **Traefik Docs**: https://doc.traefik.io/
- **Let's Encrypt**: https://letsencrypt.org/
- **Docker Compose**: https://docs.docker.com/compose/
- **GitHub n8n**: https://github.com/n8n-io/n8n

---

## 📝 Notas Importantes

⚠️ **ANTES DE USAR EN PRODUCCIÓN:**

1. **Dominio y DNS**: 
   - Verificar que DNS está configurado correctamente
   - Esperar propagación completa (hasta 24h)
   - Usar `nslookup` o `dig` para verificar

2. **Firewall y Puertos**: 
   - Puertos 80 y 443 DEBEN estar abiertos
   - No bloquear Let's Encrypt (IP variable)
   - Considerar IP whitelist para SSH

3. **Certificados**: 
   - Guardar backup de `acme.json`
   - No modificar archivo acme.json manualmente
   - Renovación automática cada 30 días

4. **Backups**: 
   - Automatizar backups diarios
   - Guardar backups en ubicación remota
   - Probar restauración regularmente

5. **Monitoreo**: 
   - Configurar alertas para vencimiento de certificado
   - Monitorear uptime de servicios
   - Revisar logs de Traefik periódicamente

6. **Seguridad**: 
   - Dashboard Traefik protegido (solo localhost)
   - No exponer puertos innecesarios
   - Mantener imágenes Docker actualizadas
   - Considerar WAF (Web Application Firewall)

7. **Mantenimiento**: 
   - Actualizar imágenes: `docker-compose pull`
   - Reiniciar servicios regularmente
   - Documentar cambios realizados

---

## 🎯 Comparativa con Otras Configuraciones

| Aspecto | withPostgres | withPostgresAndWorker | subfolderWithSSL |
|--------|--------------|----------------------|------------------|
| BD Externa | SQLite | PostgreSQL | SQLite |
| SSL/TLS | ❌ | ❌ | ✅ Automático |
| Reverse Proxy | ❌ | ❌ | ✅ Traefik |
| Acceso Internet | ⚠️ No recomendado | ⚠️ Requiere proxy | ✅ Seguro |
| Escalabilidad | Baja | Alta | Media |
| Complejidad | Baja | Alta | Media-Alta |
| Uso ideal | Desarrollo | Producción crítica | Producción estándar |

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Responsable**: Equipo de Infraestructura  
**Tipo de Ambiente**: Producción  
**Certificados**: Let's Encrypt Automático  
**Estado**: Production-Ready ✓

