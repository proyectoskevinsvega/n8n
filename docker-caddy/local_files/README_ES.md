# Carpeta local_files - Guía Profesional

## 📋 Descripción General

La carpeta `local_files` es el **espacio compartido de almacenamiento** entre el host local y el contenedor de n8n. Contiene:

- **Archivos locales**: Datos que n8n puede leer y procesar
- **Archivos generados**: Documentos, reportes, exportaciones creadas por n8n
- **Recursos compartidos**: Configuraciones, plantillas, scripts

**Contenidos:**
- **.gitkeep**: Archivo para mantener la carpeta en control de versiones (marcador)
- **(archivos dinámicos)**: Se crean/modifican en tiempo de ejecución

---

## 📂 Estructura y Función

```
local_files/
├── .gitkeep                    # Marcador para Git
├── uploads/                    # (Se crea dinámicamente)
│   └── archivo_subido.xlsx
├── exports/                    # (Se crea dinámicamente)
│   ├── reporte_20240115.pdf
│   └── datos_exportados.json
├── imports/                    # (Se crea dinámicamente)
│   └── datos_a_procesar.csv
└── custom_scripts/             # (Opcional - uso avanzado)
    └── custom_function.js
```

---

## 🔗 Montaje en Docker

### Configuración en docker-compose.yml

```yaml
volumes:
  # ... otros volúmenes ...
  - ${DATA_FOLDER}/local_files:/files
```

### Mapeo de Rutas

| Ubicación Host | Ubicación Contenedor | Propósito |
|----------------|----------------------|-----------|
| `~/n8n-data/local_files/` | `/files/` | Acceso desde n8n |
| (vacío inicialmente) | Auto-poblado | Se crean en runtime |

### Acceso desde n8n

En los nodos de n8n, los archivos están en:
```
/files/
```

Ejemplo en nodo "Execute Command":
```bash
# Listar archivos disponibles
ls -la /files/

# Procesar archivo
cat /files/datos.csv
```

---

## 📤 Subir Archivos a local_files

### Opción 1: Desde Host Local (Directo)

```bash
# Copiar archivo al contenedor n8n
docker cp /ruta/local/documento.pdf subfolderWithSSL_n8n_1:/files/

# O copiar múltiples archivos
docker cp /ruta/local/ subfolderWithSSL_n8n_1:/files/imports/
```

### Opción 2: Mediante n8n Web UI

**Dentro del flujo de n8n:**

1. Usar nodo **"Read Files from Disk"**
   - Ruta: `/files/`
   - Seleccionar archivo a leer

2. Usar nodo **"Write Binary File"**
   - Ruta: `/files/outputs/`
   - Guardar resultado

3. Usar nodo **"Execute Command"**
   - Comando: `cp /ruta/origen /files/destino`

### Opción 3: Mediante API de n8n

```bash
# Upload de archivo mediante curl
curl -X POST http://localhost:5678/api/v1/files \
  -F "file=@/ruta/local/documento.pdf" \
  -H "X-N8N-API-KEY: tu_api_key"
```

### Opción 4: Sincronización Automática

Crear script de sincronización:

```bash
#!/bin/bash
# sync_files.sh - Sincronizar archivos cada minuto

SOURCE_FOLDER="/ruta/local/compartir"
CONTAINER_ID="subfolderWithSSL_n8n_1"

while true; do
    docker cp $SOURCE_FOLDER/ $CONTAINER_ID:/files/
    sleep 60
done
```

Ejecutar en background:
```bash
chmod +x sync_files.sh
./sync_files.sh &
```

---

## 📥 Descargar Archivos Generados

### Opción 1: Desde Host Local (Directo)

```bash
# Copiar archivo del contenedor al host
docker cp subfolderWithSSL_n8n_1:/files/reporte.pdf ~/descargas/

# O copiar todo el directorio
docker cp subfolderWithSSL_n8n_1:/files/ ~/descargas/local_files_backup/
```

