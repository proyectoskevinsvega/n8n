# Cómo instalar Cloudflare Tunnel (Cloudflared) y exponer n8n de forma segura

## ¿Qué es Cloudflare Tunnel?
Cloudflare Tunnel (antes Argo Tunnel) permite exponer servicios locales a Internet de forma segura, sin abrir puertos en tu firewall. Ideal para exponer n8n sin exponer tu IP pública.

## Pasos para instalar y configurar Cloudflare Tunnel

### 1. Instalar cloudflared

#### En Ubuntu/Debian:
```
wget -O cloudflared.deb https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo dpkg -i cloudflared.deb
```

#### En Windows:
Descarga el ejecutable desde:
https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/installation/

### 2. Autenticar cloudflared con tu cuenta Cloudflare
```
cloudflared tunnel login
```
Esto abrirá una URL en tu navegador para autorizar el acceso.

### 3. Crear un túnel
```
cloudflared tunnel create n8n-tunnel
```

### 4. Configurar el túnel para exponer n8n
Crea un archivo config.yml (por ejemplo en C:\.cloudflared\ o ~/.cloudflared/):

```
tunnel: <TUNNEL_ID>
credentials-file: C:\.cloudflared\<TUNNEL_ID>.json

ingress:
  - hostname: n8n.kevinsvega.online
    service: http://localhost:5678
  - service: http_status:404
```

### 5. Asociar el túnel al dominio en Cloudflare
En el panel de Cloudflare, crea un registro CNAME para n8n.kevinsvega.online apuntando a <TUNNEL_ID>.cfargotunnel.com

### 6. Iniciar el túnel
```
cloudflared tunnel run n8n-tunnel
```

---

Consulta la documentación oficial para detalles avanzados:
https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/
