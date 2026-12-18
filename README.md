# 🛡️ The Vincel Panel & Cryptographic License Guard

Sistema integral de administración para servidores VPS con gestión automatizada, generación de claves y validación criptográfica de licencias en tiempo real.

---

## ✨ Novedades Recientes
* **Validación Multi-Fuente en License Guard:** Soporte nativo y simultáneo para registros planos (`licencias.txt`), bases de datos SQLite (`.db`) y archivos `.json`.
* **Protección Anti-Clonación y Control de IP:** Vinculación automática por dirección IP pública (`bound_ip`), verificación de expiración por fecha exacta y alertas instantáneas vía Telegram ante intentos de uso no autorizado.
* **Compatibilidad Unificada (Estándar y VIP):** Soporte completo para claves `VINCEL-` y `VINCEL-VIP-` emitidas desde los bots de Telegram, WhatsApp y el panel web.
* **Alta Disponibilidad:** Servicio `vincel-lic-guard.service` optimizado con firmas HMAC-SHA256 y reinicio automático ante fallos.

---

## 🏗️ Arquitectura del Sistema
* **`lic_guard_server.py`**: Servidor HTTP de verificación criptográfica (`/v1/verify`) que valida claves, IPs y fechas de vigencia.
* **`vincel-lic-guard.service`**: Unidad `systemd` encargada de mantener el servidor Guard activo en segundo plano.
* **Bots & Panel Web**: Módulos de generación y venta automatizada sincronizados con el repositorio de licencias.

---

## ⚙️ Instalación y Gestión del Servicio

### Reiniciar o verificar el estado del Guard
```bash
systemctl daemon-reload
systemctl enable vincel-lic-guard.service
systemctl restart vincel-lic-guard.service
systemctl status vincel-lic-guard.service
```

### Consultar registros en tiempo real
```bash
journalctl -u vincel-lic-guard.service -f
```

---

## 🔒 Seguridad
* Las bases de datos de clientes y archivos de claves (`licencias.txt`, `*.db`, `.env`) están excluidos mediante `.gitignore` para proteger la privacidad de los usuarios.
