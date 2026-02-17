# Carpeta caddy_config - Guía Profesional

## 📋 Descripción General

La carpeta `caddy_config` contiene la configuración del **servidor web Caddy**, que actúa como **reverse proxy y gestor automático de certificados SSL/TLS** para n8n.

**Contenidos:**
- **Caddyfile**: Archivo de configuración principal de Caddy
- **.gitkeep**: Archivo para mantener la carpeta en control de versiones

---

## 📂 Estructura de la Carpeta

```
caddy_config/
├── Caddyfile          # Configuración del reverse proxy Caddy
├── .gitkeep           # Marcador para Git (carpeta no vacía)
└── (Caddy genera aquí certificados SSL al ejecutarse)
```

---

## 📄 Archivo: Caddyfile

### Descripción

El `Caddyfile` es el archivo de configuración de Caddy que define cómo rutear el tráfico HTTPS hacia n8n.

### Contenido Actual

```caddy
n8n.<domain>.<suffix> {
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

### Explicación Línea por Línea

| Línea | Descripción |
|-------|-------------|
| `n8n.<domain>.<suffix>` | **Bloque de configuración** para este dominio |
| `reverse_proxy n8n:5678` | Proxea todas las solicitudes a `n8n` en puerto `5678` |
| `flush_interval -1` | Envía datos inmediatamente sin buffer (ideal para streaming) |

### Variables Dinámicas

El `Caddyfile` usa placeholders que se reemplazan en tiempo de ejecución:

| Variable | Descripción | Reemplazo | Ejemplo Final |
|----------|-------------|-----------|---------------|
| `<domain>` | Nombre del dominio | Valor .env | `n8n.tudominio.com` |
| `<suffix>` | Extensión del dominio | Valor .env | `n8n.tudominio.com` |

**Nota:** Las variables se definen en el archivo `.env` del nivel superior

### Funcionamiento Paso a Paso

```
1. Usuario ingresa: https://n8n.tudominio.com
         ↓
2. Caddy recibe conexión HTTPS
         ↓
3. Caddy verifica/obtiene certificado SSL automáticamente
         ↓
4. Caddy valida la solicitud
         ↓
5. Caddy proxea a n8n:5678 (localhost:5678)
         ↓
6. n8n procesa la solicitud
         ↓
7. Caddy devuelve respuesta HTTPS
         ↓
8. Usuario recibe respuesta
```

---

## 🔒 Características de Seguridad

### Caddy Automáticamente:

✅ **Obtiene certificados SSL/TLS** de Let's Encrypt (gratuito)  
✅ **Renueva automáticamente** antes de vencer  
✅ **HTTPS obligatorio** (redirige HTTP automáticamente)  
✅ **TLS 1.2 y 1.3** habilitados  
✅ **Headers de seguridad** agregados automáticamente  
✅ **Compresión** de respuestas (gzip, brotli)  

### Reverse Proxy (reverse_proxy n8n:5678):

- **Oculta la IP y puerto interno** de n8n
- **Traduce URLs** de `https://n8n.tudominio.com/` a `http://n8n:5678/`
- **Mantiene headers HTTP** necesarios (Host, X-Forwarded-For, etc.)
- **flush_interval -1**: Sin buffer, streaming en tiempo real

---

## 🔧 Modificar la Configuración

### Caso 1: Cambiar Dominio

**Ubicación de la variable:** Archivo `.env` (nivel superior)

```bash
# Archivo: .env
SUBDOMAIN=n8n
DOMAIN_NAME=tudominio
DOMAIN_SUFFIX=com
```

El `Caddyfile` se actualiza automáticamente al reiniciar Caddy:

```bash
docker-compose restart caddy
```

### Caso 2: Agregar Múltiples Dominios

Editar `Caddyfile` para agregar más bloques:

```caddy
# Dominio principal
n8n.tudominio.com {
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}

# Dominio alternativo (alias)
n8n-backup.tudominio.com {
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}

# Otro servicio en el mismo servidor
otro-app.tudominio.com {
    reverse_proxy otro-servicio:3000 {
      flush_interval -1
    }
}
```

Luego reiniciar:
```bash
docker-compose restart caddy
```

### Caso 3: Agregar Autenticación

```caddy
n8n.tudominio.com {
    # Requerir autenticación básica HTTP
    basicauth {
        usuario contraseña_hasheada
    }
    
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

**Generar contraseña hasheada:**
```bash
# Usar herramienta online o:
echo -n "contraseña" | sha256sum
```

### Caso 4: Redireccionamientos

```caddy
# Redirigir www a sin www
www.tudominio.com {
    redir https://tudominio.com{uri}
}

