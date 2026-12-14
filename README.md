![The Vincel Pro](banner.png)

# ⚡ THE VINCEL PRO — CYBER PROTOCOL COMMAND CENTER ⚡

**The Vincel Pro** es un panel de administración integral y automatizado diseñado para gestionar servidores VPS de alto rendimiento en las industrias de telecomunicaciones, tunneling y redes VPN. 

Construido con una arquitectura multi-plataforma de última generación, permite desplegar y controlar múltiples protocolos simultáneamente desde una interfaz de terminal limpia, rápida y segura.

---

### 🚀 Características Principales

* **🌐 Compatibilidad Multi-Arquitectura Real:** Detección e instalación nativa automática tanto para servidores **ARM64** (Oracle Cloud, AWS Graviton) como para **AMD64 / x86_64** (DigitalOcean, Vultr, Linode, Contabo, Google Cloud).
* **⚡ Despliegue Instantáneo ("Zero-Config"):** Al finalizar la instalación, todos los protocolos esenciales arrancan encendidos y configurados automáticamente.
* **📊 Telemetría en Tiempo Real:** Monitoreo visual en vivo del consumo de RAM, carga de CPU, dirección IP pública, arquitectura del sistema y estado (`[ON]` / `[OFF]`) de cada servicio.
* **🛡️ Seguridad y Auto-Recuperación:** Incluye tareas programadas (`autoheal` y `autolimit`) que vigilan los servicios activos y controlan el límite de conexiones por usuario.

---

### 🛠️ Protocolos y Servicios Incluidos

El panel integra en un solo lugar las tecnologías más demandadas del mercado:

| Protocolo / Servicio | Descripción y Función |
| :--- | :--- |
| **SSH / Dropbear** | Conexión segura estándar y ligera para túneles tradicionales. |
| **SSL / Stunnel4** | Encriptación TLS/SSL lista en puerto 443 con certificados auto-generados. |
| **BHTTP / WebSocket (101)** | Respuesta `HTTP 101 Switching Protocols` nativa en Python de alta concurrencia. |
| **CloudFront WS** | Soporte dedicado para conexiones mediante CDN y cabeceras personalizadas. |
| **V2Ray / Xray Core** | Soporte para **VLESS + WebSocket** con generación de enlaces y códigos QR. |
| **PRHTTP / XHTTP** | Transporte moderno XHTTP de Xray Core para máxima evasión de bloqueos. |
| **Hysteria 2** | Protocolo UDP ultrarrápido de baja latencia ideal para redes móviles. |
| **SlowDNS (HCR / DNSTT)** | Túnel DNS funcional para conexiones sin saldo o redes restringidas. |
| **UDP / BadVPN (UDPGW)** | Reenvío UDP en puerto 7300 optimizado para juegos en línea y llamadas VoIP. |
| **Squid Proxy** | Proxy HTTP/HTTPS abierto y preconfigurado para tráfico directo. |
| **Herramientas Extra** | Soporte integrado para **WireGuard**, **OpenVPN**, **WARP (wgcf/wireproxy)**, **GOST**, **Snell v4**, **Brook** y **Chisel**. |

---

### 🎛️ Módulos de Administración

1. **Gestión de Protocolos (`ON / OFF`):** Enciende, apaga o reinicia cualquier servicio con un solo número.
2. **Control de Usuarios y Límites:** Crea cuentas con fecha de expiración, límite de dispositivos simultáneos y bloqueo automático al vencer.
3. **Gestor de Puertos:** Abre o cierra puertos en el firewall de manera rápida y sin conflictos.
4. **Optimización y Backups:** Limpieza de caché RAM, ajuste de DNS (`1.1.1.1` / `8.8.8.8`) y respaldo de base de datos de usuarios.

---

### 💻 Requisitos del Sistema

* **Sistema Operativo:** Ubuntu `20.04` / `22.04` / `24.04` LTS o Debian `11` / `12` (instalación limpia recomendada).
* **Arquitectura:** `aarch64` (ARM64) o `x86_64` (AMD64).
* **Permisos:** Acceso `root`.

---

### 💳 Planes y Licencias Oficiales

