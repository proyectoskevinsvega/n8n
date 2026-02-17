# n8n Hosting - Guía Completa de Despliegue

## 🎯 Bienvenida

Este repositorio contiene **configuraciones profesionales de Docker y Kubernetes** para desplegar **n8n** (plataforma de automatización de flujos de trabajo) en producción con diferentes niveles de complejidad y escalabilidad.

**n8n** es una plataforma open-source de automatización que permite crear y ejecutar flujos de trabajo complejos sin necesidad de código, integrando cientos de aplicaciones y servicios.

---

## 📋 Contenido del Repositorio

```
n8n-hosting-main/
├── README.md                       # Este archivo (general)
│
├── docker-compose/                 # Despliegues Docker Compose
│   ├── withPostgres/
│   │   ├── README_ES.md           📖 Guía profesional en español
│   │   ├── docker-compose.yml
│   │   ├── .env
│   │   └── init-data.sh
│   │
│   ├── withPostgresAndWorker/
│   │   ├── README_ES.md           📖 Guía profesional en español
│   │   ├── docker-compose.yml
│   │   ├── .env
│   │   └── init-data.sh
│   │
│   ├── subfolderWithSSL/
│   │   ├── README_ES.md           📖 Guía profesional en español
│   │   ├── docker-compose.yml
│   │   └── .env
│   │
│   └── withPostgresOptimized/     ⭐ NUEVO - Recursos limitados
│       ├── README_ES.md           📖 Guía profesional en español
│       ├── docker-compose.yml
│       ├── .env
│       └── init-data.sh
│
├── docker-caddy/                   # Despliegue con Caddy
│   ├── README_ES.md               📖 Documentación general
│   ├── docker-compose.yml
│   ├── .env
│   │
│   ├── caddy_config/
│   │   ├── README_ES.md           📖 Configuración Caddyfile
│   │   ├── Caddyfile
│   │   └── .gitkeep
│   │
│   └── local_files/
│       ├── README_ES.md           📖 Almacenamiento compartido
│       └── .gitkeep
│
└── kubernetes/
    ├── README_ES.md               📖 Guía Kubernetes profesional
    ├── namespace.yaml
    ├── postgres-*.yaml
    ├── n8n-*.yaml
    └── LICENSE
```

---

## 🚀 Inicio Rápido - Acceso a Documentación

### 📚 Documentación Completa por Sección

| Configuración | Descripción | Documentación |
|---|---|---|
| **Desarrollo/Testing** | PostgreSQL + n8n monolítico | [📖 docker-compose/withPostgres/README_ES.md](docker-compose/withPostgres/README_ES.md) |
| **Producción Escalable** | PostgreSQL + Redis + Workers | [📖 docker-compose/withPostgresAndWorker/README_ES.md](docker-compose/withPostgresAndWorker/README_ES.md) |
| **Producción Traefik** | Traefik + SSL automático | [📖 docker-compose/subfolderWithSSL/README_ES.md](docker-compose/subfolderWithSSL/README_ES.md) |
| **Configuración Caddy** | Reverse proxy Caddy | [📖 docker-caddy/caddy_config/README_ES.md](docker-caddy/caddy_config/README_ES.md) |
| **Almacenamiento** | Archivos compartidos | [📖 docker-caddy/local_files/README_ES.md](docker-caddy/local_files/README_ES.md) |
| **Recursos Limitados** | Para servidores compartidos | [📖 docker-compose/withPostgresOptimized/README_ES.md](docker-compose/withPostgresOptimized/README_ES.md) |
| **Kubernetes** | Orquestación K8s | [📖 kubernetes/README_ES.md](kubernetes/README_ES.md) |

---

## 🎯 Elegir la Configuración Adecuada

### 1️⃣ **withPostgres** (Recomendado para Desarrollo/Testing)

- **Complejidad**: ⭐ Baja
- **Componentes**: PostgreSQL + n8n (monolítico)
- **Casos de uso**: Desarrollo, testing, entornos pequeños
- **Escalabilidad**: Limitada (~5 flujos simultáneos)
- **Recursos**: ~500MB RAM

**Inicio rápido:**
```bash
cd docker-compose/withPostgres
nano .env  # Configurar contraseñas
docker-compose up -d
# Acceso: http://localhost:5678
```

**📖 Documentación:** [Guía Completa](docker-compose/withPostgres/README_ES.md)

---

