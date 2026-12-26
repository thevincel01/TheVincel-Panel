## [v28.6] - 2026-12-26
- **Botón 110:** Escudo Militar Global (Bóveda SHA-256, inmutabilidad chattr +i, cero falsos positivos) & Máquina del Tiempo (30 días).
- **Puentes WA/TG:** Entrega multimedia dual, traducción @lid y respuestas sin deslizar.
- **OTA & Instalador:** Paquetes `vincel_core.tar.gz`, `vincel_master_full.tar.gz` e `install.sh` actualizados a `v28.6 [110 MÓDULOS]`.

# 📜 Historial Completo de Versiones — The Vincel Panel Pro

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

* 🗓 **⚡ **Plan 1 Día de Prueba:** `$2 USD`
* 📅 Plan 1 Semana (7 días):** `$2 USD`
* 🗓 **Plan 15 Días:** `$5 USD`
* 🗓 **Plan 20 Días:** `$10 USD`
* 🗓 **Plan 30 Días:** `$15 USD`
* ♾️ **Plan Tiempo Ilimitado (Vitalicio):** `$30 USD`

> **¿Deseas adquirir tu licencia?**  
> Adquiere tu serial de forma automatizada a través de nuestro Bot oficial en Telegram: **✈️ [@vincel_store_oficial_bot](https://t.me/vincel_store_oficial_bot)**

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


---

## 🔥 Nuevas Herramientas y Actualizaciones Integradas (v5.0 — v6.3)

### 🔌 Protocolos Ultra-Avanzados y Gestor Multi-Usuario (Módulo 27)
* **VMess + WebSocket (Xray Core):** Creación de cuentas independientes con generación instantánea de enlace Base64 (`vmess://`).
* **SSH-UDP / ZIVPN UDP Server:** Optimizado para conexiones móviles de baja latencia en *HTTP Custom (UDP Request)* y *ZIVPN*.
* **NaiveProxy HTTP/2 TLS & ShadowTLS v3:** Encapsulamiento TLS 1.3 para evadir inspección profunda de paquetes (DPI).
* **Sing-Box Multi-Core:** Motor unificado compatible con *NekoBox* y *Hiddify*.
* **Gestor Completo de Cuentas:** Permite listar todas las cuentas creadas, bloquear/desbloquear usuarios en caliente y cambiar nombres de usuario, contraseñas o UUIDs.

### 🌐 Redes Avanzadas y Conectividad (Módulo 35)
* **Servidor VPN WireGuard (`wg0`):** Creación de clientes con generación de archivos `.conf` y **código QR en pantalla**, consulta de lista de usuarios y eliminación individual.
* **Cloudflare WARP Proxy (`127.0.0.1:40000`):** Desbloqueo de plataformas de streaming y protección de IP saliente.
* **Túnel SlowDNS (`dnstt` Puerto 53 / 5300 UDP):** Servidor DNS túnel con generación de llave pública lista para usar.
* **Certificados SSL Reales Gratuitos (Let's Encrypt / Certbot):** Emisión automática de certificados TLS válidos para cualquier dominio.

### ⚙️ Control Total del Servidor y Puertos (Módulos 28 — 34)
* **Servidor FTP Seguro Aislado (`vsftpd` — Módulo 28):** Creación y administración de usuarios FTP con carpetas privadas (`chroot`).
* **Hosting Directo de Configs y Escáner SNI (Módulo 29):** Servidor web integrado (`:8090`) para compartir archivos `.hc`, `.ehi`, `.npvt` con enlace directo, escáner de subdominios CDN/Zero-Rating, monitor de conexiones y limpiador profundo de RAM.
* **Diagnóstico y Rendimiento de Red (Módulo 30):** Test de velocidad real (*Speedtest*), auditoría de IP limpia/Blacklist y activación de **Google BBR + Turbo TCP**.
* **Escudo Anti-Abuso y Watchdog 24/7 (Módulo 31):** Bloqueo de Torrents/P2P, **Fail2Ban Pro** contra ataques de fuerza bruta, generador rápido de payloads y auto-reinicio automático de servicios caídos.
* **Gestor de Servicios en Vivo + Auto-Puertos Libres (Módulo 32):** Control `[ON / OFF]` de todos los servicios con barra de progreso (`%`), **asignación automática de puertos libres sin conflictos**, cambio de puertos en vivo y **blindaje permanente del SSH (`:22`)**.
* **Mapa de Puertos Reales y Credenciales (Módulo 33):** Tabla en tiempo real con el puerto exacto TCP/UDP y rutas de cada protocolo activo.
* **Desinstalador Seguro con Doble Confirmación (Módulo 34):** Permite desinstalar protocolos individuales o eliminar el panel completo de forma segura.

### 💳 Ecosistema Comercial, Revendedores y Soporte 24/7
* **Actualización Remota con 1 Clic (Módulo 25) y Backup Automático en Telegram (Módulo 26):** Actualiza el panel sin perder usuarios ni licencias y envía respaldos automáticos a la nube.
* **Bots Oficiales de Venta y Revendedores (Telegram & WhatsApp):** Tienda automatizada con aprobación instantánea, **sistema de revendedores con saldo prepagado**, alertas automáticas de vencimiento en hora de República Dominicana (`America/Santo_Domingo`) y comando de actualización rápida integrado.

### 📊 Control de Ancho de Banda QoS, Auditoría y Exportación (Módulo 36 — v6.4)
* **Limitador de Ancho de Banda (`TC QoS`):** Control de velocidad máxima en `Mbps` para evitar saturación de red.
* **Programador de Mantenimiento Automático:** Reinicios programados de servicios o servidor completo en horario de República Dominicana.
* **Auditoría en Vivo de Conexiones:** Supervisión de sesiones activas, IPs conectadas e intentos bloqueados.
* **Exportación Completa en `.txt`:** Genera un reporte unificado con todos los puertos activos, cuentas y configuraciones de la VPS.

### 🎯 Limitador QoS Granular por IP y Servicio (v6.5)
* **Control Individual por IP de Equipo y Puerto:** Permite ver en tiempo real las IPs conectadas y aplicar un límite máximo de velocidad (`Mbps`) a un cliente o servicio específico sin afectar al resto del servidor.

### 🛡️ Control Parental Avanzado y Cortafuegos Personalizado (Módulo 37 — v6.6)
* **Filtro DNS Parental Estricto:** Bloqueo inmediato a nivel de red de contenido adulto (+18), sitios de apuestas y malware.
* **Control Individual de Redes Sociales:** Permite bloquear o desbloquear TikTok, YouTube, Instagram, Facebook, Roblox y Twitch con un toque.
* **Lista Negra Personalizada:** Bloqueo por dominios o palabras clave específicas definidas por el administrador.
* **Cortafuegos Inteligente y Anti-DDoS:** Gestión de IPs bloqueadas, apertura/cierre de puertos TCP/UDP (con blindaje permanente del puerto `22`) y protección contra ataques SYN-Flood.

### 🔐 Portal Cautivo Parental con Aviso y Contraseña (v7.0)
* **Aviso Web Interactivo y Desbloqueo con Clave:** Al activarse opcionalmente desde el Módulo `37`, redirige los sitios restringidos a una pantalla de advertencia donde el usuario puede ingresar la **Clave Parental** definida por el administrador para desbloquear el acceso temporalmente por 2 horas (desactivado por defecto).

### 🔒 Cadena Dedicada `VINCEL_PARENTAL` y Portal Web (`:8080` — v7.3)
* **Filtro SNI sin Impacto en Túneles (`BHTTP / SSH / Xray`):** Bloqueo opcional de contenido +18/XXX gestionado mediante una cadena aislada en el firewall (`VINCEL_PARENTAL`), desactivado por defecto para garantizar navegación libre a todos los clientes.
* **Portal Web Multihilo con Contraseña (`:8080`):** Interfaz web ligera con botones para **Activar Bloqueo** o **Desbloquear Acceso** al instante mediante clave personalizada, vaciando las reglas y la caché DNS en tiempo real.

### ☁️ Túneles Cloudflare CDN, Puertos Espejo y Gaming Boost (Módulo 38 — v7.6)
* **Túnel Cloudflare Gratuito Instantáneo (`TryCloudflare`):** Genera un subdominio HTTPS protegido por la red global de Cloudflare apuntando a cualquier servicio local sin abrir puertos externos.
* **Soporte Cloudflare Zero Trust Token:** Permite conectar dominios propios con certificado CDN automático.
* **Clonador de Puertos Espejo (`2052 / 2082 / 2086 / 2095`):** Redirige puertos compatibles con CDN hacia cualquier protocolo interno al instante.
* **Optimización Baja Latencia Gaming & VoIP:** Ajuste de buffers TCP/UDP del kernel para reducir el ping en juegos móviles y llamadas.
* **Túnel HTTPS Alternativo de Respaldo (`localhost.run`):** Generador instantáneo de subdominios públicos sin cuenta ni límites `429` para exponer servicios locales sin abrir puertos en el firewall externo.

### 🚀 Suite Comercial: QR Builder, Demos, Cluster Sync y Alertas (Módulo 39 — v7.7)
* **Generador de Enlaces VPN + Código QR:** Crea enlaces listos para importar (`VMess`, `VLESS`, `SSH`) con SNI personalizado y código QR en terminal.
* **Creador de Cuentas Demo con Auto-Eliminación:** Genera usuarios de prueba (`1h`, `6h` o `24h`) que se eliminan automáticamente al expirar.
* **Sincronizador Multi-Servidor (`Cluster Sync`):** Replica bases de datos de cuentas hacia servidores secundarios con un toque.
* **Monitor de Salud 24/7 en Telegram:** Envía alertas automáticas si la memoria RAM o el almacenamiento superan el 85%.

### 🛠️ Fábrica de Payloads, Cloudflare DDNS y System Doctor (Módulo 40 — v7.8)
* **Fábrica de Payloads Instantánea:** Genera encabezados listos para *WebSocket 101*, *BHTTP* y *SSL Front-Inject* con SNI personalizado.
* **Subdominios Cloudflare vía API (`DDNS`):** Crea o actualiza registros `A` en tu dominio Cloudflare apuntando a la VPS con un clic.
* **Gestor de Memoria Swap (2GB / 4GB):** Evita caídas por falta de RAM en servidores ligeros.
* **System Doctor:** Reparador automático de bloqueos `apt/dpkg`, permisos y limpieza de almacenamiento.

### 🔍 Buscador Inteligente de Herramientas (`[99]` — v7.9)
* **Búsqueda Instantánea por Palabra Clave:** Permite localizar cualquier módulo o protocolo de los 40 disponibles escribiendo palabras clave (`qr`, `cloudflare`, `puerto`, `udp`, `demo`, `swap`, etc.) y abrirlo directamente sin navegar por todo el menú.

### 🛡️ Auto-Diagnóstico, Reparación Inteligente y Centinela 24/7 (Módulo 41 — v9.1)
* **Diagnóstico y Auto-Reparación con 1 Clic:** Verifica la sintaxis de todos los scripts, permisos de ejecución, resolución DNS y estado de servicios críticos, restaurando cualquier caída al instante.
* **Centinela Automático en Segundo Plano:** Supervisa el servidor cada 10 minutos, repara fallos de forma autónoma y envía alertas inmediatas a **Telegram** con fecha y hora de República Dominicana (`America/Santo_Domingo`).

### 🌐 Enrutador WebSocket Multi-Path CDN (Módulo 42) y Escudo GeoIP (Módulo 43 — v9.2)
* **WebSocket Multi-Path (`Nginx` — Módulo 42):** Enruta múltiples protocolos (`VMess`, `VLESS`) bajo un único puerto compatible con Cloudflare (`/vmess`, `/vless`).
* **Control de Acceso GeoIP (`ipset` — Módulo 43):** Bloquea rangos masivos de escaneo internacional en el puerto SSH manteniendo libre el acceso de tus clientes.

### 📊 Tablero de Telemetría en Vivo, Reparación Universal `%` y Suite Completa (v9.2 — v10.4)
* **Cabecera en Vivo con Telemetría VPS y Estado de Protocolos (`v9.9 — v10.2`):** Muestra en tiempo real la IP pública, arquitectura (`arm64` / `amd64`), hora oficial de República Dominicana (`America/Santo_Domingo`), uso de RAM/CPU y el estado **`[ON]` / `[OFF]`** en dos columnas de todos los protocolos activos, junto con el **Interruptor Rápido en Vivo (`[ 9 ]`)**.
* **Reparación Universal con Barra de Progreso `%` y Binarios por Arquitectura (`Módulo 41` — v9.6 / v9.7):** Audita visualmente los **43 módulos**, funciones internas, dependencias y servicios, instalando automáticamente paquetes faltantes y sincronizando binarios (`cloudflared`, `xray`, `sing-box`) organizados por arquitectura (`binarios/arm64/` y `binarios/amd64/`).
* **Enrutador WebSocket Multi-Path (`Módulo 42`) y Escudo GeoIP (`Módulo 43`):** Permite compartir puertos CDN (`/vmess`, `/vless`) mediante Nginx y bloquear rangos masivos de escaneo externo en SSH sin afectar a los clientes locales.

### 📦 Gestor de Binarios y Dependencias por Arquitectura (Módulo 45 — v12.1)
* **Inventario Completo en Vivo:** Muestra todos los binarios (`Xray`, `Sing-Box`, `Cloudflared`, `DNSTT`, `BadVPN`) con su versión exacta y todas las dependencias del sistema instaladas.
* **Actualización Individual o Masiva (`arm64` / `amd64`):** Detecta automáticamente la arquitectura del VPS, actualiza los binarios uno por uno o todos a la vez con barra de progreso `%` y los sincroniza con `binarios/arm64/` y `binarios/amd64/` en GitHub.

### ⚙️ Auditoría de Arranque, Motor Único de Verdad y Gestor de Binarios (v11.5 — v12.3)
* **Auditoría Exhaustiva Pre-Arranque (`v11.6`):** Cada vez que ejecutas `vincel`, escanea en tiempo real con barra de progreso (`0% → 100%`) la sintaxis de todos los scripts, integridad de los **45 módulos**, dependencias Linux y binarios según la arquitectura (`arm64` / `amd64`), ofreciendo auto-reparación inmediata.
* **Motor Único de Verdad y Control Global/Individual (`[ 44 ]` — v11.7):** Verifica simultáneamente servicio `systemd`, proceso activo y puerto real (`ss -tulnp`), permitiendo encender (`ON`), apagar (`OFF`) o alternar uno por uno cada protocolo con barra de progreso en vivo.
* **Gestor Total de Binarios y Dependencias por Arquitectura (`Módulo 45` — v12.3):** Inventario completo de todos los binarios (`BHTTP/WS`, `UDP/BadVPN`, `ZIVPN`, `Xray`, `Sing-Box`, `Cloudflared`, `DNSTT`, `Hysteria2`, `NaiveProxy`, `ShadowTLS`, `WireGuard`, `WARP`), detector de nuevas versiones en tiempo real, instalador/eliminador individual o masivo y sincronización automática con `binarios/arm64/` y `binarios/amd64/` en GitHub.

### ☁️ Apertura Automática de Puertos en Oracle Cloud OCI (Módulo 46 — v12.4)
* **Configuración Asistida de API Key:** Genera automáticamente el par de llaves RSA en el VPS y conecta con la API oficial de Oracle Cloud Infrastructure (`oci`).
* **Apertura de Puertos con 1 Clic:** Localiza automáticamente la Security List de la VCN del servidor y abre todos los puertos (`1-65535 TCP/UDP`) o puertos individuales sin entrar al panel web de Oracle.

### 🛡️ Gestión Avanzada de Reglas en Oracle Cloud OCI (Módulo 46 — v12.5)
* **Limpieza Automática de Reglas Duplicadas:** Detecta y elimina con un toque (`[ D ]`) reglas repetidas en la Security List de Oracle Cloud para optimizar el límite de 50 reglas de entrada.
* **Edición Directa de Puertos y Protocolos:** Permite modificar puertos individuales, rangos (`min-max`) y protocolos (`TCP` / `UDP`) existentes directamente desde el panel sin abrir la consola web de OCI.

### 🚀 Suite de Protocolos Avanzados Anti-Bloqueo (Módulo 47 — v12.6)
* **Nuevos Núcleos Soportados (`arm64` / `amd64`):** Instalación automática en 1 clic de **TUIC v5 (QUIC BBR)**, **AnyTLS (Anti-DPI TLS 1.3)**, **Brook Protocol** y **Mieru (Multiplexor TCP/UDP)** con generación instantánea de enlaces de conexión.

### 🛡️ Escudo Sandbox Pre-Ejecución y Protección de Integridad (Módulo 48 — v13.6)
* **Auditoría Antes de Ejecutar:** Inspecciona cada comando antes de que tenga efecto, bloqueando comandos desconocidos o instrucciones que alteren archivos del núcleo, corten SSH, detengan los bots o rompan las reglas del firewall.
* **Snapshots Automáticos:** Crea puntos de restauración instantáneos antes de autorizar cambios válidos en el sistema.

### 🔐 Protocolos Avanzados Anti-Bloqueo y Escudo Sandbox Pre-Ejecución (v12.6 — v13.8)
* **Suite de Protocolos Avanzados (`Módulo 47` — v13.5):** Despliegue en 1 clic de **TUIC v5 (QUIC BBR)**, **Brook Protocol**, **AnyTLS (Anti-DPI TLS 1.3)** y **Mieru (Multiplexor TCP/UDP)** con gestor visual de cuentas (`QR`, `Editar`, `Regenerar Claves` y `Eliminar`) y auto-diagnóstico en vivo.
* **Escudo Sandbox Pre-Ejecución (`Módulo 48` — v13.7):** Audita cada comando antes de ejecutarse para bloquear instrucciones dañinas o desconocidas que puedan afectar los servicios del panel, con historial interactivo con filtros (`Todos`, `Bloqueados`, `Aprobados`) y restauración de **Snapshots** en 1 segundo.
* **Navegación Paginada Completa (`1–20` / `21–48` — v13.8):** Menú principal optimizado para pantallas móviles con auditoría de integridad en los **48 módulos** y buscador inteligente (`[ 99 ]`).

### 🏭 Fábrica Universal de Scripts Sin Límites (Módulo 49 — v14.1)
* **8 Arquitecturas Profesionales Listas para Crear:** Genera paneles CLI interactivos con banner y colores, instaladores multi-arquitectura (`arm64`/`amd64`) con barra `%`, bots de Telegram 24/7 con teclado de botones, APIs/webhooks, demonios `systemd`, dashboards web oscuros, monitores de auto-reparación o código libre sin límites.
* **Inyección de 7 Bloques Modulares + Publicación Directa:** Añade funciones probadas a cualquier script, empaquétalo en `.tar.gz`, instálalo como comando global del sistema o publícalo en GitHub con 1 toque.

### 🧠 Doctor IA de Diagnóstico Visual y Solución Inmediata (Módulo 50 — v15.0)
* **Diagnóstico por Captura de Pantalla (`Telegram / Local` + `OCR / Gemini Vision`):** Permite enviar una captura de pantalla de cualquier error del servidor o del panel para leer el fallo en pantalla, cruzarlo con los logs reales (`journalctl`) y entregar el comando exacto de reparación listo para aplicar con 1 toque (`[ A ]`).

### ⚡ Quantum Turbo BHTTP & SSH Sin Restricciones (Módulo 51 — v15.1)
* **Aceleración Extrema de Red y Túneles:** Activa **TCP BBR + Queue FQ**, expande los buffers del kernel hasta **64 MB**, elimina reglas de limitación QoS en la interfaz, optimiza `sshd_config` (`Zero-Lag`, `UseDNS no`, `Compression no`, `MaxStartups 1000`) y desbloquea hasta **1,048,576 sockets simultáneos** para BHTTP y SSH.
* **Historial Futurista de Telemetría:** Registra cada optimización con métricas antes/después, latencia en vivo y panel visual de historial.
* **Hyper-Velocity TX/RX 128 MB & Radar en Vivo (`Módulo 51` — v15.2):** Buffers TCP/UDP expandidos a **128 MB** con `Zero-Corking`, offloads NIC (`GRO/GSO/TSO`), `IPQoS lowdelay throughput` para SSH/BHTTP y **Radar en Vivo de Dispositivos Conectados** con desconexión instantánea por IP.

### 🤖 Arquitecto Supremo de Bots con Razonamiento IA Avanzado (Módulo 52 — v15.4)
* **Creación y Despliegue 24/7 en 1 Clic:** Genera bots independientes con razonamiento cognitivo profundo (`Gemini 2.5 Pro / Flash`), memoria de conversación por usuario, botones inline, tienda VIP y control administrativo remoto del VPS, ejecutándose como servicios `systemd` persistentes.

### 💬 Central Inteligente de WhatsApp 24/7 con Razonamiento IA (Módulo 53 — v15.6)
* **Vinculación Directa por Código QR en Terminal:** Conecta tu cuenta de WhatsApp mediante `@whiskeysockets/baileys`, con auto-respuesta inteligente con memoria por contacto, prefijo configurable y servicio `systemd` 24/7.

### 💬 Central Inteligente de WhatsApp 24/7 + Escudo de Privacidad y Memoria Persistente (Módulo 53 — v15.9)
* **Asistente Personal 24/7 con Memoria Permanente y Reconocimiento de Nombres:** Recuerda el historial de cada conversación, pregunta y guarda el nombre de cada contacto, retoma temas pendientes y se pausa individualmente si un usuario prefiere esperar respuesta directa.
* **Escudo de Privacidad y Controles Inteligentes:** Incluye gestor visual de números excluidos (agregar, editar o borrar todos a la vez), auto-pausa humana al responder manualmente, espera configurable de inactividad en línea (5 min), horario silencioso nocturno y modo Lista Blanca VIP.
* **Escudo Universal de Auto-Reparación (`vincel_shield.py`):** Resguarda e inspecciona automáticamente todos los módulos `.py` y `.sh` del sistema antes de cada ejecución.

### 🔐 Protección VIP + PIN SHA-256 en Actualizaciones OTA (Botón 25 — v16.0)
* **Doble Autenticación en Actualizaciones Remotas (`update_vip_guard.py`):** Exige clave de **Licencia VIP** y **PIN de Seguridad** verificados mediante hashes **SHA-256** antes de permitir ejecutar actualizaciones OTA desde el **Botón 25**, protegiendo la distribución oficial del panel sin exponer credenciales en el código.
* **Suite Completa de 53 Módulos Blindados:** Incluye **Quantum Turbo BHTTP/SSH (`51`)**, **Arquitecto Supremo de Bots IA + Visión Multimodal (`52`)**, **WhatsApp AI Hub con Memoria Persistente, Pausa Individual y Escudo de Privacidad (`53`)**, y el **Escudo Universal de Auto-Reparación (`vincel_shield.py`)**.

### 🎛️ Vincel Release Studio — Control Maestro de Funciones y Clientes (Módulo 54 — v16.1)
* **Compilación Selectiva de Funciones (`[✔]` / `[✘]`):** Permite al administrador elegir módulo por módulo qué herramientas estarán disponibles para los clientes que instalen o actualicen, removiendo y bloqueando automáticamente en el cliente cualquier función desmarcada.
* **Control de Cuentas & Clonación Limpia Blindada:** Interruptor **`SÍ / NO`** para incluir o excluir cuentas SSH/VPN existentes, más modo de clonación maestra limpia que despliega las 53 funciones completas con todas las protecciones activas (**Candado VIP + PIN SHA-256 [25]** y **Escudo Universal**) sin datos personales.

### 🚀 Instalador Dual Inteligente & Edición Maestra Protegida (v16.2)
* **Modo Dual al Ejecutar el Enlace (`install.sh`):**
  * **Opción 1 — Edición Clientes (Limpia y Blindada):** Instalación directa sin clave que despliega los 53 módulos completos con todas las protecciones activas (**Candado VIP + PIN SHA-256 en Botón [25]** y **Escudo Universal**), 100% libre de cuentas, bots o datos privados del administrador.
  * **Opción 2 — Edición Maestra Completa:** Protegida por **Clave Maestra verificada mediante hash SHA-256**, instala el entorno completo con todas las cuentas SSH/VPN sincronizadas, bots personalizados y configuraciones avanzadas.
* **Activación Independiente por Servidor:** Limpieza automática de caché de licencia local (`license.key`) durante la instalación para que cada servidor nuevo registre su propio serial e IP pública sin conflictos.

### 💎 Planes Licencia VIP (+15% + IP Única + OTA) & WhatsApp Turbo Citas (v16.3)
* **Catálogo Licencia VIP en Bot Tienda Telegram (`shop_bot.py`):** Incorpora suscripciones VIP con incremento exacto del **+15%** sobre cada plan base, generación automática de seriales exclusivos **`VINCEL-VIP-XXXXXX`** vinculados a la **IP única** del servidor del cliente y entrega automática del **PIN VIP** para desbloquear actualizaciones OTA desde el **Botón 25** (`update_vip_guard.py`).
* **Sincronización Dual Completa:** Tanto la **Edición Clientes (sin clave)** como la **Edición Maestra Completa (con clave SHA-256)** incluyen el verificador de Licencia VIP por IP y mantienen la limpieza automática de `license.key` local para activación independiente en cada VPS.
* **WhatsApp AI Hub Ultra-Rápido + Agendamiento de Citas:** Respuesta optimizada sin cortes (`4096` tokens), indicador continuo de `escribiendo...`, personalidad dominicana natural y registro automático de citas (`appointments.json`) con notificación inmediata al administrador.

### 💎 Planes Licencia VIP (+15% + IP Única + OTA) & Suite Completa (v16.4)
* **Catálogo Licencia VIP en Bot Tienda Telegram (`shop_bot.py`):** Suscripciones VIP con incremento exacto del **+15%** sobre cada plan base, generación automática de seriales exclusivos **`VINCEL-VIP-XXXXXX`** vinculados a la **IP única** del servidor del cliente y entrega automática del **PIN VIP** para desbloquear actualizaciones OTA desde el **Botón 25** (`update_vip_guard.py`).
* **Vincel Release Studio (`Módulo 54`) & Instalador Dual (`install.sh`):** Control granular módulo por módulo (`[✔]` / `[✘]`) para clientes, interruptor de sincronización de cuentas SSH/VPN, y selección al instalar entre **Edición Clientes Limpia (sin clave)** o **Edición Maestra Completa (protegida con clave SHA-256)**.
* **WhatsApp AI Hub Ultra-Rápido + Agendamiento de Citas (`Módulo 53`):** Respuestas completas sin cortes (`4096` tokens), indicador continuo de `escribiendo...`, memoria persistente por contacto, escudo de privacidad y registro automático de citas (`appointments.json`) con notificación inmediata al administrador.

### 🌌 Galactic Omega Nexus — Protocolos, Cuentas, Tareas y Bóveda Privada (Módulo 55 — v16.5)
* **Protocolos Avanzados & Puertos:** Hysteria2, Shadowsocks-2022, TUIC v5, Cloudflare Tunnel, UDP Custom y puertos SSH.
* **Gestor Universal de Cuentas & Tareas:** Listado de cuentas activas con cambio de usuario/clave y administrador de procesos para cerrar tareas una a una o todas a la vez.
* **Bóveda Privada con Recuperación por Preguntas y Correo:** Protección inicial por contraseña SHA-256, preguntas de seguridad, recuperación local o por email SMTP y editor global de textos/tildes en todo el panel.

### ⚡ Hyper-Speed Optimizer — Fluidez Extrema y Caché en RAM (Módulo 56 — v16.6)
* **Aceleración de Navegación (`/dev/shm` + Bytecode `.pyc`):** Caché inteligente en memoria RAM para verificación instantánea del menú y pre-compilación automática de los 56 módulos sin alterar ninguna función.
* **Limpieza Profunda & Tuning TCP/SSH:** Liberación de caché del kernel, compactación de logs y activación de `TCPNoDelay` para máxima velocidad de respuesta en terminal.

### ⏪ Máquina del Tiempo & Reversión Total de Cambios Profundos (Módulo 56 — v16.6)
* **Instantáneas Automáticas Pre-Optimización (`Snapshots`):** Crea respaldos completos del núcleo (`/usr/local/bin/vincel`), módulos (`/etc/thevincel/`) y parámetros de red/SSH (`/etc/ssh/sshd_config`, `/etc/sysctl.conf`) antes de aplicar cualquier optimización profunda.
* **Reversión Exacta en 1 Toque (`Rollback`):** Permite deshacer cualquier cambio profundo y devolver el servidor y el panel exactamente a su estado anterior, sincronizando automáticamente el **Escudo Universal (`vincel_shield.py`)**.

### 🚑 Vincel Rescue Engine — Mini-Script Independiente de Rescate (`vincel-rescue`)
* **Ejecución Autónoma Sin Depender del Panel:** Accesible en cualquier momento escribiendo `vincel-rescue` (o `rescue`) en la terminal incluso si el panel principal no logra iniciar.
* **Restauración Unificada (Botón 56 + Botón 22):** Permite revertir instantáneas profundas de la **Máquina del Tiempo (Botón 56)**, restaurar o crear respaldos del **Hub Local (Botón 22)** y ejecutar reparación inmediata del **Escudo Universal**.

### 🚑 Vincel Rescue Engine — Mini-Script Independiente de Rescate (`vincel-rescue` — v16.7)
* **Consola Autónoma de Emergencia:** Ejecutable en cualquier momento mediante `vincel-rescue` (o `rescue`) o directo desde GitHub (`rescue.sh`) incluso si el panel principal no logra iniciar.
* **Restauración Unificada (Botón 56 + Botón 22):** Permite revertir instantáneas profundas de la **Máquina del Tiempo (Botón 56)**, restaurar o crear respaldos del **Hub Local (Botón 22)** y ejecutar reparación inmediata del **Escudo Universal** y puerto SSH.
* **Verificación Oficial de Licencia en Rescate (`vincel-rescue`):** Valida el serial, fecha de expiración e IP autorizada contra el servidor oficial antes de permitir restaurar instantáneas o respaldos.
* **Doble Capa de Seguridad en Rescate (`vincel-rescue`):** Además de la licencia oficial, solicita configurar una **Clave Privada (SHA-256)** y **2 Preguntas de Seguridad** en el primer inicio, integrando opciones para cambiar la clave o recuperarla mediante preguntas de seguridad.
* **Opción 3 — Vincel Rescue Engine en `install.sh` (`v16.7`):** Permite instalar y ejecutar directamente la consola independiente de rescate (`vincel-rescue`) desde el menú oficial de instalación con validación de licencia.

### 📊 Barra de Progreso en Tiempo Real (1% → 100%) en `install.sh` (`v16.8`)
* **Progreso Exacto Archivo por Archivo:** Muestra una barra visual dinámica desde el `1%` hasta el `100%` indicando la etapa activa (`PREPARANDO`, `DESCARGANDO`, `EXTRAYENDO`, `INSTALANDO X/Y`, `CONFIGURANDO`, `COMPLETADO`) y el nombre exacto de cada archivo instalado.

### 🩺 Button Doctor Pro [57] & Release Studio Reparado [54] (v17.1)
* **Diagnóstico y Auto-Reparación Total de Botones (`button_doctor_v171.py`):** Audita los 57 módulos del panel, detecta enlaces rotos, permisos perdidos o errores de sintaxis Bash/Python mostrando la causa exacta y los repara automáticamente en 1 toque.
* **Sincronización en Ambas Ediciones:** Tanto la **Edición Clientes (sin clave)** como la **Edición Maestra Completa (con clave)** incluyen los 57 botones funcionales y el sistema de diagnóstico.
* **Puertos SSH de Respaldo Simultáneos en `vincel-rescue` (`22`, `586` y `2222`):** Configura múltiples puertos SSH activos a la vez en el servidor y abre sus reglas de entrada automáticamente tanto en el firewall local como en **Oracle Cloud (OCI)**.

### 🛡️ Arquitectura SSH Multi-Puerto Simultánea (22, 586 y 2200) & Oracle Cloud OCI (v17.2)
* **Acceso SSH Redundante Anti-Bloqueos:** Configura tres puertos SSH activos simultáneamente (`22`, `586` y `2200`) en `/etc/ssh/sshd_config` y firewall local (`iptables`/`ufw`), manteniendo el puerto `2222` libre como trampa honeypot contra escaneos.
* **Integración Automática con Oracle Cloud (OCI SDK) & `vincel-rescue`:** Abre las reglas de entrada TCP directamente en las **Security Lists** de Oracle Cloud desde la consola independiente de rescate (`vincel-rescue`, Opción `[7]`) y desde la reparación de emergencia.

### 🤖 Centinela Omega Self-Healing Engine & Auditoría Automática (v17.3)
* **Auto-Reparación Autónoma cada 2 Minutos (`vincel-centinela.timer`):** Supervisa en segundo plano la salud de `sshd_config`, puertos SSH (`22`, `586`, `2200`), reglas de `iptables`, baneos accidentales en Fail2Ban, sintaxis del binario principal y uso crítico de memoria RAM.
* **Historial de Fallas Corregidas (`centinela-log`) & Alertas Limpias en Telegram:** Registra cronológicamente cada reparación ejecutada (`/var/log/vincel_centinela_fixes.log`) y envía reportes detallados a Telegram sin caracteres residuales.
* **Centro Universal de Copias en Rescate (`vincel-rescue` — Botón 22 Completo):** Gestión completa de las 5 ranuras (`Copia_1` a `Copia_5`) en formatos `.tar.gz`, `.zip` y `.7z`, con creación, restauración en VPS, exportación a `/tmp`, eliminación y envío directo a **Telegram**.

### 📦 Centro Universal de Copias Dual (Ligera / Completa) en `vincel-rescue` (v17.4)
* **Elección Flexible de Respaldo (`Copia_1` a `Copia_5`):** Permite elegir entre **Copia Ligera (`~1.6 MB`)** o **Copia Completa (`~33 MB` comprimida con Gzip)** en formatos `.tar.gz`, `.zip` y `.7z`, aptas para envío directo a **Telegram (`< 50 MB`)**.
* **Auto-Recuperación de Dependencias (`npm install`):** Al restaurar una copia ligera en cualquier servidor, `vincel-rescue` reinstala automáticamente `node_modules` del bot de WhatsApp si es necesario.
* **Migración Directa VPS a VPS en 1 Toque (`vincel-rescue` — Opción `[6]`):** Transfiere y despliega automáticamente cualquier copia de seguridad (`Copia_1` a `Copia_5`), cuentas SSH/VPN, bots y servicios hacia un servidor remoto nuevo mediante SSH/SCP.

### 🚀 Migración Directa VPS-a-VPS en 1 Toque & Suite Completa de Rescate (v17.5)
* **Migración Automática Servidor a Servidor (`vincel-rescue` — Opción `[6]`):** Transfiere vía SSH/SCP cualquier ranura (`Copia_1` a `Copia_5`) junto con `vincel-rescue`, despliega todos los módulos, bases de datos, bots, cuentas SSH/VPN (`UID >= 1001`) y habilita automáticamente los servicios `systemd` en el VPS destino.
* **Respaldo Dual & Envío Directo a Telegram:** Elección entre **Copia Ligera (`~1.6 MB`)** o **Copia Completa (`~33 MB`)** en formatos `.tar.gz`, `.zip` y `.7z` con envío directo a Telegram (`--max-time 120`) y auto-reinstalación de dependencias Node.js al restaurar.

### 🌐 Migración Directa VPS-a-VPS (Contraseña / Llave SSH) & Ecosistema Completo (v17.6)
* **Autenticación Dual en Migración Directa (`vincel-rescue` — Opción `[6]`):** Permite migrar copias completas (`Copia_1` a `Copia_5`) hacia cualquier servidor remoto autenticándose tanto por **contraseña SSH** como mediante **archivo de llave privada (`.pem` / `.key`)**, desplegando módulos, bases de datos, cuentas y servicios `systemd` con elevación automática `sudo`.
* **Suite Unificada Sincronizada:** Incluye **Button Doctor Pro `[57]`**, **Hyper-Speed Optimizer + Máquina del Tiempo `[56]`**, **Galactic Omega Nexus + Bóveda Privada `[55]`**, **Centinela Omega Self-Healing** y **SSH Multi-Puerto (`22`, `586`, `2200`)** en ambas ediciones de instalación.

### 🛡️ Centinela Omega 1-Minuto & Simulador en Vivo (`centinela-test` — v17.7)
* **Vigilancia Autónoma cada 60 Segundos (`vincel-centinela.timer` + Cron):** Escanea cada minuto `Fail2Ban`, `/etc/hosts.deny`, reglas `DROP`/`REJECT` en `iptables`, sintaxis de `sshd_config` y estado de los puertos SSH (`22`, `586`, `2200`), poniendo en lista blanca incondicional las IPs legítimas del propietario.
* **Simulador de Bloqueos (`centinela-test`) & Auditoría (`centinela-log`):** Permite probar en vivo la auto-reparación de bloqueos de red/firewall y envía reportes detallados por Telegram con hora de República Dominicana.

### 🚀 Migración Directa VPS-a-VPS PTY Nativa & Auto-Limpieza de Licencia IP (v17.8)
* **Motor SSH/SCP Nativo en Python (`pty`) & Despliegue `sudo` Limpio:** Migra copias completas (`Copia_1` a `Copia_5`) a cualquier servidor remoto usando usuario `root` o `ubuntu` (por contraseña o llave privada `.pem`/`.key`) sin depender de paquetes externos y con barra de progreso en vivo (`1% → 100%`).
* **Cambio de IP sin Conflictos de Licencia:** Al desplegar una copia migrada en un VPS destino, limpia automáticamente `license.key` y `lic_info.cache` vinculados a la IP anterior para activar la nueva licencia de inmediato.

### ☁️ Consola Serie / Web de Oracle Cloud Integrada (`Botón 58` & `vincel-rescue [8]` — v17.9)
* **Conexión Directa a Consola de Emergencia OCI (`oci_console_v179.py`):** Crea y conecta automáticamente una sesión SSH Serial Console de Oracle Cloud desde la misma terminal (sin abrir navegador) y muestra el enlace directo a la instancia en OCI.

### 🤖 Centinela Omega Control Remoto Dual (Telegram + WhatsApp) & Suite Completa (v18.0)
* **Control Remoto Interactivo por Telegram & WhatsApp (`centinela_tg_bot_v180.py` + `wa_centinela_bridge.py`):** Permite desbanear IPs en Fail2Ban/`hosts.deny`/`iptables`, abrir puertos SSH (`22`, `586`, `2200`) o puertos personalizados (`TCP`/`UDP`) simultáneamente en el firewall local y **Oracle Cloud (OCI)**, auditar todos los puertos abiertos con sus servicios activos, ejecutar comandos de emergencia (`/cmd`) y recibir alertas automáticas duales.
* **Optimización de Memoria SWAP (2 GB) & Consola Serie OCI (`Botón 58` / `vincel-rescue [8]`):** Configura memoria SWAP persistente (`vm.swappiness=10`) y conexión directa a la consola serie de Oracle Cloud con envío de credenciales a Telegram.

### 💬 Puente Bidireccional Multimedia & Presencia en Vivo (`WhatsApp ⇄ Telegram` — v18.1)
* **Espejo Instantáneo de Mensajes & Presencia (`wa_to_tg_mirror.py` + `presence.update`):** Reenvía al segundo cada mensaje entrante de WhatsApp a Telegram e informa en tiempo real cuando un contacto se conecta (**En línea**), **Escribe** o **Graba una nota de voz**.
* **Respuesta Directa Multimedia (`Reply` & `/wa` en `400 ms`):** Permite responder desde Telegram deslizando cualquier mensaje (con texto, fotos, videos HD, música, notas de voz PTT, stickers o documentos) y entregarlo directamente en el WhatsApp del contacto sin conflictos de `getUpdates`.

### 🔄 Presencia Simétrica & Confirmación de Lectura (`Telegram ➔ WhatsApp` — v18.2)
* **Estado en Vivo hacia WhatsApp (`composing` / `recording`):** Al responder desde Telegram con texto o multimedia, muestra automáticamente *Escribiendo...* o *Grabando audio...* en el chat de WhatsApp del destinatario antes de entregar el mensaje.
* **Confirmación de Entrega y Lectura (`messages.update`):** Notifica en Telegram cuando el contacto en WhatsApp recibe (`✔✔ Entregado`) y abre (`🔵✔✔ Leído`) tu respuesta.

### 🚀 Suite Completa de Comunicación Bidireccional & Control Remoto (`v18.3`)
* **Puente Bidireccional Multimedia en Vivo (`WhatsApp ⇄ Telegram`):** Reenvía al instante texto, fotos, videos HD, música, notas de voz PTT, stickers y documentos entre WhatsApp y Telegram, permitiendo responder deslizando (`Reply`) cualquier mensaje o usando `/wa <número> <texto>`.
* **Presencia Simétrica & Confirmación de Lectura (`presence.update` + `messages.update`):** Notifica en Telegram cuando un contacto está *En línea*, *Escribiendo* o *Grabando nota de voz*, simula *Escribiendo... / Grabando...* en WhatsApp al responder desde Telegram y confirma entrega (`✔✔`) y lectura (`🔵✔✔`).
* **Alertas de Llamadas y Videollamadas Entrantes (`sock.ev.on('call')`):** Avisa al segundo en Telegram cuando entra una llamada de voz o videollamada por WhatsApp con enlace directo `wa.me` para devolverla.
* **Centinela Omega Control Remoto Dual (Telegram + WhatsApp) & Consola OCI:** Desbaneo de IPs, apertura de puertos custom (`TCP`/`UDP`) local y en Oracle Cloud (OCI), auditoría de puertos/servicios, memoria `SWAP 2 GB` (`swappiness=10`) y rescate serie OCI (`Botón 58`).

### 🛡️ Centinela Omega v18.4 — Panel Personalizable, Lista Anti-Falsos Positivos & Puente Directo (`WhatsApp ⇄ Telegram`)
* **Lista de Protección Anti-Falsos Positivos (`Botón 41`):** Verificación real por sockets (`ss -tln`) que elimina falsos avisos de *Configuración SSH reparada* o *Firewall reabierto*, filtra cadenas normales de Docker/OCI/UFW, incluye **Whitelist de IPs**, **Enfriamiento Anti-Spam** (`5/15/30/60 min`), selector de intervalo (`1/3/5/10/15 min`) y canal de alertas (`Telegram + WhatsApp`, `Solo Telegram`, `Solo WhatsApp` o `Silencioso`).
* **Puente Bidireccional Directo sin Comandos (`WhatsApp ⇄ Telegram`):** Envía mensajes o multimedia desde Telegram escribiendo directamente `<número> <mensaje>` (autocompleta prefijos RD `809/829/849`), deslizando (`Reply`) cualquier mensaje o enviando notas de voz, fotos, videos HD, música, stickers y documentos directo al chat activo.
* **Presencia Simétrica, Lectura & Llamadas en Vivo:** Notifica *En línea*, *Escribiendo*, *Grabando nota de voz*, confirmaciones `✔✔ Entregado` / `🔵✔✔ Leído` y alertas instantáneas de llamadas y videollamadas entrantes con enlace directo `wa.me`.
* **Control Remoto Dual & Rescate OCI:** Apertura de puertos custom (`TCP`/`UDP`) local y en Oracle Cloud (OCI), memoria `SWAP 2 GB` (`swappiness=10`) y consola serie OCI (`Botón 58`).

### 🔑 Suite Completa v18.5 — Inyector Claves SSH OCI (Botón 59), Centinela Anti-Falsos Positivos (Botón 41) & Puente Directo (`WhatsApp ⇄ Telegram`)
* **Inyector de Claves SSH Oracle Cloud (`Botón 59`):** Permite inyectar llaves públicas SSH en instancias OCI activas vía IP/SSH directo, actualizar `metadata` (`ssh_authorized_keys`) y `user_data` (Cloud-Init) vía OCI API sin clave previa, crear conexiones de Consola Serie OCI y generar pares `Ed25519` / `RSA 4096` enviando la llave privada `.key` directo a Telegram.
* **Centinela Omega Personalizable & Lista Anti-Falsos Positivos (`Botón 41`):** Verificación real por sockets (`ss -tln`) que elimina falsos avisos de *Configuración SSH reparada* o *Firewall reabierto*, filtra cadenas normales de Docker/OCI/UFW, incluye **Whitelist de IPs**, **Enfriamiento Anti-Spam** (`5/15/30/60 min`), selector de intervalo (`1/3/5/10/15 min`) y selector de canal (`Telegram + WhatsApp`, `Solo Telegram`, `Solo WhatsApp` o `Silencioso`).
* **Puente Bidireccional Directo sin Comandos (`WhatsApp ⇄ Telegram`):** Envía mensajes o multimedia desde Telegram escribiendo directamente `<número> <mensaje>` (autocompleta prefijos RD `809/829/849`), deslizando (`Reply`) cualquier mensaje o enviando notas de voz, fotos, videos HD, música, stickers y documentos.
* **Presencia Simétrica, Lectura & Llamadas en Vivo:** Notifica *En línea*, *Escribiendo*, *Grabando nota de voz*, confirmaciones `✔✔ Entregado` / `🔵✔✔ Leído` y alertas instantáneas de llamadas y videollamadas entrantes con enlace directo `wa.me`.

## 📸 Capturas Oficiales & Novedades v18.6

### 1. Menú Principal Suite Galáctica (60 Módulos Integrados)
![Menú Principal v18.6](assets/menu_principal_v186.png)

### 2. Bot Studio Pro (`Botón 60`) — Fábrica Universal de Bots (FB / IG / WA / TG / X / Messenger)
![Bot Studio Pro](assets/bot_studio_btn60.png)
* Crea, edita y despliega bots profesionales 24/7 para **Telegram, WhatsApp, Facebook Messenger, Instagram DM, X (Twitter) y Omnicanal Híbrido** sin tocar código, con editor visual de palabras clave, mensajes de bienvenida, webhooks y plantillas listas.

### 3. Inyector de Claves SSH Oracle Cloud (`Botón 59`)
![Inyector Claves SSH OCI](assets/oci_ssh_keys_btn59.png)
* Inyecta llaves públicas SSH en instancias OCI activas vía IP/SSH directo, actualiza `metadata` y `user_data` (Cloud-Init) vía OCI API sin clave previa, crea conexiones de Consola Serie OCI y genera pares `Ed25519` / `RSA 4096` enviando la llave privada `.key` a Telegram.

### 4. Centinela Omega v18.4 (`Botón 41`) — Panel Personalizable & Lista Anti-Falsos Positivos
![Centinela Omega v18.4](assets/centinela_v184.png)
* Verificación real por sockets (`ss -tln`) con **0 Falsos Positivos**, Whitelist de IPs, Enfriamiento Anti-Spam, selector de intervalo y canal de alertas.

### 5. Puente Bidireccional Directo `WhatsApp ⇄ Telegram` + Presencia & Llamadas
![Puente WhatsApp Telegram](assets/puente_wa_tg.png)
* Envío directo sin `/wa` (`<número> <mensaje>`), respuestas `Reply` multimedia, presencia simétrica (*En línea / Escribiendo / Grabando*), confirmaciones `✔✔ / 🔵✔✔` y alertas de llamadas entrantes.

### 6. Catálogo Completo del Panel (Módulos 1 al 58)
#### Página 1: Protocolos y Túneles (`Botones 1 - 20`)
![Página 1 Módulos 1-20](assets/menu_pagina1_1_20.png)

#### Página 2: Seguridad, Firewall, Cloudflare y Backups (`Botones 21 - 40`)
![Página 2 Módulos 21-40](assets/menu_pagina2_21_40.png)

#### Página 3: Suite Galáctica, IA y Rescate Oracle Cloud (`Botones 42 - 58`)
![Página 3 Módulos 42-58](assets/menu_pagina3_42_58.png)

### 7. Herramientas Avanzadas de Administración & Rescate (`Botones 54 - 58` + `vincel-rescue`)
#### Release Studio Pro (`Botón 54`)
![Release Studio Pro](assets/release_studio_btn54.png)

#### Galactic Omega Nexus (`Botón 55`)
![Galactic Omega Nexus](assets/galactic_nexus_btn55.png)

#### Hyper-Speed Optimizer & SWAP 2GB (`Botón 56`)
![Hyper-Speed Optimizer](assets/hyperspeed_btn56.png)

#### Button Doctor Pro (`Botón 57`)
![Button Doctor Pro](assets/button_doctor_btn57.png)

#### Sistema de Rescate 5 Ranuras (`vincel-rescue`) & Consola Serie OCI (`Botón 58`)
![Sistema Rescate 5 Ranuras](assets/rescue_system_5slots.png)

## 🚀 Actualización Oficial v18.7 — Buzón Persistente FIFO, Agenda de Contactos & Notas de Voz Opus
* **Buzón Persistente FIFO (`/var/spool/vincel_wa_outbox/`):** Arquitectura de cola atómica individual 1-a-1 entre Telegram y WhatsApp que garantiza **0 pérdida de mensajes** incluso durante reconexiones de red o envíos múltiples en ráfaga.
* **Agenda de Contactos Guardados de WhatsApp (`/contactos`):** Panel táctil con botones para fijar chat activo, auto-guardado de nombres reales, comandos rápidos `@Nombre mensaje`, `Nombre: mensaje` y `/guardar Nombre Número`.
* **Notas de Voz Nativas en OGG Opus (`ffmpeg 48kHz mono`):** Conversión automática en tiempo real de notas de voz de Telegram a formato Opus OGG nativo (`ptt: true`) con entrega (`✔✔`) y lectura (`🔵✔✔`) verificadas.
* **Persistencia de Órdenes (`PersistDict`) & Aislamiento de Servicios:** Órdenes de compra/licencias guardadas en disco sin pérdida ante reinicios y separación total de procesos (`Licencias`, `Store`, `Centinela` y `WhatsApp`).

## 🛡️ Actualización Oficial v18.8 — Tienda Autónoma, Aislamiento Total & Cola FIFO Blindada
* **The Vincel Store (`shop_bot.py`) 100% Autónoma & Persistente (`PersistDict`):** Aprobación y rechazo instantáneo de órdenes (`✅ Aprobar` / `❌ Rechazar`) con persistencia en disco y auto-recuperación desde el comprobante, completamente desacoplada de otros bots.
* **Arquitectura Multi-Servicio Aislada (`Cero Conflictos 409`):** Procesos independientes para **The Vincel Store**, **The Vincel Licencias**, **Centinela Omega** (`0 Falsos Positivos`) y **WhatsApp Bridge** para que ningún cambio afecte a los demás servicios.
* **Buzón Persistente FIFO (`/var/spool/vincel_wa_outbox/`) & Notas de Voz OGG Opus (`48kHz`):** Entrega garantizada 1-a-1 sin pérdida de mensajes, agenda de contactos guardados (`/contactos`) y notas de voz convertidas en tiempo real con `ffmpeg`.

---

## 🚀 Novedades Oficiales (v18.7 — v19.0)

### 🔬 8. Omni-Tester & Script Studio Pro (`Botón 61`) — Auditoría Quirúrgica & Laboratorio de Scripts
![Omni-Tester & Script Studio Pro](assets/omni_tester_btn61.png)
* **Auditoría Módulo por Módulo (`Botones 1 al 60`):** Verifica sintaxis (`py_compile`, `bash -n`, `node --check`), librerías (`import`), binarios del sistema y permisos (`+x`) uno por uno con **reparación quirúrgica inmediata o diferida** sin tocar servicios activos.
* **Laboratorio Universal de Scripts:** Carga cualquier script externo (ruta local, URL o código pegado en cualquier formato `.py`, `.sh`, `.js`, etc.), ejecútalo en **Sandbox aislado** y **agrega o elimina funciones específicas por nombre** sin dañar el resto del archivo, con 4 temas visuales personalizables.

### 📱 9. Suite Aislada `v18.9` — Agenda de Contactos WA, Notas de Voz OGG Opus & Tienda Autónoma
![Suite Aislada v18.9](assets/contacts_and_store_v189.png)
* **Buzón Persistente FIFO (`/var/spool/vincel_wa_outbox/`):** Arquitectura de cola atómica individual 1-a-1 entre Telegram y WhatsApp que garantiza **0 pérdida de mensajes** incluso durante reconexiones de red o envíos en ráfaga.
* **Agenda Táctil de Contactos WhatsApp (`/contactos`):** Fija chats activos en 1 toque, auto-guarda nombres reales y envía mensajes directos con `@Nombre mensaje` o `/guardar Nombre Número`.
* **Notas de Voz Nativas en OGG Opus (`ffmpeg 48kHz mono`):** Conversión en tiempo real desde Telegram con reproducción nativa (`ptt: true`), entrega (`✔✔`) y lectura (`🔵✔✔`) verificadas.
* **The Vincel Store Autónoma (`PersistDict` & `PersistStateDict`):** Persistencia total de órdenes y estados de clientes en disco con auto-recuperación ante reinicios.

### 🔐 10. Arquitectura de Seguridad Criptográfica Comercial (`v19.0` — Puerto `9450`)
![Blindaje Criptográfico v19.0](assets/crypto_shield_v190.png)
* **Validación Remota Firmada (`HMAC-SHA256` + `Nonce` + `Timestamp`):** Cada arranque verifica la licencia contra el servidor maestro (`vincel-lic-guard.service` en puerto `9450 TCP`) mediante firma criptográfica con expiración de 60 segundos, bloqueando simulaciones locales (`127.0.0.1` / `hosts`).
* **Bloqueo Estricto `1 Licencia = 1 IP + 1 HWID` (`/etc/machine-id`):** Impide clonar o compartir licencias entre múltiples servidores y envía alertas instantáneas a Telegram con la IP y huella de hardware si se detecta un intento no autorizado.
* **Núcleo Cliente en Bytecode (`marshal` + `zlib`) & Activación Interactiva:** Las ediciones de distribución cliente (`vincel_core.tar.gz`) ejecutan el verificador compilado sin exponer llaves maestras ni el servidor validador.

### ✅ Verificación en Producción (`v19.0` — Puerto `9450 TCP` en Oracle Cloud)
* **Activación Interactiva en Clientes (`vincel`):** Si un VPS cliente no tiene licencia o ingresó una clave vencida, el núcleo compilado en Bytecode (`marshal` + `zlib`) solicita la licencia oficial directamente en pantalla, la almacena en `/etc/thevincel/license.key` y valida la respuesta firmada (`HMAC-SHA256` + `IP` + `HWID`) en tiempo real contra el servidor maestro.
* **Escaneo Universal de Licencias Emitidas:** Sincronización automática con todas las bases de datos y archivos JSON generados tanto por **The Vincel Store** (`shop_bot.py`) como por **The Vincel Licencias** (`tg_lic_bot.py`).

### 💎 Actualización Oficial `v19.1` — OTA VIP Criptográfica (`Botón 25`) & Activación Unificada
* **Actualización VIP OTA (`Botón 25`) Conectada al Guard `9450`:** Valida seriales VIP en tiempo real mediante firma criptográfica `HMAC-SHA256` + `IP` + `HWID` antes de descargar las mejoras OTA desde GitHub.
* **Activación Unificada (`check_lic.sh` + Stub Bytecode):** Solicita la licencia oficial directamente en pantalla si no existe, guarda el estado formateado en `/etc/thevincel/lic_info.cache` con fecha exacta de vencimiento y abre el panel sin pantallas duplicadas.

### 🏆 Certificación Multi-Arquitectura & Producción Comercial (`v19.1`)
* **Compatibilidad Total `amd64` (x86_64) & `arm64` (Oracle Ampere):** Despliegue limpio en 1 solo comando desde GitHub con activación remota instantánea al primer intento.
* **Telemetría de Licencia Activa en Tiempo Real:** Muestra Serial Activo, Estado Verificado, Plan VIP, Fecha Exacta de Vencimiento (`DD/MM/AAAA HH:MM` + días restantes) e IP Pública Autorizada vinculada al servidor.
* **Actualización VIP OTA (`Botón 25`) + Guard Criptográfico (`9450`):** Verificación asimétrica `HMAC-SHA256` + `Nonce` + `HWID` en cada arranque y actualización OTA sin cortes de servicio.

### 🤖 BotFather & Gestor de Tokens Telegram (`Botón 62`)
* **Creación y Renovación Directa desde Terminal:** Asistente integrado para crear nuevos bots en `@BotFather`, verificar tokens en vivo (`getMe`) y asignarlos en 1 clic a **The Vincel Store**, **The Vincel Licencias** o **Puente WhatsApp ⇄ Telegram**.
* **Protección Anti-Conflicto (`HTTP 409`) + Aprobación Instantánea:** Limpieza automática de procesos duplicados y sincronización en tiempo real entre la tienda oficial y el **Servidor Guard Criptográfico (`9450`)**.
---

## 🆕 Novedades v19.2 — Tienda Automatizada, Auto-Validador Blockchain & Gestor BotFather

### 🤖 BotFather & Gestor de Tokens Telegram (`Botón 62`)
* **Creación Automática de Bots desde Terminal:** Conecta directamente con `@BotFather` (IPv4) para crear nuevos bots, verificar tokens en vivo (`getMe`) y asignarlos en 1 clic sin salir del panel.
* **Protección Anti-Conflicto (`HTTP 409`):** Detiene procesos duplicados de forma aislada y reinicia únicamente el servicio elegido (`vincel-shopbot`, `vincel-tgbot` o `vincel-wabot`).

![BotFather & Gestor de Tokens Telegram](screenshots/boton_62_botfather.png)

### 💳 Gestor de Métodos de Pago & Auto-Validador Blockchain (`Botón 63`)
* **Multi-Pasarela Dinámica:** Configura en tiempo real **Binance Pay ID**, **USDT (TRC20 / BEP20)**, **Transferencia Bancaria** con conversión automática a moneda local (`RD$`) y **PayPal**.
* **Auto-Aprobación Blockchain (USDT TRC20):** Valida hashes `TxID` (64 caracteres) en vivo contra **TronScan**, bloquea hashes reutilizados y entrega la licencia al instante con registro en **Guard `9450`**.

![Gestor de Métodos de Pago & Auto-Validador](screenshots/boton_63_pagos_autovalidador.png)

![The Vincel Store Oficial](screenshots/store_oficial_metodos_pago.png)

### ⚡ Actualizaciones Finales v19.2 — Store Oficial, Plan 1 Día & DNS Blindado
* **Catálogo Comercial Ampliado (`@vincel_store_oficial_bot`):** Nuevo **Plan 1 Día de Prueba (`$2 USD`)** integrado junto a los planes VIP (+OTA) y Estándar, con botón directo en Telegram.
* **Pasarelas Oficiales & Auto-Validador:** Cobros dinámicos en tiempo real (**Binance Pay ID**, **USDT TRC20/BEP20** con validación automática en **TronScan**, **Transferencia Bancaria** con conversión automática a **RD$** y **PayPal**).
* **Estabilidad de Red & Guard `9450`:** Respaldo DNS (`1.1.1.1` / `8.8.8.8`) para consultas instantáneas a Telegram/Blockchain y registro automático de cada licencia aprobada en el **Servidor Guard Criptográfico (`9450`)**.

### 🚀 Instalador Hyper-Turbo v19.2 & Ecosistema Comercial Completo
* **Instalador Hyper-Turbo v19.2 (`install.sh`):** Despliegue guiado con indicadores de progreso paso a paso (`[1/3]` Dependencias, `[2/3]` Descarga directa sin caché CDN, `[3/3]` Instalación de módulos) para **Edición Clientes**, **Edición Maestra** y **Vincel Rescue Engine**.
* **Tienda Oficial Automatizada (`@vincel_store_oficial_bot`):** Incluye **Plan 1 Día de Prueba (`$2 USD`)**, catálogo VIP (+OTA) y Estándar, botones `✅ Aprobar` / `❌ Rechazar` en milisegundos y registro directo en el **Servidor Guard Criptográfico (`9450`)**.
* **BotFather & Gestor de Tokens (`Botón 62`) + Pasarelas & Auto-Validador (`Botón 63`):** Creación de bots desde terminal con protección anti-`HTTP 409`, cobros dinámicos (**Binance Pay ID**, **USDT TRC20/BEP20** con validación automática en **TronScan**, **Transferencia Bancaria** con conversión a **RD$** y **PayPal**) y respaldo DNS (`1.1.1.1` / `8.8.8.8`).

### 🛡️ Administración Unificada de Licencias & Actualizador OTA Blindado (`v19.2`)
* **Renovación y Revocación en Vivo (`@vincel_store_oficial_bot`):** Nuevos botones administrativos **🔄 Renovar Licencia** (soporta minutos `30m`, horas `12h`, días `60d` o vitalicia `inf`) y **🚫 Revocar Licencia** con actualización simultánea en `licencias.txt`, `licenses_db.txt`, **Servidor Guard `9450`** y respaldo automático en **GitHub**.
* **Consulta Unificada Multi-Bot:** Tanto **`@vincel_store_oficial_bot`** como **`The Vincel Licencias`** consultan la misma base de datos en tiempo real mostrando estado, IP autorizada y tiempo exacto restante.
* **Actualizador VIP OTA (`Botón 25`) & Instalador (`install.sh`):** Validación directa contra **Guard `9450`** sin dependencias web externas y descarga sin caché CDN para instalaciones limpias en cualquier VPS nuevo.

### 🆘 Soporte Oficial Directo & Despliegue Multi-VPS (`v19.2`)
* **Centro de Soporte Integrado (`🆘 Soporte`):** Acceso directo desde **`@vincel_store_oficial_bot`** hacia el administrador oficial (**`@TheVincel`**), guía rápida de activación y consulta de tiempo restante en vivo.
* **Despliegue Limpio en Nuevos Servidores:** Tanto `vincel_core.tar.gz` (Edición Clientes) como `vincel_master_full.tar.gz` (Edición Maestra) incluyen los **63 módulos** listos para instalar con un solo comando sin errores de caché ni dependencias rotas.

### ✅ Estado Consolidado v19.2 — Listo para Nuevos Despliegues Multi-VPS
* **Tienda Oficial Completa (`@vincel_store_oficial_bot`):** Catálogo con **Plan 1 Día de Prueba (`$2 USD`)**, planes VIP (+OTA) y Estándar, botones administrativos **🔄 Renovar Licencia** y **🚫 Revocar Licencia** sincronizados con el **Guard `9450`**, consulta unificada multi-bot y **🆘 Soporte** directo con **`@TheVincel`**.
* **Auto-Validador Blockchain & Gestor BotFather (`Botones 62 y 63`):** Cobros dinámicos (**Binance Pay ID**, **USDT TRC20/BEP20** con validación automática en **TronScan**, **Transferencia Bancaria** con conversión a **RD$** y **PayPal**) más creación de bots desde terminal con protección anti-`HTTP 409`.
* **Instalador Hyper-Turbo (`install.sh`) & OTA (`Botón 25`):** Verificación directa contra **Guard `9450`** sin dependencias HTML externas y descarga sin caché CDN para instalar en cualquier VPS nuevo sin errores.

### ⚡ Despliegue Automático Node.js 20 + Baileys & Instalación Limpia (`Zero-State`)
* **Entorno WhatsApp Hub Preconfigurado (`install.sh` v19.2):** Detecta automáticamente la arquitectura del servidor (`x86_64` o `ARM64`), instala el binario oficial de **Node.js 20.18.1 LTS** y descarga las dependencias de **`@whiskeysockets/baileys`** sin depender de repositorios `apt` externos.
* **Edición Clientes 100% Desde Cero:** Al instalar la **Opción 1 (`Edición Clientes`)**, se purga automáticamente cualquier sesión previa, licencia temporal o dispositivo vinculado, dejando el **Botón `53`** listo para escanear un código QR nuevo al instante.

### 🧹 Opción `[ 4 ]` — Instalación `100% Clean Infalible` (Cero Ataduras)
* **Purga Total Previa (`Zero-Traces`):** Elimina cualquier servicio, bóveda, caché de licencia o sesión previa antes de instalar, evitando conflictos con instalaciones anteriores.
* **Activación Limpia Directa:** Permite registrar tu nueva clave `VINCEL-...` en limpio al finalizar el despliegue y deja **Node.js 20 + Baileys** listos desde cero.

### 🧠 Autonomous Boot Guard — Auto-Diagnóstico & Reparación Autónoma al Iniciar (`v19.2`)
* **Escaneo de Precisión (`0% → 100%`):** Al ejecutar `vincel`, audita en tiempo real permisos del sistema, resolución DNS, compilación de todos los módulos Python, entorno **Node.js 20 + Baileys**, servicios `systemd` y estado de licencia.
* **Auto-Reparación Sin Intervención:** Si detecta archivos vacíos o con errores de sintaxis, DNS caído, dependencias faltantes o servicios detenidos, los restaura automáticamente desde la **Bóveda Shield** y reinicia los procesos afectados antes de mostrar el panel.

### 🧠 Autonomous Boot Guard & Ecosistema Completo (`v19.2`)
* **Auto-Diagnóstico & Auto-Reparación al Iniciar (`vincel_doctor_boot.py`):** Barra de estado de precisión (`0% → 100%`) que audita permisos (`/tmp`), resolución DNS (`1.1.1.1`/`8.8.8.8`), compilación de todos los módulos Python, entorno **Node.js 20 + Baileys**, servicios `systemd` y estado de licencia, restaurando automáticamente cualquier archivo dañado desde la **Bóveda Shield** antes de abrir el panel.
* **Instalador Hyper-Turbo (`install.sh` — 4 Modos):** Incluye **Edición Clientes**, **Edición Maestra**, **Vincel Rescue Engine** y la nueva **Opción `[ 4 ]` `100% Clean Infalible` (Cero Ataduras)** con purga total previa (`Zero-Traces`), instalación automática de **Node.js 20.18.1 LTS** (`x64`/`ARM64`) + **Baileys** y sellado anti-manipulación `vincel_shield` fresco.
* **Tienda Oficial (`@vincel_store_oficial_bot`) & Soporte Directo (`@TheVincel`):** Catálogo con **Plan 1 Día de Prueba (`$2 USD`)**, botones administrativos **🔄 Renovar Licencia** y **🚫 Revocar Licencia** sincronizados con el **Guard `9450`**, consulta unificada multi-bot y **🆘 Soporte** directo.

### 🚀 Instalador Hyper-Turbo Anti-Bloqueo & Auto-Auditoría (`install.sh` v19.2)
* **4 Modos de Despliegue:** Incluye **Edición Clientes**, **Edición Maestra**, **Vincel Rescue Engine** y la nueva **Opción `[ 4 ]` `100% Clean Infalible` (Cero Ataduras)** con purga total previa (`Zero-Traces`) y registro limpio de serial.
* **Despliegue Ultra-Rápido Sin Bloqueos `apt`:** Detecta herramientas base existentes para evitar bloqueos `dpkg`, instala automáticamente el binario oficial de **Node.js 20.18.1 LTS** (`x64`/`ARM64`) + **`@whiskeysockets/baileys`** y muestra una barra de progreso en tiempo real (`0% → 100%`).
* **Auto-Auditoría Post-Instalación & Autonomous Boot Guard (`vincel_doctor_boot.py`):** Compila y verifica todos los módulos Python, DNS, servicios `systemd` y sella la bóveda anti-manipulación **`vincel_shield`** tanto al instalar como cada vez que inicias `vincel`.

### 🛡️ Botón `64` — Bot Sentinel IA & Auto-Reparación Infalible 24/7 (`v19.2`)
* **Guardián Permanente (`vincel-botsentinel.service`):** Bloquea secuestros de token (`HTTP 409`), purga webhooks fantasma y auto-repara cualquier fallo de botones desde la **Bóveda Shield** sin intervención manual.

### 🛡️ Ecosistema Blindado 64 Módulos & Bot Sentinel IA (`v19.2`)
* **Botón `64` — Bot Sentinel IA (`bot_sentinel_guard.py` + `vincel-botsentinel.service`):** Guardián permanente 24/7 que bloquea secuestros de token (`HTTP 409 Conflict`), purga webhooks fantasma, audita mediante AST y handlers todos los botones de la tienda (`Plan 1 Día`, `VIP`, `Estándar 30/90 Días`, `Panel Reseller`, `Renovar`, `Revocar`, `Soporte`) y auto-repara cualquier anomalía desde la **Bóveda Shield**.
* **Instalador Hyper-Turbo (`install.sh` — 4 Modos):** Incluye **Edición Clientes**, **Edición Maestra**, **Vincel Rescue Engine** y la **Opción `[ 4 ]` `100% Clean Infalible` (Cero Ataduras)** con purga total previa (`Zero-Traces`), instalación automática de **Node.js 20.18.1 LTS** (`x64`/`ARM64`) + **Baileys** y **Auto-Auditoría Post-Instalación**.

### 🎨 Botón `65` — Cyber-HUD Studio & Interfaz Ultra-Fluida (`v19.2 — 65 Módulos`)
* **Cyber Command Center (`banner_fn.sh` + `vincel_ui_turbo.py`):** Encabezado ejecutivo de renderizado instantáneo (`0.01s`) con caché inteligente de servicios e IP pública y barra **`⚡ TURBO HUD`** en tiempo real (`CPU │ RAM │ DISCO │ BOTS 24/7 │ UPTIME`).
* **Personalización en Vivo (`hud_studio.py` — Botón `65`):** Permite alternar entre **5 esquemas de color Cyber-Neon** (*Cyberpunk Neon*, *Matrix Hacker*, *Gold Imperial*, *Crimson Red*, *Ice Arctic*), **4 velocidades de animación** (`0.00s` Instantáneo hasta `0.12s` Cinemático), activar/ocultar métricas individuales y purgar la caché del banner en un clic.

### 📸 Galería Visual v19.2 — Nuevos Módulos (`Botón 64`, `Botón 65`, `TURBO HUD` e `Instalador 4 Modos`)

#### ⚡ Cyber Command Center & Barra `TURBO HUD` (`0.01s`)
![Cyber Command Center v19.2](assets/v192_cyber_hud_main.png)

#### 🎨 Botón `65` — `Cyber-HUD Studio` (Temas, Velocidad & Métricas en Vivo)
![Botón 65 Cyber-HUD Studio](assets/v192_btn65_hud_studio.png)

#### 🛡️ Botón `64` — `Bot Sentinel IA` (Guardián Inmortal de Botones 24/7)
![Botón 64 Bot Sentinel IA](assets/v192_btn64_bot_sentinel.png)

#### 🚀 Instalador Hyper-Turbo v19.2 (`Opción 4: 100% Clean Infalible` + Auto-Auditoría)
![Instalador Hyper-Turbo v19.2](assets/v192_installer_4modes.png)

### 💬 Puente Bidireccional Telegram ↔ WhatsApp + Agenda & Anti-Eliminación (`v19.2`)
* **Chat Directo sin Comandos (`tg_wa_bridge.py`):** Envía mensajes de texto, notas de voz (`PTT`), fotos, videos, stickers y documentos desde Telegram hacia WhatsApp escribiendo directo el número + mensaje o respondiendo (`Reply`) a cualquier mensaje recibido.
* **Agenda de Contactos Sincronizada (`/contactos`, `/buscar`, `/guardar`):** Lista alfabética interactiva con paginación y selección de chat activo en un toque.
* **Rescate Anti-Eliminación (`🗑️`):** Recupera al instante cualquier mensaje o archivo multimedia borrado *"Para todos"* y lo envía a tu chat privado de Telegram.

---

## 🆕 Novedades Versión `v19.2` — Arquitectura Aislada, Puente Multimedia & Migración Rápida

### 1. 👑 The Vincel Admin PRO (Licencias + Centinela Omega)
* **Interfaz Inline Moderna:** Gestión visual de licencias (`➕ Crear`, `📋 Directorio con tarjetas de estado`, `🔄 Renovar Key`, `🗑️ Revocar / Reset IP`, `☁️ Sincronizar GitHub`) 100% libre de tráfico de WhatsApp.
* **Centinela Omega Integrado (`/centinela`):** Control de firewall (`UFW` / `IPTables`), apertura de puertos personalizados (`➕ Abrir Puerto Custom`), auto-reparación y encendido/apagado maestro de bots (`🛑 Detener Bot WA` / `▶️ Iniciar Bot WA`) con lectura de estado real.

<p align="center">
  <img src="screenshots/admin_pro_panel.png" alt="The Vincel Admin PRO y Centinela Omega" width="360"/>
</p>

### 2. 💬 Puente Bidireccional Telegram ↔ WhatsApp (`tg_wa_bridge.py`)
* **Bot Independiente por Servidor:** Separa los chats de WhatsApp de las alertas administrativas y licencias.
* **Multimedia & Notas de Voz (`PTT`):** Envío y recepción directa de notas de voz, fotos, videos, stickers y documentos, con respuesta rápida (`Reply`) filtrando identificadores internos `@lid`.
* **Agenda Interactiva (`/contactos`, `/buscar`, `/guardar`) & Anti-Eliminación (`🗑️`):** Directorio paginado y rescate automático de mensajes o audios borrados *"Para todos"*.

<p align="center">
  <img src="screenshots/wa_bridge_pro.png" alt="Puente Bidireccional Telegram WhatsApp" width="360"/>
</p>

### 3. 🔄 Asistente de Migración Instantánea (`vincel-migrar-tg`)
* **Clonación Multi-VPS en 1 Comando:** Ejecuta `vincel-migrar-tg` al restaurar una copia de seguridad en un servidor nuevo para actualizar automáticamente el `Chat ID`, los tokens de Telegram y limpiar opcionalmente la sesión de WhatsApp para vincular un número nuevo.

---

## 🔐 Novedades Versión `v19.3` — Blindaje SHA-256 Edición Maestra & Control Total de Bots

### 1. 🛡️ Protección Criptográfica SHA-256 en el Instalador (`install.sh`)
* **Bloqueo de Edición Maestra (`Opción 2`):** Exige la **Contraseña Maestra del Propietario** validada mediante hash **SHA-256** antes de descargar o activar la edición vitalicia, evitando el uso no autorizado sin exponer contraseñas en texto plano dentro del código fuente.
* **Vinculación Exacta de IP en Actualizador VIP OTA:** Validación estricta por IP pública vinculada en `licencias.txt` y `lic_guard_server.py`.

### 2. ⚡ Control Maestro de Encendido / Apagado (`🛑 Detener Bot WA` / `▶️ Iniciar Bot WA`)
* **Un Toque desde Telegram:** Botones integrados tanto en **Centinela Omega** (`The Vincel Admin PRO`) como en los puentes independientes de WhatsApp, con lectura exacta del estado real del servicio (`ACTIVO` / `DETENIDO`).

---

## 🛒 Novedades Versión `v19.4` — Tienda Blindada HTTP/1.1 & Separación de Roles Admin/Cliente

### 1. 🔒 Visibilidad Exclusiva por Rol en `The Vincel Store Oficial` (`shop_bot.py`)
* **Menú Limpio para Clientes:** Los botones administrativos **`🔄 Renovar Licencia`** y **`🚫 Revocar Licencia`** ahora se muestran **únicamente** al administrador (`ADMIN_ID`), presentando a los clientes una interfaz limpia de compra, consulta y **Panel Reseller** (`$0.00 USD` por defecto).

### 2. ⚡ Transporte Blindado con `cURL HTTP/1.1` + Reintentos Automáticos (`ventas_bot.py`)
* **Cero Cortes TLS (`ECONNRESET`):** Reemplazo del cliente HTTP heredado por `curl --http1.1 --retry 2` con `allowed_updates` en JSON estricto (`["message","callback_query"]`), garantizando respuestas instantáneas en cada paso de compra y verificación.

---

## 📡 Novedades Versión `v19.5` — Telemetría en Tiempo Real & Directorio de Clientes Activos

### 1. 🟢 Menú `Clientes Activos` (`lic_live_telemetry.py`)
* **Monitoreo Visual en Vivo:** Nuevo botón **`🟢 Clientes Activos`** dentro de **`The Vincel Admin PRO`** que filtra exclusivamente las licencias vigentes, mostrando cliente, key, IP de la VPS, fecha de vencimiento e indicador **`🔥 EN USO AHORA`** (actividad en los últimos 15 minutos) o última conexión registrada.

### 2. 🔔 Notificaciones Instantáneas de Uso del Script (`lic_guard_server.py`)
* **Alertas en Tiempo Real:** Envía una notificación automática a Telegram (`🔔 SCRIPT EN USO EN TIEMPO REAL`) cada vez que un cliente abre el panel `vincel` o valida su licencia, con control anti-spam inteligente de 10 minutos por clave.

---

## 🔐 Novedades Versión `v19.6` — Escudo Maestro SHA-256 Global & Actualizaciones OTA Sin Caché

### 1. 🛡️ Blindaje Criptográfico SHA-256 en Todos los Servicios (`vincel_auth_shield.py`)
* **Autenticación Obligatoria de 3 Intentos:** Protección con contraseña maestra validada por hash **SHA-256** en **`vincel-rescue`** (*Vincel Rescue Engine*), **`vincel-migrar-tg`** (*Asistente de Migración*), **`vincel-ota-push`**, **`centinela-log`** y **`centinela-test`**.
* **Endurecimiento de Archivos Críticos (`chmod 600`):** Permisos estrictos exclusivos para `root` en tokens, llaves maestras, base de licencias y bots administrativos.

### 2. ⚡ Publicador Instantáneo OTA Sin Caché CDN (`vincel-ota-push`)
* **Despliegue en Segundos (`https://github.com`):** El **Botón `25`** descarga directamente desde la API de GitHub con limpieza automática de caché `.pyc`, eliminando por completo la espera de 5 minutos de CDN.

---

## 🩺 Novedades Versión `v19.7` — Monitor de Salud 24/7 & Auto-Healing

### 1. 🚨 Vigilancia Continua y Auto-Recuperación de Servicios (`vincel-health.service`)
* **Auto-Healing Instantáneo:** Supervisa cada 60 segundos los demonios críticos (`vincel-shopbot`, `vincel-lic-guard`, `licencias-bot`, `wa-bridge`). Si algún proceso cae, lo reinicia en segundos y envía una alerta **`🚨 AUTO-HEALING ACTIVADO`** a Telegram.
* **Optimización Preventiva de Memoria:** Si la RAM alcanza el **88%**, libera cachés temporales y memoria del kernel automáticamente.

### 2. 📊 Botón `🩺 Salud VPS` en `The Vincel Admin PRO`
* **Diagnóstico en Un Toque:** Consulta en tiempo real *uptime*, carga de CPU, RAM, Disco, estado de cada servicio y botón **`🧹 Liberar RAM / Caché`** desde Telegram.

---

## 💾 Novedades Versión `v19.8` — Backups Encriptados AES-256 en la Nube

### 1. 🔐 Bóveda Cifrada Automática (`vincel_cloud_backup.py`)
* **Cifrado AES-256-CBC PBKDF2:** Empaqueta la base de licencias (`licencias.txt`), configuraciones de tienda, llaves maestras y scripts críticos en un archivo `.enc` cifrado con huella SHA-256 verificable.
* **Entrega Directa a Telegram:** Envía el respaldo cifrado directamente al chat privado del administrador cada madrugada (`03:00 AM`) y mediante el nuevo botón **`💾 Backup Cloud`** en **`The Vincel Admin PRO`**.

---

## 🚀 Novedades Versión `v19.9` — Sistema de Cupones en Tienda & Escudo Anti-BruteForce IP

### 1. 🎟️ Motor de Cupones Promocionales (`vincel_coupons.py`)
* **Descuentos Dinámicos:** Creación instantánea desde **`The Vincel Admin PRO`** (`🎟️ Cupones Tienda`) mediante `CODIGO|PORCENTAJE|USOS` y canje directo en **`The Vincel Store Oficial`** (`🎟️ Canjear Cupón`).

### 2. 🛡️ Bloqueo Automático de IPs Atacantes (`vincel-ipban.service`)
* **Defensa Activa SSH (`iptables`):** Detecta y bloquea automáticamente IPs con más de 5 intentos fallidos de acceso (protegiendo siempre la IP maestra y clientes activos) con gestión desde **`🚫 Bloqueos IP`** en Telegram.

---

## 🏆 Novedades Versión `v20.0` — Edición Enterprise: Finanzas, Recordatorios & Difusión Global

### 1. 📊 Reporte Ejecutivo Financiero (`📊 Finanzas & Ventas`)
* **Métricas Comerciales en Vivo:** Conteo en tiempo real de licencias activas vs. vencidas, desglose VIP/Estándar, usuarios de tienda, cupones canjeados y alertas de vencimientos próximos (≤ 3 días).

### 2. ⏳ Recordatorios Automáticos de Vencimiento (`vincel-billing.service`) & 📣 Difusión Global
* **Retención Automatizada:** Notificaciones diarias al administrador cuando una licencia está a 3, 1 o 0 días de expirar, más envío masivo de anuncios promocionales (`📣 Anuncio Global`) a todos los usuarios de **`The Vincel Store Oficial`**.

---

## 🛡️ Novedades Versión `v20.1` — Seguridad Zero-Trust, Auditoría Forense & Firewall GeoIP

### 1. 🕵️ Vigilancia Forense SSH en Tiempo Real (`vincel-forensics.service`)
* **Alertas de Acceso Instantáneas:** Notifica cada inicio de sesión SSH exitoso en **`The Vincel Admin PRO`** con usuario, IP de origen y botón de bloqueo inmediato (**`🚨 Bloquear IP`**), además de visor de historial (**`🕵️ Auditoría Forense`**).

### 2. 🌍 Firewall Inteligente por País (`🌍 Firewall GeoIP`)
* **Filtrado Perimetral Automático:** Permite restringir el puerto SSH (`22`) exclusivamente a países autorizados (**DO / US**) desde Telegram con un solo toque.

---

## 🌐 Novedades Versión `v20.2` — Control Multi-Nodo Remoto & Despliegue OTA Global

### 1. 🖥️ Orquestación Multi-VPS desde Telegram (`vincel_multinode.py`)
* **Bóveda Cifrada de Servidores (`🌐 Nodos Remotos`):** Permite registrar múltiples VPS clientes (`NOMBRE|IP|PUERTO|USUARIO|CLAVE`) y monitorear en tiempo real su estado (`🟢 ONLINE` / `🔴 OFFLINE`), *uptime* y consumo de RAM.
* **Despliegue OTA Global en Un Toque (`🚀 Actualizar Todos (OTA)`):** Actualiza simultáneamente todos los nodos registrados directamente desde la API de GitHub sin necesidad de conexión manual por terminal.

---

## 🖥️ Novedades Versión `v20.3` — Panel Web Dashboard PRO (Dark Glassmorphism)

### 1. 🌐 Interfaz Web de Monitoreo y Control (`vincel-web.service`)
* **Acceso Protegido SHA-256:** Dashboard responsivo en puerto `8899` con autenticación vinculada a la contraseña maestra y sesión `HttpOnly`.
* **Telemetría y Acciones en Vivo:** Visualización en tiempo real de *uptime*, RAM, disco, licencias activas (`🔥 EN USO`), estado de demonios `systemd` y botones directos para **`💾 Backup AES-256`** y **`🧹 Liberar RAM`**, controlable desde **`🖥️ Panel Web`** en Telegram.

---

## 📜 Novedades Versión `v20.4` — Visor de Logs en Vivo & Reinicio Selectivo de Servicios

### 1. 🔍 Diagnóstico en Tiempo Real (`vincel_logs_ctl.py`)
* **Logs por Servicio en Telegram (`📜 Logs & Servicios`):** Inspección instantánea de las últimas líneas de `journalctl` y reinicio individual de cada demonio desde **`The Vincel Admin PRO`**.
* **Control Individual en Dashboard Web:** Botón **`🔄 Reiniciar`** integrado por servicio dentro del **Panel Web Dashboard PRO**.

---

## 🤝 Novedades Versión `v20.5` — Sistema Multi-Reseller & Instalador en 1 Clic

### 1. 💳 Gestión de Revendedores con Créditos (`vincel_resellers_pro.py`)
* **Emisión Descentralizada:** Registro y recarga de revendedores (`TELEGRAM_ID|NOMBRE|CREDITOS`) desde **`🤝 Resellers PRO`** en **`The Vincel Admin PRO`**, con panel propio (**`🤝 Panel Reseller`**) en **`The Vincel Store Oficial`**.

### 2. ⚡ Instalador Pre-Activado en 1 Clic (`⚡ Instalador 1-Clic`)
* **Despliegue Rápido:** Genera al instante el comando de instalación directa con la licencia pre-vinculada para cualquier cliente nuevo.

---

## 🎁 Novedades Versión `v20.6` — Programa de Referidos & Gestor Visual de Puertos

### 1. 👥 Sistema de Afiliados & Invitaciones (`vincel_affiliates_fw.py`)
* **Enlaces Únicos de Referido (`🎁 Invita y Gana`):** Cada usuario de **`The Vincel Store Oficial`** genera su enlace personal (`?start=ref_ID`) para acumular puntos por invitaciones, con ranking en vivo (**`🏆 Top Referidos`**) en **`The Vincel Admin PRO`**.

### 2. 🔌 Gestor Visual de Puertos Firewall (`🔌 Puertos VPS`)
* **Control Dinámico de Red:** Visualización de puertos activos en escucha (`ss -tulpn`) y apertura/cierre instantáneo de reglas TCP/UDP (`ABRIR|PUERTO` / `CERRAR|PUERTO`) desde Telegram.

---

## 📡 Novedades Versión `v20.7` — Test de Latencia Global & Puente WhatsApp desde Telegram

### 1. ⚡ Diagnóstico de Red en Tiempo Real (`📡 Ping & Red`)
* **Latencia & Tráfico VPS (`vincel_net_wa.py`):** Medición instantánea en milisegundos hacia **GitHub API**, **Telegram API** y **Cloudflare DNS (`1.1.1.1`)**, junto con métricas acumuladas de descarga y subida del servidor.

### 2. 💬 Envío Directo a WhatsApp (`💬 Enviar WhatsApp`)
* **Mensajería Integrada:** Encolado directo de notificaciones a cualquier número de WhatsApp (`NUMERO|MENSAJE`) desde **`The Vincel Admin PRO`**.

---

## 🧾 Novedades Versión `v20.8` — Comprobantes Oficiales & Auditoría Anti-Tamper SHA-256

### 1. 🧾 Generador de Recibos Numerados (`🧾 Emitir Recibo`)
* **Facturación Rápida (`vincel_invoice_fim.py`):** Emisión instantánea de comprobantes digitales con número de factura único, fecha, serial asignado y sello criptográfico verificable desde **`The Vincel Admin PRO`**.

### 2. 🧬 Monitor de Integridad de Archivos (`🧬 Integridad Archivos`)
* **Protección Anti-Alteración:** Verificación de huellas **SHA-256** sobre los scripts y demonios críticos del sistema con sellado de línea base en un toque.

---

## 🧾 Novedades Versión `v20.9` — Facturación Automática Post-Pago en Tienda

### 1. 🤖 Entrega Automática de Comprobantes Oficiales (`shop_bot.py`)
* **Recibo Instantáneo al Comprador:** Cada vez que se aprueba un pago directo o una emisión de reseller en **`The Vincel Store Oficial`**, el bot envía automáticamente al cliente su **Comprobante Oficial de Pago** numerado (`VP-YYYYMMDD-XXXX`) con sello criptográfico SHA-256 y respaldo contable en `issued_receipts.log`.

---

## 🔐 Novedades Versión `v21.0` — Escudo SSH Inteligente & Guardia Anti-Lockout

### 1. 🛡️ Protección Continua de Puertos SSH (`vincel_ssh_shield.py`)
* **Auto-Reparación 24/7 (`vincel-ssh-guard.service`):** Vigila cada 30 segundos que `sshd` permanezca activo en los puertos configurados (`22` y `586`) restaurándolos automáticamente ante cualquier interrupción.
* **Desbloqueo de Emergencia en 1 Toque (`🔐 Escudo SSH`):** Panel dedicado en **`The Vincel Admin PRO`** para auditar sesiones conectadas, intentos fallidos y activar acceso SSH de emergencia desde Telegram sin depender de consolas externas.

---

## 📊 Novedades Versión `v21.1` — Limpieza de Puertos OCI & Monitor de Conexiones Activas

### 1. 🗑️ Cierre y Limpieza Sincronizada de Puertos (`vincel_port_cleaner_traffic.py`)
* **Eliminación en Oracle Cloud + VPS (`🗑️ Cerrar Puerto (OCI + VPS)`):** Remueve reglas TCP/UDP tanto en la **Security List de Oracle Cloud** como en `iptables` y `sshd_config` en un toque desde Telegram.

### 2. 🌐 Monitor en Vivo de Tráfico & Sesiones (`📊 Tráfico & Conexiones`)
* **Telemetría Instantánea:** Conteo de conexiones TCP establecidas, ranking de IPs conectadas actualmente y procesos con mayor consumo de CPU y RAM.

---

## 🧹 Novedades Versión `v21.2` — Optimización RAM/Disco & Programador Cron desde Telegram

### 1. 🧠 Limpieza Profunda en 1 Toque (`🧹 Limpiar RAM & Disco`)
* **Recuperación Instantánea (`vincel_cleaner_cron.py`):** Libera caché del kernel, purga logs antiguos de `journalctl` y limpia temporales huérfanos mostrando los MB recuperados al instante.

### 2. ⏰ Programador Visual de Tareas (`⏰ Tareas Programadas`)
* **Automatización Sin Consola:** Activación y desactivación con un toque en Telegram de rutinas nocturnas de limpieza, envío diario de respaldos a Telegram y reinicios preventivos semanales.

---

## 🤖 Novedades Versión `v21.3` — Auto-Respuestas Inteligentes WhatsApp & Lista Negra de Contactos

### 1. 💬 Bot de Respuestas Automáticas por Palabra Clave (`🤖 Auto-Reply WA`)
* **Atención Comercial 24/7 (`vincel_wa_autoreply.py`):** Responde automáticamente en WhatsApp según palabras clave configurables desde Telegram (`precio`, `tienda`, `soporte` o reglas personalizadas) con interruptor de encendido/apagado inmediato.

### 2. 🚫 Lista Negra & Silenciador de Números (`🚫 Bloquear Número WA`)
* **Privacidad Total:** Permite bloquear o desbloquear números individuales desde Telegram para evitar notificaciones de spam o remitentes no deseados sin afectar tus sesiones activas de WhatsApp.

---

## ⭕ Novedades Versión `v21.4` — Bóveda Silenciosa & Visor de Estados de WhatsApp en Telegram

### 1. 👁️ Consulta & Descarga de Estados de Contactos (`⭕ Ver Estados WA`)
* **Bóveda Temporal (`vincel_wa_status_vault.py`):** Captura en segundo plano los últimos 25 estados de WhatsApp (texto, fotos y videos) sin interrumpir tus chats, permitiendo visualizarlos o descargarlos en Telegram bajo demanda con un toque.

---

## 📢 Novedades Versión `v21.5` — Difusión Masiva WhatsApp & Directorio Automático de Contactos

### 1. 🚀 Campañas de Difusión con Pausa Anti-Ban (`📢 Difusión Masiva WA`)
* **Envío Masivo Controlado (`vincel_wa_broadcast.py`):** Permite enviar comunicados o promociones a toda la agenda guardada o a listas personalizadas desde Telegram con pausas de seguridad de `2.2s` por destinatario y reporte de entrega.

### 2. 📇 Agenda Comercial Automática (`📇 Contactos WA`)
* **Captura Inteligente:** Registra automáticamente cada contacto privado que interactúa con tus bots de WhatsApp para consultas rápidas y campañas futuras.

---

## 💼 Novedades Versión `v21.6` — Cobros Automáticos, Auto-Cambio de IP & Cierre Contable CSV

### 1. 🔔 Monitor & Cobrador Automático de Renovaciones (`🔔 Vencimientos & Cobros`)
* **Alertas Proactivas (`vincel_retention_finance.py`):** Audita vencimientos a 3 días, 1 día y hoy, con envío manual o automático diario (`10:00 AM`) de recordatorios por WhatsApp.

### 2. 🔄 Portal de Auto-Cambio de IP para Clientes (`🔁 Cambiar IP de mi Licencia`)
* **Autogestión Segura:** Permite a los clientes cambiar la IP vinculada a su licencia activa desde **`The Vincel Store Oficial`** con límite mensual anti-abuso (`2 cambios/mes`) y actualización instantánea del servidor de licencias.

### 3. 📊 Exportador Contable Excel/CSV (`📊 Reporte Contable CSV`)
* **Cierre de Caja en 1 Toque:** Genera y envía por Telegram una hoja `.csv` compatible con Excel con todas las ventas aprobadas, montos y seriales activados.

---

## ☁️ Novedades Versión `v21.7` — Creador Automático de Instancias Oracle Cloud (Always Free)

### 1. 🚀 Despliegue de VPS Ubuntu 22.04 desde Telegram (`☁️ Crear VPS Oracle (Gratis)`)
* **Auditoría & Aprovisionamiento (`vincel_oci_creator.py`):** Consulta el cupo gratuito disponible (`VM.Standard.E2.1.Micro` y `VM.Standard.A1.Flex`), despliega instancias nuevas con rotación automática de Availability Domains, asigna IP pública y envía la llave privada `.pem` directo a Telegram.

---

## 🤖 Novedades Versión `v21.8` — Auto-Cazador Oracle Cloud & Identificador Visual WhatsApp

### 1. 🎯 Auto-Cazador Personalizable de Instancias Oracle Cloud (`🤖 Auto-Cazador OCI`)
* **Búsqueda Automática Configurable (`vincel_oci_creator.py`):** Permite activar desde Telegram un servicio en segundo plano con intervalo personalizable (comenzando en `2 minutos`, con presets de `2`, `3`, `5`, `10 min` o personalizado) que rota entre perfiles gratuitos (`A1.Flex` y `E2.1.Micro`) y Availability Domains hasta aprovisionar la instancia y entregar su IP Pública y llave `.pem`.
* **Monitor de Instancias Activas (`🖥️ Ver Mis Instancias OCI`):** Consulta en vivo el estado, especificaciones e IP pública de todas las instancias de la cuenta.

### 2. 🖼️ Foto de Perfil Real & Resolución `@lid` en Puente WhatsApp (`wa_to_tg_mirror.py`)
* **Identificador Visual de Contactos:** Traduce automáticamente identificadores internos `@lid` a números telefónicos reales mediante `lid-mapping` y adjunta la foto de perfil pública del remitente en cada mensaje entrante en Telegram manteniendo intacta la respuesta deslizada.
