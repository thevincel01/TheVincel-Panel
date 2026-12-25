# TheVincel Panel PRO — Suite Administrativa Multi-VPS & WhatsApp/Telegram

> **Última actualización:** `25/12/2026 04:05` | **Estado:** Producción & Blindado (`chattr +i`)

## Novedades Recientes (Módulos 66 al 97 + Utilidades Avanzadas)

### Bóveda, Seguridad & Gestión Oracle Cloud
- **[66] Bóveda Multi-VPS GitHub PRO (`vincel-vault`):** Respaldo de hasta 10 servidores VPS x 10 copias por fecha, selector modular, Clonación Total, exportación/importación local y contraseña maestra con 3 preguntas de seguridad.
- **[67] Orquestador Multi-VPS en Vivo (`vincel-orchestrator`):** Telemetría simultánea (CPU, RAM, Disco, Latencia) y ejecución remota paralela en los 10 nodos.
- **[68] Centinela Anti-Caídas 24/7 (`vincel-watchdog`):** Reinicio automático de servicios caídos, limpieza de RAM y alertas a Telegram.
- **[69] Radar & Firewall (`vincel-netguard`):** Monitoreo de IPs y bloqueo inmediato de atacantes SSH.
- **[71] Bóveda Cifrada (`vincel-secretvault`):** Almacenamiento local cifrado de tokens y credenciales.
- **[77] Integridad SHA-256 (`vincel-fileshield`):** Auditoría criptográfica de archivos críticos y blindaje `chattr +i`.
- **[81] GitSync PRO (`vincel-gitsync`):** Sincronización directa e historial de commits con GitHub.
- **[82] GeoGuard FW (`vincel-geoguard`):** Cortafuegos geográfico por país y protección Anti-SYN Flood.
- **[85] OCI Quota Guard (`vincel-ociquota`):** Control en vivo del tráfico saliente mensual en Oracle Cloud (límite 10 TB Always Free).
- **[86] SSH Fortress (`vincel-sshfortress`):** Generador de llaves Ed25519, autorización remota y endurecimiento SSH.
- **[89] LoginGuard (`vincel-loginguard`):** Alertas instantáneas a Telegram con geolocalización IP cada vez que alguien entra por SSH.
- **[97] Acceso Root & Contraseñas Oracle Cloud (`vincel-ocipass`):** Elimina bloqueos de Cloud-Init y `authorized_keys`, valida con `sshd -t` y permite activar o cambiar la contraseña `root` local o remotamente en las 10 VPS sin errores.

### Redes, Proxies, Contenedores & Rendimiento
- **[72] Proxies SOCKS5 (`vincel-proxy`):** Creación de proxies privados con usuario/clave y enlaces `t.me/socks` para Telegram.
- **[73] Auto-Escudo SSL (`vincel-ssl`):** Túneles HTTPS automáticos con Nginx + Certbot.
- **[74] DiskMaster PRO (`vincel-diskmaster`):** Análisis de carpetas pesadas y limpieza profunda de cachés y logs.
- **[78] Docker Studio PRO (`vincel-docker`):** Lista numerada de contenedores en vivo, desplegador rápido (Nginx, Portainer, Redis, Ubuntu), consola interna y logs.
- **[79] TurboNet BBR & Swap (`vincel-turbonet`):** Aceleración Google TCP BBR y memoria Swap anti-OOM.
- **[83] DB Studio Lite (`vincel-dbstudio`):** Gestión y respaldos `.sql.gz` de SQLite, MySQL y PostgreSQL.
- **[84] VPS Bench (`vincel-bench`):** Pruebas reales de velocidad SSD/NVMe, CPU SHA-256 y red.
- **[87] DepMaster PRO (`vincel-depmaster`):** Reparación de paquetes APT y actualización de Node.js/Baileys/Python.
- **[88] PortRadar & Kill (`vincel-portradar`):** Escáner de puertos abiertos y procesos por consumo de RAM.
- **[91] Cloudflare DNS (`vincel-cfdns`):** Gestión de registros A/CNAME y proxy desde terminal.
- **[92] Vincel htop (`vincel-htop`):** Barras visuales de CPU, RAM, Disco y procesos.
- **[93] QuickTunnel (`vincel-quicktunnel`):** Túneles HTTPS públicos sin dominio vía `trycloudflare.com`.
- **[96] DNS Turbo (`vincel-dnsturbo`):** Test de latencia y cambio inmediato entre Cloudflare, Google y Quad9.

