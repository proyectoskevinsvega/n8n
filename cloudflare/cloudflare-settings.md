# Recomendaciones de configuración en Cloudflare para n8n

- Proxy activado (nube naranja) para n8n.kevinsvega.online
- SSL/TLS: Modo "Full" o "Full (strict)"
- Always Use HTTPS: Activado
- HTTP Strict Transport Security (HSTS): Activado (opcional, avanzado)
- Redirección automática de HTTP a HTTPS: Activada
- Caching: Estándar (no cachear API ni rutas de n8n)
- Rocket Loader: Desactivado
- WebSockets: Activado
- Firewall: Aplicar reglas personalizadas (ver cloudflare-firewall-rules.md)