### 2️⃣ **withPostgresAndWorker** (Recomendado para Producción Crítica)

- **Complejidad**: ⭐⭐⭐ Media-Alta
- **Componentes**: PostgreSQL + Redis + n8n Server + Worker(s)
- **Casos de uso**: Producción, carga alta, flujos complejos
- **Escalabilidad**: Alta (múltiples workers)
- **Recursos**: ~2GB RAM (base)

**Inicio rápido:**
```bash
cd docker-compose/withPostgresAndWorker
nano .env  # Configurar contraseñas
docker-compose up -d
docker-compose scale n8n-worker=3  # Agregar workers
```

**📖 Documentación:** [Guía Completa](docker-compose/withPostgresAndWorker/README_ES.md)

---

### 3️⃣ **subfolderWithSSL** (Recomendado para Producción Segura con Traefik)

- **Complejidad**: ⭐⭐ Media
- **Componentes**: Traefik + n8n + certificados SSL automáticos
- **Casos de uso**: Producción internet-facing, seguridad máxima
- **Escalabilidad**: Media
- **Recursos**: ~1GB RAM

**Inicio rápido:**
```bash
cd docker-compose/subfolderWithSSL
nano .env  # Configurar: DOMAIN_NAME, SSL_EMAIL, DATA_FOLDER
mkdir -p ~/n8n-data/letsencrypt
chmod 600 ~/n8n-data/letsencrypt/acme.json
docker-compose up -d
# Acceso: https://tu-dominio.com/n8n
```

**📖 Documentación:** [Guía Completa](docker-compose/subfolderWithSSL/README_ES.md)

---

### 4️⃣ **docker-caddy** (Recomendado para Producción Estándar)

- **Complejidad**: ⭐⭐ Media
- **Componentes**: Caddy + n8n + certificados automáticos
- **Casos de uso**: Producción con dominio propio, alternativa a Traefik
- **Escalabilidad**: Media
- **Recursos**: ~1GB RAM

**Inicio rápido:**
```bash
cd docker-caddy
nano .env  # Configurar dominio
docker-compose up -d
# Acceso: https://tu-dominio.com
```

**Subdocumentación:**
- [🔧 Caddy Config](docker-caddy/caddy_config/README_ES.md)
- [📁 Local Files](docker-caddy/local_files/README_ES.md)

---

### 5️⃣ **withPostgresOptimized** (⭐ NUEVO - Para Recursos Limitados)

- **Complejidad**: ⭐ Baja
- **Componentes**: n8n optimizado (usa PostgreSQL/Redis existentes)
- **Casos de uso**: Servidores locales, VPS compartidas, desarrollo
- **Escalabilidad**: Limitada (5-10 flujos simultáneos)
- **Recursos**: Solo 1.5GB RAM, 1.5 vCPU

**Ideal para:**
- ✅ Servidores con otros proyectos corriendo
- ✅ VPS con recursos limitados (4GB RAM total)
- ✅ Desarrollo y testing
- ✅ Se conecta a PostgreSQL/Redis existentes
- ✅ No duplica servicios

**Inicio rápido:**
```bash
cd docker-compose/withPostgresOptimized
# Inicializar PostgreSQL (si no existe)
chmod +x init-data.sh
psql -h localhost -U postgres -f init-data.sh
# Configurar credenciales
nano .env
# Levantar n8n
docker-compose up -d
# Acceso: http://localhost:5678
```

**📖 Documentación:** [Guía Completa](docker-compose/withPostgresOptimized/README_ES.md)

---

### 6️⃣ **Kubernetes** (Recomendado para Orquestación Empresarial)

- **Complejidad**: ⭐⭐⭐⭐ Alta
- **Componentes**: Manifiestos YAML para K8s
- **Casos de uso**: Producción empresarial, auto-escalado
- **Escalabilidad**: Infinita (horizontal)
- **Recursos**: Configurable

**Inicio rápido:**
```bash
cd kubernetes
kubectl apply -f namespace.yaml
kubectl apply -f postgres-secret.yaml
kubectl apply -f postgres-configmap.yaml
kubectl apply -f postgres-*.yaml
kubectl apply -f n8n-*.yaml
# Acceso: http://<EXTERNAL-IP>:5678
```

**📖 Documentación:** [Guía Kubernetes Completa](kubernetes/README_ES.md)

---

## 📊 Comparativa de Configuraciones