### Suite WhatsApp & Telegram Avanzada
- **[70] Estadísticas WA/TG (`vincel-analytics`)** y **Buzón Offline (`vincel-chatarchive`)**.
- **[76] Difusor Masivo (`vincel-broadcast`)** y **Humanizer Anti-Ban (`vincel-humanizer`)**.
- **[90] Clonador Multi-Bot (`vincel-multibot`):** Múltiples números de WhatsApp corriendo aislados con Node v20.
- **[94] FileManager (`vincel-filemanager`)** y **MacroBuilder (`vincel-macrobuilder`)**.
- **[95] Purgador Caché WA (`vincel-waclean`)** y **SessionSwap (`vincel-sessionswap`)**.

---

## Galería de Capturas de Módulos Nuevos

| Bóveda Multi-VPS (`#66`) | Orquestador 10 VPS (`#67`) |
| :---: | :---: |
| ![Bóveda CLI](assets/screenshots/btn66_vault_cli.png) | ![Orquestador](assets/screenshots/btn67_orchestrator.png) |

| Centinela 24/7 (`#68`) | Radar & Firewall (`#69`) |
| :---: | :---: |
| ![Watchdog](assets/screenshots/btn68_watchdog.png) | ![NetGuard](assets/screenshots/btn69_netguard.png) |

| Estadísticas WA/TG (`#70`) | Proxies SOCKS5 (`#72`) |
| :---: | :---: |
| ![Analytics](assets/screenshots/btn70_analytics.png) | ![Proxies SOCKS5](assets/screenshots/btn72_proxy_socks5.png) |

| Auto-Escudo SSL (`#73`) | DiskMaster SSD (`#74`) |
| :---: | :---: |
| ![SSL Studio](assets/screenshots/btn73_ssl_studio.png) | ![DiskMaster](assets/screenshots/btn74_diskmaster.png) |

| Integridad SHA-256 (`#77`) | Docker Studio PRO (`#78`) |
| :---: | :---: |
| ![FileShield](assets/screenshots/btn77_fileshield.png) | ![Docker Studio](assets/screenshots/btn78_docker_pro.png) |

| TurboNet TCP BBR (`#79`) | GitSync Multi-Repo (`#81`) |
| :---: | :---: |
| ![TurboNet](assets/screenshots/btn79_turbonet.png) | ![GitSync](assets/screenshots/btn81_gitsync.png) |

| Cuota Oracle Cloud (`#85`) | Alertas SSH LoginGuard (`#89`) |
| :---: | :---: |
| ![OCI Quota](assets/screenshots/btn85_oci_quota.png) | ![LoginGuard](assets/screenshots/btn89_loginguard.png) |

| Clonador Multi-Bot (`#90`) | Vincel htop (`#92`) |
| :---: | :---: |
| ![MultiBot](assets/screenshots/btn90_multibot.png) | ![Vincel htop](assets/screenshots/btn92_vincel_htop.png) |

| QuickTunnel CF (`#93`) | Purgador Caché WA (`#95`) |
| :---: | :---: |
| ![QuickTunnel](assets/screenshots/btn93_quicktunnel.png) | ![WA Clean](assets/screenshots/btn95_waclean.png) |

| DNS Turbo Switch (`#96`) | Oracle Cloud Root Pass (`#97`) |
| :---: | :---: |
| ![DNS Turbo](assets/screenshots/btn96_dnsturbo.png) | ![OCI Pass](assets/screenshots/btn97_ocipass.png) |

---

## 🚀 Nuevos Módulos Integrados (Botones `66` al `97` — Actualizado `25/12/2026 04:19`)