### Opción 2: Mediante SSH/SFTP

Si tienes SSH en el servidor:

```bash
# Descargar vía SSH
scp usuario@servidor.com:~/n8n-data/local_files/reporte.pdf ~/

# O con SFTP
sftp usuario@servidor.com
cd n8n-data/local_files/
get reporte.pdf
```

### Opción 3: Servir Archivos con HTTP

Crear nodo en n8n que sirva archivos:

```javascript
// En nodo "Function" de n8n
const fs = require('fs');
const path = require('path');

const filePath = path.join('/files', 'reporte.pdf');
const fileContent = fs.readFileSync(filePath);

return [{
    binary: {
        data: fileContent
    }
}];
```

### Opción 4: Webhook de Descarga

Crear webhook en n8n:

```
POST /webhook/download
↓
Leer archivo de /files/
↓
Enviar como descarga HTTP
```

---

## 🔐 Permisos de Archivos

### Propietario de la Carpeta

```bash
# Ver permisos actuales
ls -la ~/n8n-data/local_files/

# Cambiar propietario a usuario n8n en contenedor (UID 1000)
docker exec subfolderWithSSL_n8n_1 chown -R 1000:1000 /files

# Desde host (si tienes acceso)
sudo chown -R 1000:1000 ~/n8n-data/local_files/
```

### Permisos de Lectura/Escritura

```bash
# Dar permisos 755 (rwx-rx-rx)
chmod 755 ~/n8n-data/local_files/

# Dar permisos 777 (rwx-rwx-rwx) - menos seguro
chmod 777 ~/n8n-data/local_files/

# Dar permisos 644 a archivos (rw-r--r--)
chmod 644 ~/n8n-data/local_files/*
```

### Restricciones de Seguridad

```bash
# Crear carpeta solo-lectura para archivos
mkdir -p ~/n8n-data/local_files/readonly
chmod 555 ~/n8n-data/local_files/readonly

# Crear carpeta solo-escritura para uploads
mkdir -p ~/n8n-data/local_files/uploads
chmod 755 ~/n8n-data/local_files/uploads
```

---

## 📊 Casos de Uso Comunes

### Caso 1: Procesar CSV Local

```bash
# 1. Copiar archivo CSV a local_files
cp datos.csv ~/n8n-data/local_files/

# 2. En n8n, crear flujo:
#    - Nodo: Read Files from Disk → /files/datos.csv
#    - Nodo: Parse CSV
#    - Nodo: Process Data
#    - Nodo: Write JSON → /files/output.json
```

**Nodo "Read Files from Disk":**
```json
{
  "path": "/files/datos.csv"
}
```

### Caso 2: Generar Reportes PDF

```bash
# En n8n:
# - Nodo: Generate Report
# - Nodo: Convert HTML to PDF
# - Nodo: Write Binary File → /files/reports/reporte_20240115.pdf

# Descargar desde host
docker cp subfolderWithSSL_n8n_1:/files/reports/reporte_20240115.pdf ~/
```

### Caso 3: Backup Automático

```bash
# Crear backup diario de archivos
#!/bin/bash
BACKUP_DIR=~/backups/n8n-files
mkdir -p $BACKUP_DIR

docker exec subfolderWithSSL_n8n_1 \
  tar -czf /files/backup_$(date +%Y%m%d).tar.gz \
  --exclude='*.tar.gz' /files/

docker cp subfolderWithSSL_n8n_1:/files/backup_*.tar.gz $BACKUP_DIR/

# Agregar a crontab:
# 0 2 * * * ~/scripts/backup_n8n_files.sh
```

### Caso 4: Compartir Archivos Entre Flujos

```
Flujo 1: Genera datos
  ↓
  Guarda en /files/intermedios/
  ↓
Flujo 2: Lee datos
  ↓
  Procesa y guarda resultado
  ↓
/files/salida/archivo_final.json
```

### Caso 5: Sincronización Con Carpeta Externa