| Característica | withPostgres | withPostgres<br/>Optimized | withPostgres<br/>AndWorker | subfolderWithSSL | docker-caddy | Kubernetes |
|---|---|---|---|---|---|---|
| **Complejidad** | ⭐ | ⭐ | ⭐⭐⭐ | ⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐ |
| **BD Externa** | ✅ Incluida | ✅ Existente | ✅ Incluida | ❌ | ✅ | ✅ |
| **SSL/TLS** | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Reverse Proxy** | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Escalabilidad** | Baja | Muy Baja | Alta | Media | Media | ✅ Infinita |
| **Workers** | Monolítico | Monolítico | ✅ Múltiples | Monolítico | Monolítico | ✅ Múltiples |
| **Redis Queue** | ❌ | Opcional | ✅ | ❌ | ❌ | ❌ |
| **Auto-scaling** | ❌ | ❌ | Manual | ❌ | ❌ | ✅ Automático |
| **Ideal para** | Desarrollo | Recursos<br/>Limitados | Producción | Producción | Producción | Empresa |
| **Costo de Recursos** | Bajo | Muy Bajo | Alto | Medio | Medio | Variable |
| **Internet-Ready** | ⚠️ No | ⚠️ No | ⚠️ No | ✅ Sí | ✅ Sí | ✅ Sí |

---

## 🔧 Requisitos Previos

### Para Todas las Configuraciones

- **Docker**: >= 20.10
- **Docker Compose**: >= 1.29 (solo Docker Compose)
- **SO**: Linux, macOS o Windows (WSL2)
- **RAM mínima**: 2GB
- **Disco**: 20GB mínimo (50GB recomendado)

### Para Configuraciones SSL (subfolderWithSSL, docker-caddy)

- **Dominio propio**: ej: `tudominio.com`
- **Acceso a DNS**: Poder configurar registros A
- **Puerto 443 abierto**: En firewall y router
- **Email válido**: Para notificaciones de certificados

### Para Kubernetes

- **Cluster Kubernetes**: >= 1.19
- **kubectl**: Configurado y con acceso al cluster
- **Helm** (opcional): Para facilitar despliegues
- **Storage provisioner**: Para PersistentVolumeClaim

---

## 🎓 Guías de Aprendizaje Recomendadas

### Para Principiantes

1. Leer esta guía general (README.md)
2. Revisar [docker-compose/withPostgres/README_ES.md](docker-compose/withPostgres/README_ES.md)
3. Desplegar localmente con **withPostgres**
4. Crear primeros flujos de n8n
5. Experimentar con integraciones

### Para Desarrolladores

1. Leer todas las documentaciones
2. Desplegar [docker-compose/withPostgresAndWorker](docker-compose/withPostgresAndWorker/README_ES.md)
3. Personalizar configuraciones
4. Implementar CI/CD
5. Contribuir al repositorio

### Para DevOps/SRE

1. Revisar todas las configuraciones
2. Estudiar [docker-compose/subfolderWithSSL/README_ES.md](docker-compose/subfolderWithSSL/README_ES.md)
3. Desplegar con Traefik o Caddy
4. Implementar [kubernetes/README_ES.md](kubernetes/README_ES.md)
5. Configurar monitoreo y alertas

---

## 📚 Documentación Detallada por Módulo

### Docker Compose - Configuración Simple
📍 **Ubicación**: `docker-compose/withPostgres/`  
📖 **Documentación**: [Leer Guía Completa](docker-compose/withPostgres/README_ES.md)

**Contenido:**
- Instalación paso a paso
- Configuración de PostgreSQL
- Comandos útiles
- Troubleshooting
- Estrategia de backups
- Seguridad y mejores prácticas

---

### Docker Compose - Distribuida con Workers
📍 **Ubicación**: `docker-compose/withPostgresAndWorker/`  
📖 **Documentación**: [Leer Guía Completa](docker-compose/withPostgresAndWorker/README_ES.md)

**Contenido:**
- Arquitectura distribuida
- PostgreSQL + Redis + Workers
- Escalabilidad horizontal
- Monitoreo de flujos
- Gestión de colas
- Producción avanzada

---

### Docker Compose - Producción Segura (Traefik)
📍 **Ubicación**: `docker-compose/subfolderWithSSL/`  
📖 **Documentación**: [Leer Guía Completa](docker-compose/subfolderWithSSL/README_ES.md)

**Contenido:**
- Traefik como reverse proxy
- SSL/TLS automático con Let's Encrypt
- Configuración de dominio
- Seguridad en producción
- Certificados automáticos
- Acceso desde internet seguro