### 🔐 Bóveda Multi-VPS, Seguridad & Gestión Oracle Cloud
* **[66] 🛡️ Bóveda Multi-VPS GitHub PRO (`vincel-vault`):** Respaldo y clonación de hasta **10 servidores VPS × 10 copias por fecha**, selector modular de 6 niveles, **Clonación Total**, exportación local (`.tar.gz`, `.zip`, `.tar.xz`) y protección con **contraseña maestra + 3 preguntas de seguridad**.
* **[67] ⚡ Orquestador Multi-VPS en Vivo (`vincel-orchestrator`):** Telemetría simultánea (CPU, RAM, Disco, Latencia) y ejecución remota paralela en los 10 nodos desde una sola pantalla.
* **[68] 🛡️ Centinela Anti-Caídas 24/7 (`vincel-watchdog`):** Demonio `systemd` que reinicia servicios congelados al instante, libera memoria RAM saturada y alerta por Telegram.
* **[69] 🕵️ Radar de Conexiones & Firewall (`vincel-netguard`):** Monitoreo de IPs conectadas y bloqueo inmediato de atacantes SSH (`iptables`/`ufw`).
* **[71] 🔑 Bóveda Cifrada de Secretos (`vincel-secretvault`):** Almacenamiento local cifrado para tokens, APIs y credenciales.
* **[77] 🛡️ Auditoría de Integridad SHA-256 (`vincel-fileshield`):** Verificación criptográfica de archivos críticos y blindaje masivo `chattr +i`.
* **[81] 🔄 Sincronizador GitHub Multi-Repo (`vincel-gitsync`):** Despliegue, historial de commits y actualización de toda la suite con un toque.
* **[82] 🌍 Cortafuegos Geográfico & Anti-DDoS (`vincel-geoguard`):** Bloqueo de tráfico por país entero mediante `ipset` y protección Anti-SYN Flood.
* **[85] 💳 Monitor de Cuota Oracle Cloud (`vincel-ociquota`):** Control en vivo del tráfico saliente mensual frente al límite gratuito de 10 TB Always Free.
* **[86] 🔐 SSH Fortress PRO (`vincel-sshfortress`):** Generador de llaves `Ed25519`, distribución automática entre nodos y endurecimiento `sshd`.
* **[89] 🔔 Alerta Instantánea de Accesos SSH (`vincel-loginguard`):** Notificación inmediata a Telegram con geolocalización IP cada vez que alguien entra por SSH.
* **[97] 🔑 Acceso Root & Contraseñas Oracle Cloud (`vincel-ocipass`):** Elimina bloqueos de Cloud-Init y `authorized_keys`, valida con `sshd -t` y permite activar o cambiar la contraseña `root` local o remotamente en las 10 VPS sin errores.

### 🌐 Redes, Proxies, Contenedores & Rendimiento
* **[72] 🌐 Generador de Proxies SOCKS5 & Túneles SSH (`vincel-proxy`):** Creación de proxies privados con usuario/contraseña y enlaces directos `t.me/socks` para Telegram.
* **[73] 🛡️ Auto-Escudo SSL & Túneles HTTPS (`vincel-ssl`):** Configuración automática de Nginx + Certbot SSL gratuito.
* **[74] 🧹 Purgador Profundo & Optimizador SSD (`vincel-diskmaster`):** Análisis de carpetas pesadas y limpieza profunda de cachés y logs.
* **[78] 🐳 Docker Studio PRO (`vincel-docker`):** Lista numerada de contenedores en vivo, desplegador rápido (Nginx, Portainer, Redis, Ubuntu), consola interna y logs.
* **[79] ⚡ Optimizador Kernel TCP BBR & Swap (`vincel-turbonet`):** Aceleración de red Google BBR y creación de Swap anti-OOM.
* **[83] 🗄️ DB Studio Lite (`vincel-dbstudio`):** Gestión y respaldos `.sql.gz` de SQLite, MySQL y PostgreSQL.
* **[84] 🌡️ Monitor de Rendimiento & Bench Hardware (`vincel-bench`):** Pruebas reales de disco SSD/NVMe, CPU SHA-256 y velocidad de red.
* **[87] 📦 DepMaster PRO (`vincel-depmaster`):** Reparación de paquetes APT y actualización de Node.js/Baileys/Python.
* **[88] 🧭 PortRadar & Kill (`vincel-portradar`):** Escáner de puertos abiertos y procesos por consumo de RAM.
* **[91] 🌐 Gestor DNS & Cloudflare API (`vincel-cfdns`):** Gestión de registros A/CNAME y proxy naranja desde terminal.
* **[92] 📊 Monitor de Procesos (`vincel-htop`):** Barras visuales de CPU, RAM, Disco y consumo por proceso.
* **[93] ⚡ Túneles Públicos Sin Dominio (`vincel-quicktunnel`):** Exposición HTTPS instantánea vía `trycloudflare.com`.
* **[96] 🌐 Cambiador Rápido de DNS (`vincel-dnsturbo`):** Test de latencia y cambio inmediato entre Cloudflare, Google y Quad9.