El acceso al instalador y al panel funciona mediante **Licencia Oficial vinculada a la IP de tu VPS**:

* 🗓 **Plan 1 Semana (7 días):** `$2 USD`
* 🗓 **Plan 15 Días:** `$5 USD`
* 🗓 **Plan 20 Días:** `$10 USD`
* 🗓 **Plan 30 Días:** `$15 USD`
* ♾️ **Plan Tiempo Ilimitado (Vitalicio):** `$30 USD`

> **¿Deseas adquirir tu licencia?**  
> Adquiere tu serial de forma automatizada a través de nuestro Bot oficial en Telegram: **[Vincel03_bot](https://t.me/Vincel03_bot)**

---

### 📥 Comando de Instalación Oficial

Una vez tengas tu **Serial de Licencia**, ejecuta como `root` en tu VPS:

bash <(curl -sL https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main/install.sh)

---
*Desarrollado por **By: The Vincel Pro** — Todos los derechos reservados.*


Instalador oficial multi-arquitectura (**ARM64** / **AMD64**).

```bash
bash <(curl -sL https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main/install.sh)
```
### 📸 Galería del Panel (Capturas Reales)

#### 🎛️ Interfaz Principal y Monitoreo en Vivo

| Panel Principal y Telemetría VPS | Vista Completa de los 23 Módulos |
| :---: | :---: |
| ![Panel Principal y Telemetría VPS](menu1.jpg) | ![Vista Completa de los 23 Módulos](menu18.jpg) |
| **Monitor de Servicios y Usuarios Online** | **Monitor Detallado de RAM y CPU** |
| ![Monitor de Servicios y Usuarios Online](menu9.jpg) | ![Monitor Detallado de RAM y CPU](menu20.jpg) |

#### 🌐 Protocolos y Túneles Multi-Arquitectura

| Centro de Control de Protocolos (18 ON) | Protocolos Avanzados (Reality / WG / TUIC / GOST) |
| :---: | :---: |
| ![Centro de Control de Protocolos](menu2.jpg) | ![Protocolos Avanzados](menu15.jpg) |
| **Gestor PRHTTP / XHTTP (Xray)** | **Servidor Trojan y Shadowsocks (QR)** |
| ![Gestor PRHTTP / XHTTP](menu7.jpg) | ![Servidor Trojan y Shadowsocks](menu8.jpg) |
| **Servidores Proxy (Squid / SOCKS5 / WS 101)** | **Gestor de Cuentas Google Cloud Run** |
| ![Servidores Proxy](menu11.jpg) | ![Gestor Google Cloud Run](menu6.jpg) |

#### 👥 Administración de Usuarios, Límites y Herramientas PRO

| Gestor de Cuentas, CloudFront y Bloqueos | Consumo y Límites en GB por Usuario |
| :---: | :---: |
| ![Gestor de Cuentas y Bloqueos](menu3.jpg) | ![Consumo y Límites en GB](menu17.jpg) |
| **Herramientas PRO (Bot / SSL / Sub v2rayNG)** | **Gestor Universal de Puertos (TCP / UDP)** |
| ![Herramientas PRO](menu10.jpg) | ![Gestor Universal de Puertos](menu4.jpg) |

#### 🛡️ Ciberseguridad, Optimización y Control Total

| Centro de Ciberseguridad y Auditoría | Maestro v4.0 (Payloads y Escudo Anti-DDoS) |
| :---: | :---: |
| ![Centro de Ciberseguridad](menu14.jpg) | ![Maestro v4.0](menu13.jpg) |
| **Diagnóstico de Red, SNI/CDN y Speedtest** | **Optimización Google BBR y Auto-Expiración** |
| ![Diagnóstico de Red](menu12.jpg) | ![Optimización BBR](menu5.jpg) |
| **Control Total de Energía y Horarios** | **Reinicio Automático Programado del VPS** |
| ![Control Total de Energía](menu16.jpg) | ![Reinicio Automático VPS](menu21.jpg) |
| **Selector de DNS (Cloudflare / AdGuard)** | **Personalización Visual (Temas y Banners)** |
| ![Selector de DNS](menu19.jpg) | ![Personalización Visual](menu22.jpg) |