# Redirigir una subcarpeta
tudominio.com/viejo {
    redir https://tudominio.com/nuevo
}
```

### Caso 5: Headers Personalizados

```caddy
n8n.tudominio.com {
    # Agregar header personalizado
    header {
        X-Custom-Header "valor"
        X-Frame-Options "SAMEORIGIN"
    }
    
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

---

## 📊 Parámetros de Reverse Proxy Avanzados

### flush_interval -1

```caddy
reverse_proxy n8n:5678 {
    flush_interval -1    # Sin buffer (tiempo real)
}
```

**Valores posibles:**
- `-1`: Sin buffer (streaming en tiempo real) ← **Recomendado para n8n**
- `0`: Buffer basado en tamaño de respuesta
- `1s`, `100ms`, etc: Buffer con timeout

**Por qué `-1` para n8n:**
- Las ejecuciones de flujos generan eventos en tiempo real
- WebSockets funcionan mejor sin buffer
- Los webhooks requieren respuestas inmediatas

### Otras Opciones (Avanzado)

```caddy
reverse_proxy n8n:5678 {
    # Política de equilibrio de carga (si hay múltiples n8n)
    lb_policy random_choose
    
    # Timeout de conexión
    transport http {
        dial_timeout 30s
        response_header_timeout 30s
    }
    
    # Reemplazar headers
    header_up Host {http.reverse_proxy.upstream.hostport}
    header_down -Server
}
```

---

## 🔐 Certificados SSL/TLS

### Ubicación de Certificados

```
caddy_data/
└── certificates/
    └── acme/
        └── acme-v02.api.letsencrypt.org/
            └── <hash_dominio>/
                ├── certificate.crt    # Certificado público
                ├── key.pem            # Clave privada
                └── metadata.json      # Información
```

### Acceder a Certificados

```bash
# Ver lista de certificados almacenados
docker-compose exec caddy caddy list-certs

# Información detallada de un certificado
docker-compose exec caddy caddy inspect-cert --cert=/data/caddy/certificates/acme/...
```

### Renovación Automática

```bash
# Caddy verifica renovación automáticamente
# Comienza 30 días antes del vencimiento

# Ver logs de renovación
docker-compose logs -f caddy | grep -i renew
```

### Usar Certificado Personalizado

Si tienes certificado propio (no Let's Encrypt):

```caddy
n8n.tudominio.com {
    tls /etc/caddy/certs/certificate.crt /etc/caddy/certs/key.pem
    
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

Agregar en `docker-compose.yml`:
```yaml
volumes:
  - /ruta/a/certs:/etc/caddy/certs
```

---

## 🔍 Validación de Configuración

### Verificar Sintaxis del Caddyfile

```bash
# Dentro del contenedor Caddy
docker-compose exec caddy caddy validate

# Salida esperada:
# Configuration is valid
```

### Verificar Certificado SSL

```bash
# Ver certificado público
openssl s_client -connect n8n.tudominio.com:443 \
  -servername n8n.tudominio.com

# Ver fechas de validez
openssl s_client -connect n8n.tudominio.com:443 -servername n8n.tudominio.com \
  | grep -A2 Validity
```

### Verificar Configuración Activa

```bash
# Ver configuración que Caddy está usando
docker-compose exec caddy caddy config show

# Ver configuración en formato JSON
docker-compose exec caddy caddy config show --json
```

---

## 📝 Estructura Completa de Caddyfile

### Caddyfile Estándar (Producción)

```caddy
# Comentario: bloque de configuración para n8n
n8n.tudominio.com {
    # Configuración de ACME (Let's Encrypt)
    # Automático - no requiere configuración manual
    
    # Headers de seguridad automáticos
    # Incluye HSTS, X-Frame-Options, X-Content-Type-Options, etc.
    
    # Logging automático
    # Logs disponibles en docker-compose logs caddy
    
    # Reverse proxy a n8n
    reverse_proxy n8n:5678 {
        flush_interval -1          # Streaming en tiempo real
        transport http {
            dial_timeout 30s       # Timeout de conexión
            response_header_timeout 30s
        }
    }
}
```

### Caddyfile Avanzado (Multi-dominio)

```caddy
# Configuración global
{
    acme_ca https://acme-v02.api.letsencrypt.org/directory
    admin localhost:2019    # Admin API en localhost
    log {
        output stdout       # Logs a consola (Docker)
    }
}

# Dominio 1: n8n
n8n.tudominio.com {
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}

# Dominio 2: Documentación
docs.tudominio.com {
    reverse_proxy documentacion:8000 {
      flush_interval -1
    }
}

# Dominio 3: Blog estático
blog.tudominio.com {
    root /srv/blog
    file_server {
        index index.html
    }
}

# Redireccionamiento
www.tudominio.com {
    redir https://tudominio.com{uri}
}
```

---

## 🐛 Solución de Problemas

### Problema: "Certificate error" o "NET::ERR_CERT_AUTHORITY_INVALID"

```bash
# Causa: Certificado aún no obtenido
# Solución 1: Esperar ~60 segundos

# Solución 2: Ver logs
docker-compose logs -f caddy | grep -i certificate

# Solución 3: Verificar DNS
nslookup n8n.tudominio.com

# Solución 4: Reiniciar Caddy
docker-compose restart caddy
```

### Problema: "Connection refused" o "502 Bad Gateway"

```bash
# Causa: n8n no está respondiendo

# Verificar que n8n está corriendo
docker-compose ps n8n

# Ver logs de n8n
docker-compose logs -f n8n

# Verificar conexión desde Caddy
docker-compose exec caddy curl -I http://n8n:5678

# Reiniciar n8n
docker-compose restart n8n
```

### Problema: Caddy no reinicia después de cambiar Caddyfile

```bash
# Solución 1: Reiniciar Caddy
docker-compose restart caddy

# Solución 2: Verificar sintaxis
docker-compose exec caddy caddy validate

# Solución 3: Ver logs
docker-compose logs caddy

# Solución 4: Recargar configuración sin reiniciar
docker-compose exec caddy caddy reload
```

### Problema: "Too many requests" de Let's Encrypt

```bash
# Let's Encrypt tiene límites de rate
# ~50 certificados por dominio por semana

# Usar staging para pruebas (no límite):
# Editar Caddyfile:
# {
#     acme_ca https://acme-staging-v02.api.letsencrypt.org/directory
# }

# Después cambiar a producción y recargar:
docker-compose exec caddy caddy reload
```

### Problema: Caché de certificado antiguo

```bash
# Si certificado viejo no se actualiza

# Solución 1: Borrar datos de Caddy
docker-compose down
docker volume rm caddy_data
docker-compose up -d

# Solución 2: Solo limpiar certificatos
docker-compose exec caddy rm -rf /data/caddy/certificates
docker-compose restart caddy
```

---

## 🔄 Actualizar Caddyfile Sin Downtime

### Opción 1: Reload (Recomendado)

```bash
# Editar Caddyfile localmente
nano caddy_config/Caddyfile

# Validar sintaxis
docker-compose exec caddy caddy validate

# Recargar sin reiniciar (sin downtime)
docker-compose exec caddy caddy reload
```

### Opción 2: Restart (Con breve parada)

```bash
# Editar Caddyfile
nano caddy_config/Caddyfile

# Reiniciar Caddy (~5 segundos downtime)
docker-compose restart caddy
```

---

## 📊 Parámetros de Configuración

| Parámetro | Descripción | Predeterminado | Modificable |
|-----------|-------------|----------------|------------|
| `flush_interval` | Buffer de respuesta | Auto | ✅ Sí |
| `dial_timeout` | Timeout conexión | 30s | ✅ Sí |
| `response_header_timeout` | Timeout headers | 30s | ✅ Sí |
| `lb_policy` | Balanceo de carga | round_robin | ✅ Sí |
| `transport http` | Configuración HTTP | Auto | ✅ Sí |

---

## 📈 Casos de Uso Avanzados

### Equilibrio de Carga (Múltiples n8n)

```caddy
n8n.tudominio.com {
    reverse_proxy n8n_1:5678 n8n_2:5678 n8n_3:5678 {
        lb_policy least_conn  # Conectar al menos cargado
        flush_interval -1
    }
}
```

### Rate Limiting

```caddy
n8n.tudominio.com {
    # Limitar a 100 solicitudes por minuto
    rate_limit {
        zone dynamic {
            key {http.request.remote.host}
            window 1m
            limit 100
        }
    }
    
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

### Compresión Avanzada

```caddy
n8n.tudominio.com {
    encode {
        gzip
        br          # Brotli (mejor que gzip)
        zstd        # Zstandard (futuro)
    }
    
    reverse_proxy n8n:5678 {
      flush_interval -1
    }
}
```

---

## 🔗 Referencias

- **Documentación Caddy**: https://caddyserver.com/docs/
- **Caddyfile Sintaxis**: https://caddyserver.com/docs/caddyfile/syntax
- **Reverse Proxy**: https://caddyserver.com/docs/caddyfile/directives/reverse_proxy
- **Let's Encrypt**: https://letsencrypt.org/

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Responsable**: Equipo de Infraestructura  
**Estado**: Production-Ready ✓