---

### Docker Caddy - Reverse Proxy
📍 **Ubicación**: `docker-caddy/caddy_config/`  
📖 **Documentación**: [Leer Guía Completa](docker-caddy/caddy_config/README_ES.md)

**Contenido:**
- Sintaxis y configuración de Caddyfile
- Múltiples dominios
- Parámetros de reverse proxy
- Certificados SSL
- Headers de seguridad
- Casos de uso avanzados

---

### Almacenamiento Compartido
📍 **Ubicación**: `docker-caddy/local_files/`  
📖 **Documentación**: [Leer Guía Completa](docker-caddy/local_files/README_ES.md)

**Contenido:**
- Montaje de volúmenes
- Subir y descargar archivos
- Permisos y seguridad
- Casos de uso comunes
- Sincronización de datos
- Limpiar archivos antiguos

---

### Kubernetes - Orquestación Empresarial
📍 **Ubicación**: `kubernetes/`  
📖 **Documentación**: [Leer Guía Completa](kubernetes/README_ES.md)

**Contenido:**
- Manifiestos YAML explicados
- Namespace, Secrets, ConfigMaps
- Deployments y Services
- PersistentVolumeClaim
- Despliegue paso a paso
- Escalabilidad y monitoreo
- Seguridad en K8s

---

## 🚀 Guía Rápida de Despliegue

### Paso 1: Clonar Repositorio

```bash
git clone https://github.com/n8n-io/n8n-hosting.git
cd n8n-hosting/n8n-hosting-main
ls -la  # Ver estructuras disponibles
```

### Paso 2: Elegir Configuración

```bash
# Opción A: Desarrollo
cd docker-compose/withPostgres

# Opción B: Producción escalable
cd docker-compose/withPostgresAndWorker

# Opción C: Producción SSL/Traefik
cd docker-compose/subfolderWithSSL

# Opción D: Producción SSL/Caddy
cd docker-caddy

# Opción E: Kubernetes
cd kubernetes
```

### Paso 3: Leer Documentación Específica

```bash
# Ver documentación detallada
cat README_ES.md

# O abrir en navegador
# Ver links en la tabla anterior
```

### Paso 4: Configurar Variables

```bash
# Ver variables actuales
cat .env

# Editar con valores seguros
nano .env

# Generar contraseñas aleatorias
openssl rand -base64 32  # Ejecutar varias veces
```

### Paso 5: Desplegar

```bash
# Para Docker Compose
docker-compose pull
docker-compose up -d

# Para Kubernetes
kubectl apply -f .
```

---

## 💡 Tips y Mejores Prácticas

### Selecciona por Caso de Uso

```
¿Dónde ejecutarás n8n?

├─ LOCAL/PRUEBAS
│  ├─ Servidor dedicado: withPostgres
│  │  🎯 Rápido de instalar, bajo consumo
│  └─ Servidor compartido: withPostgresOptimized
│     🎯 Usa BD existente, mínimo consumo

├─ PRODUCCIÓN (UN SERVIDOR)
│  ├─ Sin HTTPS: withPostgres
│  └─ Con HTTPS: docker-caddy (más simple)

├─ PRODUCCIÓN (MÚLTIPLES SERVIDORES)
│  ├─ Alta carga: withPostgresAndWorker
│  └─ Máxima seguridad: subfolderWithSSL

└─ PRODUCCIÓN EMPRESARIAL
   └─ Usa: Kubernetes
      ✓ Auto-escalado
      ✓ Alta disponibilidad
      ✓ Actualizaciones sin downtime
```

### Seguridad

- ✅ Cambiar TODAS las contraseñas en `.env`
- ✅ Usar contraseñas mínimo 32 caracteres
- ✅ Nunca commitear `.env` a Git
- ✅ Usar SSL/TLS en producción
- ✅ Implementar backups automáticos
- ✅ Monitorear logs regularmente

### Rendimiento

- ✅ Ajustar recursos según carga
- ✅ Usar volumenes persistentes
- ✅ Limpiar datos antiguos regularmente
- ✅ Implementar health checks
- ✅ Configurar límites de recursos

---

## 🔗 Diagrama de Decisión