### 💬 Suite WhatsApp & Telegram Avanzada
* **[70] 📊 Estadísticas & Auditoría WA/TG (`vincel-analytics`)** y **📬 Buzón Offline (`vincel-chatarchive`)**.
* **[76] 📲 Difusor Masivo Anti-Bloqueo (`vincel-broadcast`)** y **🧠 Simulador Humano Anti-Ban (`vincel-humanizer`)**.
* **[90] 🧬 Clonador Multi-Bot (`vincel-multibot`):** Múltiples números de WhatsApp corriendo aislados con Node v20.
* **[94] 📂 Explorador de Archivos & Envío a Telegram (`vincel-filemanager`)** y **⚡ Creador de Macros (`vincel-macrobuilder`)**.
* **[95] 🧹 Purgador Seguro de Caché WhatsApp (`vincel-waclean`)** y **🎭 Intercambiador de Cuentas (`vincel-sessionswap`)**.

---

## 📸 Galería de los Nuevos Módulos (`#66` al `#97`)

| 🛡️ Bóveda Multi-VPS (`#66`) | ⚡ Orquestador 10 VPS (`#67`) |
| :---: | :---: |
| ![Bóveda Multi-VPS](assets/screenshots/btn66_vault_cli.png) | ![Orquestador 10 VPS](assets/screenshots/btn67_orchestrator.png) |

| 🛡️ Centinela 24/7 (`#68`) | 🕵️ Radar & Firewall (`#69`) |
| :---: | :---: |
| ![Centinela 24/7](assets/screenshots/btn68_watchdog.png) | ![Radar Firewall](assets/screenshots/btn69_netguard.png) |

| 📊 Estadísticas WA/TG (`#70`) | 🌐 Proxies SOCKS5 (`#72`) |
| :---: | :---: |
| ![Estadísticas WA/TG](assets/screenshots/btn70_analytics.png) | ![Proxies SOCKS5](assets/screenshots/btn72_proxy_socks5.png) |

| 🛡️ Auto-Escudo SSL (`#73`) | 🧹 DiskMaster SSD (`#74`) |
| :---: | :---: |
| ![Auto-Escudo SSL](assets/screenshots/btn73_ssl_studio.png) | ![DiskMaster SSD](assets/screenshots/btn74_diskmaster.png) |

| 🛡️ Integridad SHA-256 (`#77`) | 🐳 Docker Studio PRO (`#78`) |
| :---: | :---: |
| ![Integridad SHA-256](assets/screenshots/btn77_fileshield.png) | ![Docker Studio PRO](assets/screenshots/btn78_docker_pro.png) |

| ⚡ TurboNet TCP BBR (`#79`) | 🔄 GitSync Multi-Repo (`#81`) |
| :---: | :---: |
| ![TurboNet TCP BBR](assets/screenshots/btn79_turbonet.png) | ![GitSync Multi-Repo](assets/screenshots/btn81_gitsync.png) |

| 💳 Cuota Oracle Cloud (`#85`) | 🔔 Alertas SSH LoginGuard (`#89`) |
| :---: | :---: |
| ![Cuota Oracle Cloud](assets/screenshots/btn85_oci_quota.png) | ![Alertas SSH LoginGuard](assets/screenshots/btn89_loginguard.png) |

| 🧬 Clonador Multi-Bot (`#90`) | 📊 Vincel htop (`#92`) |
| :---: | :---: |
| ![Clonador Multi-Bot](assets/screenshots/btn90_multibot.png) | ![Vincel htop](assets/screenshots/btn92_vincel_htop.png) |

| ⚡ QuickTunnel CF (`#93`) | 🧹 Purgador Caché WA (`#95`) |
| :---: | :---: |
| ![QuickTunnel CF](assets/screenshots/btn93_quicktunnel.png) | ![Purgador Caché WA](assets/screenshots/btn95_waclean.png) |

| 🌐 DNS Turbo Switch (`#96`) | 🔑 Oracle Cloud Root Pass (`#97`) |
| :---: | :---: |
| ![DNS Turbo Switch](assets/screenshots/btn96_dnsturbo.png) | ![Oracle Cloud Root Pass](assets/screenshots/btn97_ocipass.png) |
