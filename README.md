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

> 📚 **Historial y capturas de versiones anteriores:** Consulta el archivo completo en [`CHANGELOG.md`](CHANGELOG.md).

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


---

### 🚀 Novedades v22.0 — Agenda Inteligente WhatsApp, Suite PRO Oracle Cloud y Control Módem / LinkZone 2

* **📇 Agenda Inteligente WhatsApp con Contactos Fijados:** Interfaz visual inline en Telegram con sección de **Contactos Fijados (`⭐`)**, asistente rápido en 2 pasos (`➕ Agregar Contacto`), selección de chat activo en 1 toque, normalización automática `+1` RD (`809`/`829`/`849`) y resolución nativa de `@lid` a teléfono real junto con fotos de perfil.
* **⚡ Suite Remota PRO para Oracle Cloud (Multi-Cuenta):** Control completo por instancia desde Telegram para **Reiniciar (`RESET`)**, **Encender (`START`)**, **Detener (`STOP`)**, **Abrir Puertos (`0.0.0.0/0`)**, **Rotar IP Pública**, **Renombrar Instancia**, **Consultar Specs** y abrir la **Consola Web OCI** directa en su región.
* **📡 Módulo Control Módem / Router & Alcatel LinkZone 2:** Gestión remota sin abrir puertos mediante Agente Local o SSH directo, con soporte JSON-RPC nativo para **Alcatel LinkZone 2** (batería, señal 4G LTE, dispositivos conectados y reinicio).
