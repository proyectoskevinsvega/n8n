# Certificados de origen de Cloudflare (opcional)

Puedes generar un certificado de origen en Cloudflare y usarlo en Caddy en vez de Let's Encrypt.

## Pasos:
1. Ve a SSL/TLS > Origin Server en Cloudflare.
2. Genera un certificado y clave privada.
3. Configura Caddy para usar ese certificado (ver documentación de Caddy para custom certificates).

Esto es útil si quieres que solo Cloudflare pueda conectarse a tu servidor (modo "Full (strict)").
