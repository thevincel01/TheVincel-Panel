# ⚡ THE VINCEL PRO (v6.3) — Panel Multi-Protocolo & Ecosistema Comercial

![Version](https://shields.io)
![Arch](https://shields.io)
![OS](https://shields.io)

**The Vincel Pro** es una solución integral de administración de servidores VPN/Proxy y gestión comercial automatizada, diseñada con soporte nativo para arquitecturas **ARM64 (Oracle Cloud Ampere / Raspberry Pi)** y **AMD64 (x86_64)**.

---

## 🚀 Novedades y Módulos Incluidos (v6.3)

### 🔌 Protocolos de Conexión Multi-Core (35 Módulos)
* **SSH & Dropbear:** Túneles SSH tradicionales de alta velocidad con control de límites y expiración.
* **SSL / Stunnel4 & WebSocket 101 (BHTTP / CloudFront):** Encapsulamiento TLS y soporte para CDN.
* **Xray Core (VLESS / Trojan / Shadowsocks / XHTTP):** Configuración automática con generación de enlaces listos para importar.
* **VMess + WebSocket (Módulo 27):** Servidor independiente con generación instantánea de enlaces Base64 (`vmess://`).
* **SSH-UDP / ZIVPN Server (Módulo 27):** Servidor UDP nativo optimizado para *HTTP Custom (UDP Request)* y *ZIVPN*.
* **NaiveProxy HTTP/2 TLS & ShadowTLS v3 (Módulo 27):** Tráfico enmascarado bajo TLS 1.3 para evadir inspección profunda de paquetes (DPI).
* **Sing-Box Multi-Core (Módulo 27):** Motor unificado compatible con *NekoBox* y *Hiddify*.
* **Redes Avanzadas (Módulo 35):**
  * **VPN WireGuard (`wg0`)** con creación de clientes y **código QR en terminal**.
  * **Cloudflare WARP Proxy (`127.0.0.1:40000`)** para desbloqueo de contenido y protección de IP.
  * **Túnel SlowDNS (`dnstt` Puerto 53/5300 UDP)** con generación de llave pública.
  * **Certificados SSL Reales Gratuitos** mediante *Certbot / Let's Encrypt*.

### 🛠️ Gestión Inteligente del Servidor
* **Auto-Asignador de Puertos Libres (`Auto-FreePort`):** Detecta conflictos de puertos en tiempo real y asigna puertos disponibles automáticamente sin errores de arranque.
* **Gestor de Servicios en Vivo (Módulo 32):** Visualización `[ON / OFF]`, inicio y detención masiva con barra de progreso (`%`), cambio de puertos en caliente y **blindaje permanente del SSH (`:22`)**.
* **Mapa de Puertos Reales y Credenciales (Módulo 33):** Auditoría en tiempo real de todos los puertos TCP/UDP activos y rutas de conexión.
* **Servidor FTP Seguro Aislado (Módulo 28):** Gestión de cuentas `vsftpd` con aislamiento `chroot` por usuario.
* **Suite de Herramientas & Seguridad (Módulos 29, 30 y 31):** Hosting directo de payloads (`.hc`, `.ehi`, `.npvt`), escáner de subdominios CDN/SNI, Speedtest real, verificador de IP limpia/Blacklist, Google BBR, Escudo Anti-Torrent, Fail2Ban Pro y Watchdog 24/7.
* **Actualización Remota & Backup en Nube (Módulos 25 y 26):** Actualización con 1 clic sin perder usuarios y respaldos automáticos enviados a Telegram.
* **Desinstalador Seguro con Doble Confirmación (Módulo 34):** Permite desinstalar servicios individuales o limpiar el panel completo de forma segura.

### 💳 Ecosistema Comercial y Licenciamiento 24/7
* **Control de Licencias Blindado:** Auto-amarre por IP única (`Auto-Bind`), expiración exacta por fecha, hora y segundos (`America/Santo_Domingo`) y contador regresivo en vivo.
* **Bots de Venta y Revendedores (Telegram & WhatsApp):** Tienda automatizada con aprobación de pagos en 1 clic, **sistema de revendedores con saldo prepagado** y alertas automáticas de vencimiento.

---

## 📥 Instalación Rápida (Usuario `root`)

Ejecuta el siguiente comando en tu servidor **Ubuntu / Debian (ARM64 o AMD64)**:

```bash
curl -sL "https://githubusercontent.com" -o install.sh && bash install.sh
```

> **Nota:** Para adquirir una licencia oficial o saldo de revendedor, contacta a nuestro bot oficial en Telegram (**`@Vincel03_bot`**) o vía WhatsApp.