```bash
# Sincronizar con Google Drive (requiere tool)
rclone sync /files/ gdrive:/n8n-files/

# Sincronizar con S3 AWS
aws s3 sync /files/ s3://mi-bucket/n8n-files/

# Sincronizar con servidor FTP
lftp -u usuario,contraseña ftp.servidor.com \
  -e "mirror -R /files/ /datos-n8n; quit"
```

---

## 📈 Limpiar Archivos Antiguos

### Script de Limpieza Manual

```bash
# Eliminar archivos más antiguos de 30 días
find ~/n8n-data/local_files -type f -mtime +30 -delete

# Eliminar solo archivos temporales
find ~/n8n-data/local_files -name "*.tmp" -delete

# Eliminar pero mostrar qué se va a eliminar
find ~/n8n-data/local_files -type f -mtime +30 -exec ls -lh {} \;
```

### Automatizar Limpieza (Crontab)

```bash
# Editar crontab
crontab -e

# Agregar línea (ejecutar a las 3 AM cada día)
0 3 * * * find ~/n8n-data/local_files -type f -mtime +30 -delete

# Ver trabajos programados
crontab -l
```

### Limpieza Desde n8n

Crear flujo con:
```bash
# Nodo: Execute Command
find /files -type f -mtime +30 -delete
```

---

## 🐛 Solución de Problemas

### Problema: "Permission denied" al escribir archivos

```bash
# Causa: Permisos insuficientes

# Solución 1: Dar permisos a la carpeta
chmod 755 ~/n8n-data/local_files/

# Solución 2: Cambiar propietario a n8n (UID 1000)
docker exec subfolderWithSSL_n8n_1 chown -R 1000:1000 /files

# Solución 3: Ver propietario actual
ls -l ~/n8n-data/local_files/
```

### Problema: n8n no ve archivos copiados

```bash
# Causa: Caché o timing

# Solución 1: Esperar 5 segundos después de copiar
docker cp archivo.txt subfolderWithSSL_n8n_1:/files/
sleep 5

# Solución 2: Reiniciar n8n
docker-compose restart n8n

# Solución 3: Verificar que está en la ruta correcta
docker exec subfolderWithSSL_n8n_1 ls -la /files/
```

### Problema: Espacio en disco lleno

```bash
# Ver tamaño de carpeta
du -sh ~/n8n-data/local_files/

# Ver archivos más grandes
find ~/n8n-data/local_files -type f -exec du -h {} \; | sort -rh | head -20

# Comprimir archivos antiguos
tar -czf ~/n8n-data/local_files/archive_old.tar.gz \
  -C ~/n8n-data/local_files --exclude='archive_*.tar.gz' \
  --mtime 30 .

# Limpiar archivos muy antiguos
find ~/n8n-data/local_files -type f -mtime +90 -delete
```

### Problema: Archivo bloqueado o en uso

```bash
# Ver qué proceso usa el archivo
lsof ~/n8n-data/local_files/archivo.txt

# O dentro del contenedor
docker exec subfolderWithSSL_n8n_1 lsof /files/archivo.txt

# Forzar cierre (cuidado)
kill -9 <PID>
```

---

## 📋 Estructura Recomendada

### Organización de Carpetas

```
local_files/
├── inputs/                     # Archivos para procesar
│   ├── csv/                   # Datos CSV
│   ├── json/                  # Datos JSON
│   └── pdf/                   # Documentos PDF
│
├── outputs/                    # Archivos generados
│   ├── reports/               # Reportes generados
│   ├── exports/               # Datos exportados
│   └── archives/              # Archivos comprimidos
│
├── temp/                       # Archivos temporales
│   ├── processing/            # En proceso
│   └── cache/                 # Caché
│
├── templates/                  # Plantillas reutilizables
│   ├── html/                  # Templates HTML
│   └── formatos/              # Formatos de exportación
│
└── archive/                    # Archivos archivados
    └── 2024-01-15/           # Por fecha
        └── datos_procesados.tar.gz
```

