# Ejemplo de reglas de firewall para n8n en Cloudflare

- Permitir solo ciertos países (opcional)
- Bloquear bots conocidos
- Desafiar (challenge) a IPs sospechosas
- Bloquear acceso a rutas sensibles (por ejemplo, /metrics, /admin si existieran)
- Permitir solo métodos GET, POST, OPTIONS

## Ejemplo de expresión (Firewall Rule)
```
(http.request.uri.path contains "/metrics") or (not http.request.method in {"GET" "POST" "OPTIONS"})
```
Acción: Bloquear o Desafiar
