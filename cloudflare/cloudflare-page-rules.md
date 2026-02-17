# Ejemplo de reglas de página para n8n en Cloudflare

- Redirigir todo HTTP a HTTPS
- Desactivar cache para rutas /webhook/* y /rest/*
- Seguridad alta para todo el dominio

## Ejemplo de Page Rule
```
URL: https://n8n.kevinsvega.online/webhook/*
Settings: Cache Level: Bypass
```