---

## 📊 Monitoreo de Almacenamiento

### Ver Estadísticas

```bash
# Tamaño total
du -sh ~/n8n-data/local_files/

# Desglose por carpeta
du -h --max-depth=1 ~/n8n-data/local_files/ | sort -h

# Archivos más grandes
find ~/n8n-data/local_files -type f -exec du -h {} \; | sort -rh | head -10

# Cantidad de archivos
find ~/n8n-data/local_files -type f | wc -l

# Archivos por tipo
find ~/n8n-data/local_files -type f | sed 's/.*\.//' | sort | uniq -c | sort -rn
```

### Dashboard en tiempo real

```bash
# Usar 'watch' para monitoreo continuo
watch -n 5 'du -sh ~/n8n-data/local_files/ && echo "---" && find ~/n8n-data/local_files -type f | wc -l'
```

---

## 🔒 Estrategia de Seguridad

### Aislar Archivos Sensibles

```bash
# Crear carpeta protegida
mkdir -p ~/n8n-data/local_files/confidential
chmod 700 ~/n8n-data/local_files/confidential  # Solo propietario

# Encriptar archivos sensibles
gpg --encrypt --recipient user@email.com archivo_sensible.txt
```

### Escanear Malware (Opcional)

```bash
# Instalar ClamAV
sudo apt-get install clamav

# Escanear carpeta
clamscan -r ~/n8n-data/local_files/ --bell -i
```

### Auditoría de Acceso

```bash
# Ver cambios recientes
find ~/n8n-data/local_files -type f -mtime -1  # Última 24 horas

# Monitorear cambios en tiempo real
fswatch ~/n8n-data/local_files/
```

---

## 📞 Comandos Útiles Rápidos

```bash
# Listar contenido
docker exec subfolderWithSSL_n8n_1 ls -la /files/

# Buscar archivo específico
docker exec subfolderWithSSL_n8n_1 find /files -name "*.pdf"

# Contar archivos
docker exec subfolderWithSSL_n8n_1 find /files -type f | wc -l

# Ver árbol de directorios
docker exec subfolderWithSSL_n8n_1 tree /files/

# Copiar TO contenedor
docker cp ~/archivo.txt subfolderWithSSL_n8n_1:/files/

# Copiar FROM contenedor
docker cp subfolderWithSSL_n8n_1:/files/resultado.pdf ~/

# Sincronizar carpeta completa
docker cp ~/directorio/ subfolderWithSSL_n8n_1:/files/
```

---

## 🔗 Integración con n8n

### Nodos Útiles para Trabajar con Archivos

| Nodo | Función | Ruta Típica |
|------|---------|-----------|
| **Read Files from Disk** | Leer archivo local | `/files/` |
| **Write Binary File** | Guardar archivo binario | `/files/outputs/` |
| **Write Text File** | Guardar archivo texto | `/files/outputs/` |
| **Execute Command** | Ejecutar comando shell | Puede usar `/files/` |
| **Move Binary File** | Mover/renombrar archivo | `/files/` |
| **Delete Files** | Eliminar archivos | `/files/` |

---

## 📝 Ejemplo Completo: Flujo de Procesamiento

```
1. Usuario copia archivo a local_files/inputs/
   ↓
2. n8n flujo cada 5 minutos verifica /files/inputs/
   ↓
3. Nodo: Read Files from Disk (/files/inputs/)
   ↓
4. Nodo: Parse CSV/JSON
   ↓
5. Nodo: Transform Data
   ↓
6. Nodo: Write Binary File (/files/outputs/resultado.pdf)
   ↓
7. Usuario descarga resultado: docker cp container:/files/outputs/ ~/
```

---

**Versión**: 1.0  
**Actualizado**: 2024  
**Responsable**: Equipo de Infraestructura  
**Función**: Almacenamiento compartido Host-Contenedor  
**Estado**: Production-Ready ✓