```
┌─ ¿Qué necesitas? ─────────────────────────────────┐
│                                                     │
│  Comenzar hoy                                      │
│  └─ Usa withPostgres                              │
│     📖 Ver: docker-compose/withPostgres/          │
│                                                     │
│  Producción escalable                              │
│  └─ Usa withPostgresAndWorker                     │
│     📖 Ver: docker-compose/withPostgresAndWorker/ │
│                                                     │
│  Producción segura + dominio                       │
│  ├─ Usa subfolderWithSSL (Traefik)                │
│  │  📖 Ver: docker-compose/subfolderWithSSL/      │
│  └─ Usa docker-caddy (más simple)                 │
│     📖 Ver: docker-caddy/                         │
│                                                     │
│  Empresa + orquestación                            │
│  └─ Usa Kubernetes                                │
│     📖 Ver: kubernetes/                           │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

## 📞 Centro de Ayuda

### Documentación Rápida

| Pregunta | Documentación |
|----------|---|
| ¿Cómo instalar localmente? | [withPostgres/README_ES.md](docker-compose/withPostgres/README_ES.md) |
| ¿Cómo escalar en producción? | [withPostgresAndWorker/README_ES.md](docker-compose/withPostgresAndWorker/README_ES.md) |
| ¿Cómo usar SSL/HTTPS? | [subfolderWithSSL/README_ES.md](docker-compose/subfolderWithSSL/README_ES.md) |
| ¿Cómo configurar Caddy? | [caddy_config/README_ES.md](docker-caddy/caddy_config/README_ES.md) |
| ¿Cómo gestionar archivos? | [local_files/README_ES.md](docker-caddy/local_files/README_ES.md) |
| ¿Cómo usar Kubernetes? | [kubernetes/README_ES.md](kubernetes/README_ES.md) |

### Enlaces Externos

- **n8n Docs**: https://docs.n8n.io/
- **n8n Community**: https://community.n8n.io/
- **Docker**: https://www.docker.com/
- **Kubernetes**: https://kubernetes.io/

---

## ❓ Preguntas Frecuentes

**P: ¿Por dónde empiezo?**  
R: Lee esta guía y luego consulta [withPostgres/README_ES.md](docker-compose/withPostgres/README_ES.md)

**P: ¿Cuál es la mejor para producción?**  
R: Depende: subfolderWithSSL para seguridad, Kubernetes para escalabilidad

**P: ¿Dónde está toda la documentación?**  
R: En los archivos README_ES.md de cada carpeta (ver tabla de documentación)

**P: ¿Cómo agrego más workers?**  
R: Solo en withPostgresAndWorker: `docker-compose scale n8n-worker=3`

**P: ¿Es seguro para producción?**  
R: Sí, especialmente subfolderWithSSL y docker-caddy con SSL

---

## 🎯 Mapeo de Archivos Importantes

```
Para CADA CONFIGURACIÓN, encontrarás:

✅ README_ES.md          - Guía completa en español
✅ docker-compose.yml    - Definición de servicios
✅ .env                  - Variables de entorno
✅ init-data.sh          - Script inicialización (si aplica)
```

**Documentación disponible en:**
```
docker-compose/withPostgres/README_ES.md
docker-compose/withPostgresOptimized/README_ES.md  ⭐ NUEVO
docker-compose/withPostgresAndWorker/README_ES.md
docker-compose/subfolderWithSSL/README_ES.md
docker-caddy/README_ES.md
docker-caddy/caddy_config/README_ES.md
docker-caddy/local_files/README_ES.md
kubernetes/README_ES.md
```

---

## 📝 Estado del Proyecto

**Versión**: 1.0  
**Actualizado**: 2024  
**Compatible con n8n**: >= 1.0  
**Estado**: ✅ Production-Ready  

### Documentación Incluida

- ✅ 8 READMEs profesionales en español (incluye withPostgresOptimized ⭐ NUEVO)
- ✅ Análisis detallado de cada archivo
- ✅ Guías paso a paso
- ✅ Troubleshooting completo
- ✅ Estrategias de seguridad
- ✅ Mejores prácticas

---

## 🚀 Próximos Pasos

1. **Selecciona** tu configuración en la tabla anterior
2. **Abre** el README_ES.md correspondiente
3. **Sigue** la guía paso a paso
4. **Despliega** localmente primero
5. **Escala** a producción cuando esté listo

---

**¿Listo para comenzar? Selecciona una carpeta de arriba y comienza tu viaje con n8n.** 🚀

**Todas las documentaciones están en español, son profesionales y están listas para producción.** ✅

