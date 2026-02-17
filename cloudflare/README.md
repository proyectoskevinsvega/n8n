# Configuración Cloudflare para n8n

Esta carpeta contiene archivos y guías para proteger y optimizar tu instancia de n8n usando Cloudflare.

## Archivos incluidos
- cloudflare-settings.md: Recomendaciones de configuración en el panel de Cloudflare
- cloudflare-firewall-rules.md: Ejemplo de reglas de firewall para proteger n8n
- cloudflare-page-rules.md: Ejemplo de reglas de página para redirecciones y seguridad
- cloudflare-origin-certificate.md: Cómo usar certificados de origen de Cloudflare (opcional)

## Pasos básicos
1. Apunta tu dominio (n8n.kevinsvega.online) a Cloudflare.
2. Activa el proxy (nube naranja) y elige modo SSL "Full" o "Full (strict)".
3. Aplica las reglas y configuraciones recomendadas en los archivos de esta carpeta.
4. Mantén Caddy como proxy inverso local para máxima seguridad.

---

Personaliza los archivos según tus necesidades y nivel de seguridad.
