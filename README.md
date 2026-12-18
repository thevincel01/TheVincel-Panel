# 🛡️ The Vincel Panel — Cryptographic License Guard & VPS Manager

Sistema integral de administración para servidores VPS con gestión automatizada, generación de claves y validación criptográfica de licencias en tiempo real.

---

## 🚀 Novedades de la Última Versión

* **Motor de Validación Multi-Fuente (`lic_guard_server.py`):** Lectura simultánea y en tiempo real desde archivos estructurados (`licencias.txt`), bases de datos SQLite (`.db`) y registros `.json`, eliminando errores de sincronización entre el bot generador y el servidor validador.
* **Soporte Unificado para Licencias Estándar y VIP:** Activación inmediata sin conflictos para claves `VINCEL-` y `VINCEL-VIP-` generadas desde Telegram, WhatsApp o el panel web.
* **Control Estricto de IP y Expiración:** Vinculación automática a la IP pública del VPS cliente (`bound_ip`), verificación exacta de fecha y hora de vencimiento (`YYYY-MM-DD_HH:MM:SS`), y bloqueo inmediato de claves vencidas o no registradas.
* **Protección Anti-Clonación con Alertas Instantáneas:** Detección automática cuando una licencia intenta activarse desde una IP no autorizada, enviando notificación en tiempo real al administrador vía Telegram.
* **Seguridad Criptográfica y Alta Disponibilidad:** Respuestas firmadas con `HMAC-SHA256` en el endpoint `/v1/verify` y ejecución continua mediante `vincel-lic-guard.service` con reinicio automático.
* **Privacidad de Datos Protegida:** Exclusión automática de registros de clientes y credenciales mediante `.gitignore`.

---

## 📂 Archivos del Repositorio
* `assets`
* `banner.png`
* `binarios`
* `install.sh`
* `lic_guard_server.py`
* `menu1.jpg`
* `menu10.jpg`
* `menu11.jpg`
* `menu12.jpg`
* `menu13.jpg`
* `menu14.jpg`
* `menu15.jpg`
* `menu16.jpg`
* `menu17.jpg`
* `menu18.jpg`
* `menu19.jpg`
* `menu2.jpg`
* `menu20.jpg`
* `menu21.jpg`
* `menu22.jpg`
* `menu3.jpg`
* `menu4.jpg`
* `menu5.jpg`
* `menu6.jpg`
* `menu7.jpg`

---

## ⚙️ Gestión del Servicio License Guard

### Reiniciar y verificar el estado
```bash
systemctl daemon-reload
systemctl enable vincel-lic-guard.service
systemctl restart vincel-lic-guard.service
systemctl status vincel-lic-guard.service
```

### Monitorear activaciones y logs en vivo
```bash
journalctl -u vincel-lic-guard.service -f
```
