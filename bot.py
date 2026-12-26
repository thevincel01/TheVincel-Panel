import fcntl as _fcntl, sys as _sys
_lock_fp = open("/tmp/" + __file__.replace("/", "_") + ".lock", "w")
try:
    _fcntl.flock(_lock_fp, _fcntl.LOCK_EX | _fcntl.LOCK_NB)
except BlockingIOError:
    _sys.exit(0)
import os, sys, json, time, datetime, secrets, subprocess, requests

BOT_TOKEN = "9132751531:AAF1luGbilxvflP_Hhu7stBp4R8H7bApjqU"
ADMIN_ID = 902139704
API_URL = "https://api." + f"telegram.org/bot{BOT_TOKEN}"
STATE_FILE = "/tmp/vincel_admin_ui_state.json"

MAIN_INLINE_KB = {
    "inline_keyboard": [
        [{"text": "🔄 Respaldos y GitHub", "callback_data": "adm_gh_restore_menu"}],
        [{"text": "➕ Crear Licencia", "callback_data": "lic_create"}, {"text": "🟢 Clientes Activos", "callback_data": "lic_active_live"}],
        [{"text": "📋 Todas las Licencias", "callback_data": "lic_list"}, {"text": "🔄 Renovar Key", "callback_data": "lic_renew"}],
        [{"text": "🎟️ Cupones Tienda", "callback_data": "adm_coupons_menu"}, {"text": "🚫 Bloqueos IP", "callback_data": "adm_ipban_menu"}],
        [{"text": "📊 Finanzas & Ventas", "callback_data": "adm_finance_menu"}, {"text": "📣 Anuncio Global", "callback_data": "adm_broadcast_menu"}],
        [{"text": "🕵️ Auditoría Forense", "callback_data": "adm_forensics_menu"}, {"text": "🌍 Firewall GeoIP", "callback_data": "adm_geoip_menu"}],
        [{"text": "🌐 Nodos Remotos", "callback_data": "adm_nodes_menu"}, {"text": "🖥️ Panel Web", "callback_data": "adm_web_menu"}],
        [{"text": "📜 Logs & Servicios", "callback_data": "adm_logs_menu"}, {"text": "🤝 Resellers PRO", "callback_data": "adm_resellers_menu"}],
        [{"text": "⚡ Instalador 1-Clic", "callback_data": "adm_1click_menu"}, {"text": "🔌 Puertos VPS", "callback_data": "adm_ports_menu"}],
        [{"text": "🔐 Escudo SSH", "callback_data": "adm_ssh_shield"}, {"text": "🔌 Abrir Puerto (OCI)", "callback_data": "ssh_add_port"}],
        [{"text": "🧹 Limpiar RAM & Disco", "callback_data": "adm_deep_clean"}, {"text": "⏰ Tareas Programadas", "callback_data": "adm_cron_menu"}],
        [{"text": "📊 Tráfico & Conexiones", "callback_data": "adm_live_conn"}, {"text": "🎛️ Filtros WhatsApp", "callback_data": "adm_wa_grp_tog"}],
        [{"text": "🤖 Auto-Reply WA", "callback_data": "adm_wa_auto"}, {"text": "🚫 Bloquear Número WA", "callback_data": "adm_wa_blk"}],
        [{"text": "⭕ Ver Estados WA", "callback_data": "adm_wa_statuses"}, {"text": "📇 Contactos WA", "callback_data": "adm_wa_contacts"}],
        [{"text": "📢 Difusión Masiva WA", "callback_data": "adm_wa_bcast"}],
        [{"text": "🔔 Vencimientos & Cobros", "callback_data": "adm_exp_check"}, {"text": "📊 Reporte Contable CSV", "callback_data": "adm_csv_report"}],
        [{"text": "☁️ Crear VPS Oracle (Gratis)", "callback_data": "adm_oci_create_menu"}],
        [{"text": "📡 Control Módem / Router", "callback_data": "adm_modems_menu"}],
        [{"text": "🧾 Emitir Recibo", "callback_data": "adm_receipt_menu"}, {"text": "🧬 Integridad Archivos", "callback_data": "adm_fim_menu"}],
        [{"text": "📡 Ping & Red", "callback_data": "adm_net_ping"}, {"text": "💬 Enviar WhatsApp", "callback_data": "adm_wa_send"}],
        [{"text": "🏆 Top Referidos", "callback_data": "adm_refs_menu"}, {"text": "🚀 Publicar OTA GitHub", "callback_data": "adm_ota_push"}],
        [{"text": "🛡️ Centinela Omega", "callback_data": "open_centinela"}, {"text": "🩺 Salud VPS", "callback_data": "vps_health_menu"}],
        [{"text": "🛑 Detener Bots WA", "callback_data": "bots_stop_all"}, {"text": "▶️ Iniciar Bots WA", "callback_data": "bots_start_all"}]
    ]
}

def send_msg(cid, text, kb=None, remove_reply_kb=False):
    payload = {"chat_id": cid, "text": text, "parse_mode": "HTML"}
    if remove_reply_kb:
        payload["reply_markup"] = {"remove_keyboard": True}
    elif kb:
        payload["reply_markup"] = kb
    requests.post(f"{API_URL}/sendMessage", json=payload, timeout=15)

def ans_cb(cq_id, txt=""):
    requests.post(f"{API_URL}/answerCallbackQuery", json={"callback_query_id": cq_id, "text": txt}, timeout=10)

def set_state(st):
    if st: open(STATE_FILE, "w").write(st)
    elif os.path.exists(STATE_FILE): os.remove(STATE_FILE)

def get_state():
    return open(STATE_FILE).read().strip() if os.path.exists(STATE_FILE) else ""

def format_lics():
    today = datetime.date.today().isoformat()
    cards = []
    for path in ("/etc/thevincel/licencias.txt", "/root/github_release/licencias.txt"):
        if os.path.exists(path):
            for raw in open(path, encoding="utf-8", errors="ignore"):
                raw = raw.strip()
                if not raw or raw.startswith("#"): continue
                p = raw.split("|")
                k = p[0]
                ip = p[1] if len(p) > 1 else "ANY"
                exp = p[2].split("_")[0] if len(p) > 2 else "N/A"
                cli = p[3] if len(p) > 3 else "Cliente"
                st_icon = "🟢" if exp >= today else "🔴"
                cards.append(f"{st_icon} <code>{k}</code> — <b>{cli}</b>\n    🌐 IP: <code>{ip}</code> | 📅 Vence: <code>{exp}</code>")
            if cards: break
    if not cards:
        return "📭 No hay licencias registradas aún."
    return "\n\n".join(cards[:25]) + (f"\n\n<i>Mostrando 25 de {len(cards)} licencias</i>" if len(cards) > 25 else "")

def handle_cb(cb):
    data = cb.get("data", "")
    ans_cb(cb["id"])
    set_state("")

    if data in ("ghbkp_main", "ghbkp_vps2"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_restore as _vgr
        _vgr.start_job_with_progress(ADMIN_ID, "backup", "main" if data == "ghbkp_main" else "vps2")
        return
    if data in ("ghrst_main", "ghrst_vps2"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_restore as _vgr
        _vgr.start_job_with_progress(ADMIN_ID, "restore", "main" if data == "ghrst_main" else "vps2")
        return
    if data == "ghrst_cfg2":
        set_state("WAIT_GHRST_VPS2")
        return
    if data == "lic_menu":
        send_msg(ADMIN_ID, "👑 <b>THE VINCEL ADMIN PRO</b>\nPanel central de Licencias y Seguridad VPS:", MAIN_INLINE_KB)
    elif data in ("adm_ipban_menu", "adm_ipban_clear"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ip_ban as _vib
        note = (_vib.unban_all() + "\n\n") if data == "adm_ipban_clear" else ""
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Lista", "callback_data": "adm_ipban_menu"}, {"text": "🔓 Liberar Todas", "callback_data": "adm_ipban_clear"}], [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, note + _vib.get_bans_report(), kb)
    elif data in ("adm_web_menu", "adm_web_toggle"):
        if data == "adm_web_toggle":
            st_w = subprocess.run(["systemctl", "is-active", "vincel-web.service"], capture_output=True, text=True).stdout.strip()
            subprocess.run(["systemctl", "stop" if st_w == "active" else "start", "vincel-web.service"])
        st_now = subprocess.run(["systemctl", "is-active", "vincel-web.service"], capture_output=True, text=True).stdout.strip()
        badge = "🟢 EN LÍNEA" if st_now == "active" else "🔴 DETENIDO"
        kb = {"inline_keyboard": [[{"text": "🔄 Encender / Apagar Web", "callback_data": "adm_web_toggle"}], [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, f"🖥️ <b>PANEL WEB DASHBOARD PRO v20.3</b>\n\n📡 Estado: <b>{badge}</b>\n🔗 URL: <code>http://129.153.126.98:8899</code>\n🔐 Acceso: <i>Protegido con tu Contraseña Maestra SHA-256</i>", kb)
    elif data == "adm_nodes_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_multinode as _vmn
        kb = {"inline_keyboard": [
            [{"text": "➕ Agregar Nodo", "callback_data": "adm_node_add"}, {"text": "🚀 Actualizar Todos (OTA)", "callback_data": "adm_nodes_ota"}],
            [{"text": "🔄 Reiniciar Servicios", "callback_data": "adm_nodes_rst"}, {"text": "🗑️ Eliminar Nodo", "callback_data": "adm_node_del"}],
            [{"text": "🔄 Refrescar Salud", "callback_data": "adm_nodes_menu"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, _vmn.check_all_nodes_health(), kb)
    elif data == "adm_nodes_rst":
        send_msg(ADMIN_ID, "⏳ <i>Reiniciando servicios en todos los nodos conectados...</i>")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_multinode as _vmn
        kb = {"inline_keyboard": [[{"text": "🔙 Volver a Nodos", "callback_data": "adm_nodes_menu"}]]}
        send_msg(ADMIN_ID, _vmn.restart_all_nodes(), kb)
    elif data == "adm_node_del":
        set_state("WAIT_DEL_NODE")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_nodes_menu"}]]}
        send_msg(ADMIN_ID, "🗑️ <b>ELIMINAR NODO REMOTO</b>\n\nEnvía el <b>NOMBRE</b> del nodo que deseas borrar (ej. <code>CLIENTE1</code>):", kb)
    elif data == "adm_node_add":
        set_state("WAIT_ADD_NODE")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "adm_nodes_menu"}]]}
        send_msg(ADMIN_ID, "➕ <b>REGISTRAR NUEVO NODO REMOTO</b>\n\nEnvía los datos separados por barra vertical:\n<code>NOMBRE|IP|PUERTO|USUARIO|CLAVE</code>\n\n<i>Ejemplo:</i> <code>CLIENTE1|159.54.156.203|22|root|MiClaveSSH</code>", kb)
    elif data == "adm_nodes_ota":
        send_msg(ADMIN_ID, "⏳ <i>Desplegando actualización OTA en todos los nodos registrados...</i>")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_multinode as _vmn
        kb = {"inline_keyboard": [[{"text": "🔙 Volver a Nodos", "callback_data": "adm_nodes_menu"}]]}
        send_msg(ADMIN_ID, _vmn.ota_update_all_nodes(), kb)
    elif data == "adm_forensics_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_zero_trust as _vzt
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Registros", "callback_data": "adm_forensics_menu"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vzt.get_forensic_report(), kb)
    elif data in ("adm_geoip_menu", "adm_geoip_toggle"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_zero_trust as _vzt
        note = (_vzt.toggle_geoip() + "\n\n") if data == "adm_geoip_toggle" else ""
        kb = {"inline_keyboard": [[{"text": "🔄 Activar / Desactivar GeoIP", "callback_data": "adm_geoip_toggle"}], [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, note + _vzt.get_geoip_status(), kb)
    elif data.startswith("ban_now_"):
        target_ip = data.replace("ban_now_", "").strip()
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ip_ban as _vib
        ok_b = _vib.ban_ip(target_ip, "Bloqueo de Emergencia desde Alerta SSH")
        send_msg(ADMIN_ID, f"🚨 IP <code>{target_ip}</code> bloqueada inmediatamente." if ok_b else f"ℹ️ La IP <code>{target_ip}</code> ya estaba bloqueada o en lista blanca.")
    elif data == "adm_finance_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_billing_auto as _vba
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Reporte", "callback_data": "adm_finance_menu"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vba.get_financial_summary(), kb)
    elif data == "adm_broadcast_menu":
        set_state("WAIT_BROADCAST_MSG")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, "📣 <b>DIFUSIÓN MASIVA A CLIENTES DE TIENDA</b>\n\nEnvía ahora el mensaje o promoción que deseas transmitir a todos los usuarios:", kb)
    elif data == "adm_coupons_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_coupons as _vc
        set_state("WAIT_NEW_COUPON")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vc.list_coupons_text() + "\n\n➕ <b>Para crear un cupón nuevo</b>, envía ahora:\n<code>CODIGO|PORCENTAJE|USOS</code>\n<i>Ejemplo:</i> <code>VINCEL20|20|15</code>", kb)
    elif data == "vps_cloud_backup":
        send_msg(ADMIN_ID, "⏳ <i>Generando y cifrando bóveda AES-256...</i>")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_cloud_backup as _vcb
        ok, res_msg = _vcb.run_encrypted_backup("Manual desde The Vincel Admin PRO")
        kb = {"inline_keyboard": [[{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, res_msg, kb)
    elif data in ("vps_health_menu", "vps_health_clean"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_health_guard as _vhg
        note = ""
        if data == "vps_health_clean":
            _vhg.clean_cache()
            note = "✅ <i>Caché y memoria RAM optimizadas ahora mismo.</i>\n\n"
        kb = {"inline_keyboard": [
            [{"text": "🔄 Actualizar Métricas", "callback_data": "vps_health_menu"}, {"text": "🧹 Liberar RAM / Caché", "callback_data": "vps_health_clean"}],
            [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, note + _vhg.build_report(), kb)
    elif data == "lic_active_live":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import lic_live_telemetry as _llt
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar En Vivo", "callback_data": "lic_active_live"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _llt.get_active_clients_report(), kb)
    elif data == "adm_ports_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_affiliates_fw as _vaf
        set_state("WAIT_PORT_RULE")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vaf.get_open_ports_report(), kb)
    elif data == "adm_refs_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_affiliates_fw as _vaf
        kb = {"inline_keyboard": [[{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vaf.get_top_affiliates_admin(), kb)
    elif data == "adm_ota_push":
        set_state("WAIT_OTA_PUSH")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, "🚀 <b>PUBLICADOR INSTANTÁNEO OTA GITHUB</b>\n\nEnvía solo el <b>NÚMERO DE VERSIÓN</b> que deseas publicar (ej. <code>20.6</code>):", kb)
    elif data == "adm_net_ping":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_net_wa as _vnw
        kb = {"inline_keyboard": [[{"text": "🔄 Medir de Nuevo", "callback_data": "adm_net_ping"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vnw.get_network_report(), kb)
    elif data == "adm_wa_send":
        set_state("WAIT_WA_MSG")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, "💬 <b>ENVIAR MENSAJE POR WHATSAPP</b>\n\nEnvía el <b>NÚMERO</b> (con código de país) y el <b>MENSAJE</b> separados por barra vertical:\n<code>18095551234|Hola, tu licencia VIP ya está activa</code>", kb)
    elif data == "adm_receipt_menu":
        set_state("WAIT_RECEIPT_DATA")
        kb = {"inline_keyboard": [[{"text": "🔙 Cancelar / Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, "🧾 <b>GENERADOR DE COMPROBANTE OFICIAL</b>\n\nEnvía los datos separados por barra vertical:\n<code>CLIENTE|PLAN|MONTO_USD|SERIAL</code>\n\n<i>Ejemplo:</i> <code>JuanPerez|Plan VIP 30 Días|15.00|VINCEL-VIP-DITQOW</code>", kb)
    elif data in ("adm_fim_menu", "adm_fim_seal"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_invoice_fim as _vif
        note = (_vif.update_fim_baseline() + "\n\n") if data == "adm_fim_seal" else ""
        kb = {"inline_keyboard": [[{"text": "🔐 Sellar Línea Base SHA-256", "callback_data": "adm_fim_seal"}], [{"text": "🔄 Verificar Ahora", "callback_data": "adm_fim_menu"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, note + _vif.check_fim_report(), kb)
    elif data in ("adm_ssh_shield", "ssh_emg_open", "ssh_strict_on"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ssh_shield as _vss
        note = ""
        if data == "ssh_emg_open": note = _vss.emergency_ssh_unlock() + "\n\n"
        elif data == "ssh_strict_on": note = _vss.strict_ssh_mode() + "\n\n"
        kb = {"inline_keyboard": [
            [{"text": "🔓 Abrir SSH Emergencia", "callback_data": "ssh_emg_open"}, {"text": "🛡️ Modo Estricto", "callback_data": "ssh_strict_on"}],
            [{"text": "🔌 Abrir Puerto (OCI)", "callback_data": "ssh_add_port"}],
            [{"text": "🔄 Actualizar Estado", "callback_data": "adm_ssh_shield"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, note + _vss.get_ssh_shield_status(), kb)
    elif data == "ssh_add_port":
        kb = {"inline_keyboard": [
            [{"text": "🔐 Puerto SSH (Termius)", "callback_data": "pmode_SSH"}, {"text": "🌐 VPN / Web (TCP+UDP)", "callback_data": "pmode_VPN"}],
            [{"text": "⚡ Solo TCP", "callback_data": "pmode_TCP"}, {"text": "🎮 Solo UDP (Juegos/Voz)", "callback_data": "pmode_UDP"}],
            [{"text": "🚀 Rápido: 7300 UDP", "callback_data": "pquick_UDP_7300"}, {"text": "🚀 Rápido: 8080 VPN", "callback_data": "pquick_VPN_8080"}],
            [{"text": "📋 Ver Todos los Puertos (OCI + VPS)", "callback_data": "plist_all_oci_vps"}],
            [{"text": "🗑️ Cerrar Puerto (OCI + VPS)", "callback_data": "pclose_oci_menu"}],
            [{"text": "🔙 Volver al Menú", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, "🔌 <b>GESTOR INTELIGENTE DE PUERTOS (VPS + ORACLE CLOUD)</b>\n\nElige el <b>tipo de servicio</b> que deseas abrir o toca un acceso rápido:", kb)
    elif data.startswith("pmode_"):
        m_sel = data.split("_", 1)[1]
        set_state(f"WAIT_PORT_MODE:{m_sel}")
        names = {"SSH": "🔐 Puerto SSH (Termius)", "VPN": "🌐 VPN / Web (TCP + UDP)", "TCP": "⚡ Solo TCP", "UDP": "🎮 Solo UDP"}
        kb = {"inline_keyboard": [[{"text": "🔙 Cambiar Tipo de Puerto", "callback_data": "ssh_add_port"}]]}
        send_msg(ADMIN_ID, f"✏️ <b>Modo seleccionado:</b> {names.get(m_sel, m_sel)}\n\nEnvía ahora el <b>NÚMERO DE PUERTO</b> que deseas abrir (ej. <code>2222</code>, <code>8080</code> o <code>7300</code>):", kb)
    elif data.startswith("pquick_"):
        _, m_sel, p_num = data.split("_", 2)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ssh_shield as _vss
        kb = {"inline_keyboard": [[{"text": "🔌 Abrir Otro Puerto", "callback_data": "ssh_add_port"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vss.open_port_by_mode(m_sel, p_num), kb)
    elif data == "plist_all_oci_vps":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ssh_shield as _vss
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Lista", "callback_data": "plist_all_oci_vps"}, {"text": "➕ Abrir Puerto", "callback_data": "ssh_add_port"}], [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vss.get_combined_ports_report(), kb)
    elif data == "pclose_oci_menu":
        set_state("WAIT_CLOSE_OCI_PORT")
        kb = {"inline_keyboard": [[{"text": "🔙 Volver a Puertos", "callback_data": "ssh_add_port"}]]}
        send_msg(ADMIN_ID, "🗑️ <b>CERRAR PUERTO (ORACLE CLOUD + VPS)</b>\n\nEnvía el <b>NÚMERO DE PUERTO</b> que deseas cerrar y eliminar de Oracle Cloud y del VPS (ej. <code>8080</code> o <code>8022</code>):", kb)
    elif data == "adm_live_conn":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_port_cleaner_traffic as _vpct
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Monitor", "callback_data": "adm_live_conn"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vpct.get_live_connections_report(), kb)
    elif data == "adm_deep_clean":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_cleaner_cron as _vcc
        kb = {"inline_keyboard": [[{"text": "🔄 Limpiar de Nuevo", "callback_data": "adm_deep_clean"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vcc.run_deep_cleanup(), kb)
    elif data == "adm_cron_menu" or data.startswith("cron_tog_"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_cleaner_cron as _vcc
        if data.startswith("cron_tog_"):
            msg, kb = _vcc.toggle_cron_task(data.replace("cron_tog_", ""))
        else:
            msg, kb = _vcc.get_cron_menu_data()
        send_msg(ADMIN_ID, msg, kb)
    elif data in ("adm_wa_grp_tog", "wa_tog_groups", "wa_tog_news", "wa_tog_status"):
        flags = {
            "wa_tog_groups": "/etc/thevincel/wa_block_groups.flag",
            "wa_tog_news": "/etc/thevincel/wa_block_news.flag",
            "wa_tog_status": "/etc/thevincel/wa_block_status.flag",
        }
        if data in flags:
            fp = flags[data]
            if os.path.exists(fp): os.remove(fp)
            else: open(fp, "w").write("1")

        b_grp = os.path.exists(flags["wa_tog_groups"])
        b_new = os.path.exists(flags["wa_tog_news"])
        b_sta = os.path.exists(flags["wa_tog_status"])

        txt_msg = (
            f"🎛️ <b>CONTROL DE FILTROS WHATSAPP -> TELEGRAM</b>\n\n"
            f"Toca cada interruptor para <b>Permitir</b> o <b>Bloquear</b> en tiempo real:\n\n"
            f"👥 <b>Grupos (@g.us):</b> {'🔇 BLOQUEADOS' if b_grp else '🔊 PERMITIDOS'}\n"
            f"📢 <b>Canales (@newsletter):</b> {'🔇 BLOQUEADOS' if b_new else '🔊 PERMITIDOS'}\n"
            f"⭕ <b>Estados (status@broadcast):</b> {'🔇 BLOQUEADOS' if b_sta else '🔊 PERMITIDOS'}"
        )
        kb = {"inline_keyboard": [
            [{"text": f"{'🔇 Grupos: OFF' if b_grp else '🔊 Grupos: ON'}", "callback_data": "wa_tog_groups"}],
            [{"text": f"{'🔇 Canales: OFF' if b_new else '🔊 Canales: ON'}", "callback_data": "wa_tog_news"},
             {"text": f"{'🔇 Estados: OFF' if b_sta else '🔊 Estados: ON'}", "callback_data": "wa_tog_status"}],
            [{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, txt_msg, kb)
    elif data in ("adm_wa_auto", "wa_auto_tog", "wa_auto_add", "wa_auto_del"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_autoreply as _vwa
        flag_ar = "/etc/thevincel/wa_autoreply_enabled.flag"
        if data == "wa_auto_tog":
            if os.path.exists(flag_ar): os.remove(flag_ar)
            else: open(flag_ar, "w").write("1")
        elif data == "wa_auto_add":
            set_state("WAIT_WA_AUTO_ADD")
            send_msg(ADMIN_ID, "➕ <b>NUEVA AUTO-RESPUESTA WHATSAPP</b>\n\nEnvía la regla con el formato:\n<code>palabra | respuesta</code>\n\nEjemplo:\n<code>hola | ¡Hola! Bienvenido a The Vincel PRO</code>", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_wa_auto"}]]})
            return
        elif data == "wa_auto_del":
            set_state("WAIT_WA_AUTO_DEL")
            send_msg(ADMIN_ID, "🗑️ <b>ELIMINAR AUTO-RESPUESTA</b>\n\nEnvía la <b>palabra clave</b> exacta que deseas borrar (ej. <code>precio</code>):", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_wa_auto"}]]})
            return
        enabled = os.path.exists(flag_ar)
        rules = _vwa.load_rules()
        r_txt = "\n".join([f"• <code>{k}</code> ➡️ {v[:45]}..." for k, v in rules.items()]) or "• Sin reglas configuradas"
        msg = (
            f"🤖 <b>AUTO-RESPUESTAS INTELIGENTES WHATSAPP</b>\n\n"
            f"Estado Actual: {'🟢 <b>ACTIVO</b>' if enabled else '🔴 <b>APAGADO</b>'}\n\n"
            f"📋 <b>Reglas Activas ({len(rules)}):</b>\n{r_txt}"
        )
        kb = {"inline_keyboard": [
            [{"text": "🔴 Apagar Auto-Reply" if enabled else "🟢 Encender Auto-Reply", "callback_data": "wa_auto_tog"}],
            [{"text": "➕ Agregar Regla", "callback_data": "wa_auto_add"}, {"text": "🗑️ Borrar Regla", "callback_data": "wa_auto_del"}],
            [{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, msg, kb)
    elif data == "adm_wa_blk":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_autoreply as _vwa
        blk = _vwa.load_blocked()
        b_txt = ", ".join([f"<code>+{x}</code>" for x in blk]) if blk else "Ningún número bloqueado"
        set_state("WAIT_WA_BLK_NUM")
        kb = {"inline_keyboard": [[{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, f"🚫 <b>LISTA NEGRA WHATSAPP -> TELEGRAM</b>\n\nNúmeros silenciados actualmente:\n{b_txt}\n\n✏️ Envía un <b>número con código de país</b> para <b>Bloquearlo o Desbloquearlo</b> (ej. <code>18095551234</code>):", kb)
    elif data in ("adm_wa_statuses", "wast_clear") or data.startswith("wast_view_"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_status_vault as _vwsv
        if data == "wast_clear":
            send_msg(ADMIN_ID, _vwsv.clear_statuses(), {"inline_keyboard": [[{"text": "⭕ Ver Estados WA", "callback_data": "adm_wa_statuses"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
            return
        if data.startswith("wast_view_"):
            idx_v = int(data.split("_")[-1])
            ok, txt_fallback = _vwsv.send_status_to_telegram(idx_v, BOT_TOKEN, ADMIN_ID)
            if txt_fallback:
                send_msg(ADMIN_ID, txt_fallback, {"inline_keyboard": [[{"text": "⭕ Volver a Lista de Estados", "callback_data": "adm_wa_statuses"}]]})
            return
        msg_st, items_st = _vwsv.get_statuses_summary()
        rows = []
        row_cur = []
        for i in range(1, len(items_st) + 1):
            row_cur.append({"text": f"👁️ #{i}", "callback_data": f"wast_view_{i}"})
            if len(row_cur) == 4:
                rows.append(row_cur)
                row_cur = []
        if row_cur:
            rows.append(row_cur)
        rows.append([{"text": "🔍 Buscar por Número", "callback_data": "wast_lookup_num"}])
        rows.append([{"text": "🔄 Actualizar", "callback_data": "adm_wa_statuses"}, {"text": "🗑️ Vaciar Estados", "callback_data": "wast_clear"}])
        rows.append([{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}])
        send_msg(ADMIN_ID, msg_st, {"inline_keyboard": rows})
    elif data == "wast_lookup_num":
        set_state("WAIT_WA_STATUS_LOOKUP")
        send_msg(ADMIN_ID, "🔍 <b>BUSCAR ESTADOS & PERFIL POR NÚMERO</b>\n\nEnvía el <b>número con código de país</b> (ej. <code>18095551234</code>):", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_wa_statuses"}]]})
    elif data == "adm_wa_contacts":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_broadcast as _vwb
        kb = {"inline_keyboard": [[{"text": "📢 Enviar Difusión a Todos", "callback_data": "wa_bcast_all"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, _vwb.get_contacts_summary(), kb)
    elif data == "adm_wa_bcast":
        kb = {"inline_keyboard": [
            [{"text": "👥 Difundir a Toda la Agenda", "callback_data": "wa_bcast_all"}],
            [{"text": "📝 Difundir a Lista Manual", "callback_data": "wa_bcast_manual"}],
            [{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, "📢 <b>CENTRO DE DIFUSIÓN MASIVA WHATSAPP</b>\n\nElige a quién deseas enviar tu mensaje promocional o aviso (con pausa anti-bloqueo integrada):", kb)
    elif data == "wa_bcast_all":
        set_state("WAIT_WA_BCAST_ALL")
        send_msg(ADMIN_ID, "✍️ <b>DIFUSIÓN A TODA LA AGENDA</b>\n\nEscribe el <b>mensaje</b> que se enviará a todos tus contactos guardados en WhatsApp:", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_wa_bcast"}]]})
    elif data == "wa_bcast_manual":
        set_state("WAIT_WA_BCAST_MAN")
        send_msg(ADMIN_ID, "📝 <b>DIFUSIÓN A LISTA MANUAL</b>\n\nEnvía los números separados por coma seguidos de <code>|</code> y el mensaje.\n\nEjemplo:\n<code>18095551111, 18295552222 | 🔥 ¡Oferta VIP disponible hoy!</code>", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_wa_bcast"}]]})
    elif data in ("adm_exp_check", "adm_exp_notify"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_retention_finance as _vrf
        rep = _vrf.check_expiring_licenses(notify_clients=(data == "adm_exp_notify"))
        kb = {"inline_keyboard": [
            [{"text": "📲 Enviar Recordatorios WA Ahora", "callback_data": "adm_exp_notify"}],
            [{"text": "🔗 Vincular Teléfono a Licencia", "callback_data": "adm_bind_lic_wa"}],
            [{"text": "🔄 Actualizar", "callback_data": "adm_exp_check"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, rep, kb)
    elif data == "adm_csv_report":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_retention_finance as _vrf
        rep = _vrf.generate_accounting_csv_and_send(BOT_TOKEN, ADMIN_ID)
        send_msg(ADMIN_ID, rep, {"inline_keyboard": [[{"text": "🔙 Volver al Menú Principal", "callback_data": "lic_menu"}]]})
    elif data == "adm_bind_lic_wa":
        set_state("WAIT_BIND_LIC_WA")
        send_msg(ADMIN_ID, "🔗 <b>VINCULAR WHATSAPP A LICENCIA</b>\n\nEnvía la <b>Licencia</b> y el <b>Teléfono con código de país</b> separados por <code>|</code>:\n\nEjemplo:\n<code>VINCEL-AJN49E | 18095551234</code>", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_exp_check"}]]})
    elif data == "adm_oci_create_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        st_txt = _voc.get_free_tier_status()
        kb = {"inline_keyboard": [
            [{"text": "⚡ Crear AMD Micro Gratis (1 OCPU / 1GB)", "callback_data": "oci_mk_E2_MICRO"}],
            [{"text": "🦾 Crear ARM Gratis (1 OCPU / 6GB)", "callback_data": "oci_mk_A1_1OCPU"}],
            [{"text": "🦾 Crear ARM Potente Gratis (2 OCPU / 12GB)", "callback_data": "oci_mk_A1_2OCPU"}],
            [{"text": "🖥️ Ver Mis Instancias OCI", "callback_data": "adm_oci_list_inst"}, {"text": "⚡ Control Energía VPS", "callback_data": "adm_oci_power"}],
            [{"text": "👥 Cuentas Clientes OCI", "callback_data": "adm_oci_clients"}],
            [{"text": "🤖 Auto-Cazador OCI", "callback_data": "adm_oci_hunter"}],
            [{"text": "🔄 Actualizar Cupo Gratis", "callback_data": "adm_oci_create_menu"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, st_txt, kb)
    elif data.startswith("oci_mk_"):
        prof = data.replace("oci_mk_", "")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        import threading as _th, json as _js
        u_send = "https://api." + f"telegram.org/bot{BOT_TOKEN}/sendMessage"
        init_txt = _voc._render_progress(5, ["Iniciando asistente de aprovisionamiento OCI..."])
        r_m = subprocess.run(["curl", "-s", "--http1.1", "-X", "POST", u_send, "-H", "Content-Type: application/json", "-d", _js.dumps({"chat_id": ADMIN_ID, "text": init_txt, "parse_mode": "HTML"})], capture_output=True, text=True)
        mid = _js.loads(r_m.stdout or "{}").get("result", {}).get("message_id")
        _th.Thread(target=_voc.launch_free_instance_live, args=(prof, BOT_TOKEN, ADMIN_ID, mid), daemon=True).start()
    elif data == "adm_oci_list_inst":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        rep_li = _voc.list_all_oci_instances()
        kb = {"inline_keyboard": [[{"text": "🔄 Actualizar Lista", "callback_data": "adm_oci_list_inst"}, {"text": "➕ Crear VPS", "callback_data": "adm_oci_create_menu"}], [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, rep_li, kb)
    elif data in ("adm_oci_hunter", "oci_hunter_tog", "oci_hunter_now", "oci_hunter_custom") or data.startswith("oci_hint_"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc, threading as _th
        if data == "oci_hunter_custom":
            set_state("WAIT_OCI_HUNTER_MIN")
            send_msg(ADMIN_ID, "⏱️ <b>INTERVALO PERSONALIZADO AUTO-CAZADOR</b>\n\nEnvía cada cuántos <b>minutos</b> quieres que intente crear la instancia (ej. <code>2</code>, <code>4</code> o <code>15</code>):", {"inline_keyboard": [[{"text": "🔙 Cancelar", "callback_data": "adm_oci_hunter"}]]})
            return
        if data.startswith("oci_hint_"):
            _voc.set_hunter_interval_min(data.split("_")[-1])
        elif data == "oci_hunter_tog":
            if os.path.exists(_voc.HUNTER_FLAG):
                os.remove(_voc.HUNTER_FLAG)
            else:
                open(_voc.HUNTER_FLAG, "w").write("1")
                _th.Thread(target=_voc.run_hunter_cycle, args=(BOT_TOKEN, ADMIN_ID), daemon=True).start()
        elif data == "oci_hunter_now":
            open(_voc.HUNTER_FLAG, "w").write("1")
            _th.Thread(target=_voc.run_hunter_cycle, args=(BOT_TOKEN, ADMIN_ID), daemon=True).start()
        is_on = os.path.exists(_voc.HUNTER_FLAG)
        cur_m = _voc.get_hunter_interval_min()
        kb = {"inline_keyboard": [
            [{"text": f"🛑 Detener Auto-Cazador" if is_on else f"🟢 Encender ({cur_m} min)", "callback_data": "oci_hunter_tog"}],
            [{"text": f"{'✅ ' if cur_m==2 else ''}2 min", "callback_data": "oci_hint_2"},
             {"text": f"{'✅ ' if cur_m==3 else ''}3 min", "callback_data": "oci_hint_3"},
             {"text": f"{'✅ ' if cur_m==5 else ''}5 min", "callback_data": "oci_hint_5"},
             {"text": f"{'✅ ' if cur_m==10 else ''}10 min", "callback_data": "oci_hint_10"}],
            [{"text": "✏️ Otro Tiempo (min)", "callback_data": "oci_hunter_custom"}, {"text": "⚡ Probar Ahora", "callback_data": "oci_hunter_now"}],
            [{"text": "🔄 Ver Bitácora", "callback_data": "adm_oci_hunter"}, {"text": "🔙 VPS Oracle", "callback_data": "adm_oci_create_menu"}]
        ]}
        send_msg(ADMIN_ID, _voc.get_hunter_status(), kb)
    elif data == "adm_oci_power":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        txt_pw, rows_pw = _voc.get_oci_power_menu()
        rows_pw.append([{"text": "🔄 Actualizar Estado", "callback_data": "adm_oci_power"}, {"text": "🔙 VPS Oracle", "callback_data": "adm_oci_create_menu"}])
        send_msg(ADMIN_ID, txt_pw, {"inline_keyboard": rows_pw})
    elif data.startswith("ocipwr_"):
        _, act_p, idx_p = data.split("_", 2)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        res_pw = _voc.execute_oci_power_action(act_p, idx_p)
        send_msg(ADMIN_ID, res_pw, {"inline_keyboard": [[{"text": "⚡ Volver a Control Energía", "callback_data": "adm_oci_power"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
    elif data == "adm_oci_clients":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        txt_mc, rows_mc = _voc.list_oci_accounts_menu()
        send_msg(ADMIN_ID, txt_mc, {"inline_keyboard": rows_mc})
    elif data.startswith("ocisel_"):
        al = data.replace("ocisel_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        _voc.set_active_oci_account(al)
        txt_mc, rows_mc = _voc.list_oci_accounts_menu()
        send_msg(ADMIN_ID, txt_mc, {"inline_keyboard": rows_mc})
    elif data == "oci_add_client":
        set_state("WAIT_OCI_STEP1_NAME")
        send_msg(ADMIN_ID, "➕ <b>ASISTENTE CUENTA CLIENTE OCI (Paso 1 de 3)</b>\n\n✏️ Escribe el <b>Nombre o Alias</b> del cliente (ej. <code>Cliente1</code> o <code>PedroVPS</code>):", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "adm_oci_clients"}]]})
    elif data.startswith("ociren_"):
        idx_r = data.split("_", 1)[1]
        open("/tmp/oci_rename_idx.txt", "w").write(idx_r)
        set_state("WAIT_OCI_RENAME")
        send_msg(ADMIN_ID, f"✏️ <b>RENOMBRAR INSTANCIA #{idx_r}</b>\n\nEscribe el <b>nuevo nombre</b> para esta VPS (ej. <code>VPS-Mexico-PRO</code>):", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "adm_oci_power"}]]})
    elif data == "adm_modems_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        t_m, r_m = _vmc.get_modems_menu()
        send_msg(ADMIN_ID, t_m, {"inline_keyboard": r_m})
    elif data == "mdm_add":
        set_state("WAIT_MDM_ADD")
    elif data.startswith("mdm_stat_"):
        al = data.replace("mdm_stat_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
    elif data.startswith("mdm_reb_"):
        al = data.replace("mdm_reb_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
    elif data.startswith("mdm_dev_"):
        al = data.replace("mdm_dev_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
    elif data.startswith("mdm_agt_"):
        al = data.replace("mdm_agt_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
    elif data.startswith("mdm_del_"):
        al = data.replace("mdm_del_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        db = _vmc.load_modems()
        db.pop(al, None)
        _vmc.save_modems(db)
        t_m, r_m = _vmc.get_modems_menu()
        send_msg(ADMIN_ID, t_m, {"inline_keyboard": r_m})
    elif data == "adm_gh_restore_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_restore as _vgr
        t_g, kb_g = _vgr.get_restore_menu()
        send_msg(ADMIN_ID, t_g, {"inline_keyboard": kb_g})
        _vgr.save_vps2_creds(ip2, pw2)
        t_g, kb_g = _vgr.get_restore_menu()
        send_msg(cid, f"✅ Segunda VPS vinculada (<code>{ip2}</code>).\n\n" + t_g, {"inline_keyboard": kb_g})
        return

    if low in ("/start", "/licencias", "/menu"):
        set_state("")
        send_msg(cid, "✨ Interfaz actualizada.", remove_reply_kb=True)
        send_msg(cid, "👑 <b>THE VINCEL ADMIN PRO</b>\nPanel central de Licencias y Seguridad VPS:", MAIN_INLINE_KB)
        return

    if low in ("/centinela", "!centinela", "/sentinel"):
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import centinela_clean_mod as _ccm
        _ccm.send_html(BOT_TOKEN, str(cid), "🛡️ <b>CENTINELA OMEGA — PANEL DE CONTROL</b>\nSelecciona una acción:")
        return

    if st == "WAIT_PORT":
        set_state("")
        p_num = txt.strip()
        if p_num.isdigit() and 1 <= int(p_num) <= 65535:
            subprocess.run(f"ufw allow {p_num} >/dev/null 2>&1; iptables -I INPUT -p tcp --dport {p_num} -j ACCEPT >/dev/null 2>&1; iptables -I INPUT -p udp --dport {p_num} -j ACCEPT >/dev/null 2>&1", shell=True)
            send_msg(cid, f"✅ Puerto <b>{p_num}</b> (TCP/UDP) abierto en UFW e IPTables.", MAIN_INLINE_KB)
        else:
            send_msg(cid, "⚠️ Puerto inválido. Ingresa un número entre 1 y 65535.", MAIN_INLINE_KB)
        return

    if st == "WAIT_PORT_RULE":
        set_state("")
        parts = [x.strip() for x in txt.split("|")]
        if len(parts) == 2:
            sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
            import vincel_affiliates_fw as _vaf
            send_msg(cid, _vaf.manage_port_rule(parts[0], parts[1]), MAIN_INLINE_KB)
        else:
            send_msg(cid, "⚠️ Formato inválido. Usa: <code>ABRIR|8080</code> o <code>CERRAR|8080</code>", MAIN_INLINE_KB)
        return

    if st == "WAIT_OTA_PUSH":
        set_state("")
        ver_in = txt.strip().lstrip("v").split("|")[0].strip()
        if not ver_in or not any(c.isdigit() for c in ver_in):
            send_msg(cid, "⚠️ Versión inválida. Escribe un número como <code>20.6</code>.", MAIN_INLINE_KB)
            return
        send_msg(cid, f"⏳ <i>Empaquetando y subiendo versión <b>v{ver_in}</b> a GitHub...</i>")
        _res = subprocess.run(["/usr/local/bin/vincel-ota-push", ver_in, "--auto"], capture_output=True, text=True, timeout=120)
        _lines = [l.strip() for l in (_res.stdout or "").splitlines() if "✅" in l or "🚀" in l or "❌" in l]
        if _res.returncode == 0 and _lines:
            _report = "\n".join(_lines)
            send_msg(cid, f"🎉 <b>¡SUBIDA A GITHUB COMPLETADA (v{ver_in})!</b>\n\n{_report}\n\n🔗 <i>Repositorio sincronizado al 100%.</i>", MAIN_INLINE_KB)
        else:
            _err = (_res.stderr or _res.stdout or "Error desconocido")[-300:]
            send_msg(cid, f"❌ <b>Error al subir a GitHub:</b>\n<code>{_err}</code>", MAIN_INLINE_KB)
        return

    if st == "WAIT_WA_MSG":
        set_state("")
        parts = [x.strip() for x in txt.split("|", 1)]
        if len(parts) == 2 and parts[0] and parts[1]:
            sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
            import vincel_net_wa as _vnw
            send_msg(cid, _vnw.queue_whatsapp_msg(parts[0], parts[1]), MAIN_INLINE_KB)
        else:
            send_msg(cid, "⚠️ Formato inválido. Usa: <code>18095551234|Mensaje</code>", MAIN_INLINE_KB)
        return

    if st == "WAIT_RECEIPT_DATA":
        set_state("")
        parts = [x.strip() for x in txt.split("|")]
        if len(parts) == 4:
            sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
            import vincel_invoice_fim as _vif
            send_msg(cid, _vif.generate_receipt(parts[0], parts[1], parts[2], parts[3]), MAIN_INLINE_KB)
        else:
            send_msg(cid, "⚠️ Formato inválido. Usa: <code>CLIENTE|PLAN|MONTO|SERIAL</code>", MAIN_INLINE_KB)
        return

    if st.startswith("WAIT_PORT_MODE:") or st == "WAIT_NEW_SSH_PORT":
        m_sel = st.split(":", 1)[1] if ":" in st else "SSH"
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ssh_shield as _vss
        kb = {"inline_keyboard": [[{"text": "🔌 Abrir Otro Puerto", "callback_data": "ssh_add_port"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(cid, _vss.open_port_by_mode(m_sel, txt), kb)
        return

    if st == "WAIT_CLOSE_OCI_PORT":
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_port_cleaner_traffic as _vpct
        kb = {"inline_keyboard": [[{"text": "📋 Ver Puertos Restantes", "callback_data": "plist_all_oci_vps"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(cid, _vpct.close_port_everywhere(txt), kb)
        return

    if st in ("WAIT_WA_AUTO_ADD", "WAIT_WA_AUTO_DEL", "WAIT_WA_BLK_NUM"):
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_autoreply as _vwa
        if st == "WAIT_WA_AUTO_ADD":
            res = _vwa.add_autoreply_rule(txt)
            kb = {"inline_keyboard": [[{"text": "🤖 Volver a Auto-Reply", "callback_data": "adm_wa_auto"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]}
        elif st == "WAIT_WA_AUTO_DEL":
            res = _vwa.delete_autoreply_rule(txt)
            kb = {"inline_keyboard": [[{"text": "🤖 Volver a Auto-Reply", "callback_data": "adm_wa_auto"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]}
        else:
            res = _vwa.toggle_block_number(txt)
            kb = {"inline_keyboard": [[{"text": "🚫 Lista Negra WA", "callback_data": "adm_wa_blk"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]}
        send_msg(cid, res, kb)
        return

    if st == "WAIT_WA_STATUS_LOOKUP":
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_status_vault as _vwsv
        res = _vwsv.lookup_number_statuses_and_profile(txt, BOT_TOKEN, ADMIN_ID)
        send_msg(cid, res, {"inline_keyboard": [[{"text": "⭕ Volver a Estados WA", "callback_data": "adm_wa_statuses"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
        return

    if st in ("WAIT_WA_BCAST_ALL", "WAIT_WA_BCAST_MAN"):
        mode_bc = st
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_wa_broadcast as _vwb
        send_msg(cid, "⏳ <i>Iniciando envío masivo con pausa anti-ban... Te avisaré al terminar.</i>", None)
        if mode_bc == "WAIT_WA_BCAST_ALL":
            res = _vwb.send_wa_broadcast(txt)
        else:
            if "|" not in txt:
                res = "⚠️ Formato inválido. Usa: <code>num1, num2 | mensaje</code>"
            else:
                nums_part, msg_part = txt.split("|", 1)
                res = _vwb.send_wa_broadcast(msg_part, nums_part)
        send_msg(cid, res, {"inline_keyboard": [[{"text": "📢 Difusión Masiva WA", "callback_data": "adm_wa_bcast"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
        return

    if st == "WAIT_BIND_LIC_WA":
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_retention_finance as _vrf
        send_msg(cid, _vrf.bind_phone_to_license(txt), {"inline_keyboard": [[{"text": "🔔 Volver a Vencimientos", "callback_data": "adm_exp_check"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
        return

    if st == "WAIT_OCI_HUNTER_MIN":
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        ok_m, msg_m = _voc.set_hunter_interval_min(txt)
        send_msg(cid, msg_m, {"inline_keyboard": [[{"text": "🤖 Volver a Auto-Cazador OCI", "callback_data": "adm_oci_hunter"}]]})
        return

    if st in ("WAIT_OCI_STEP1_NAME", "WAIT_OCI_STEP2_CFG", "WAIT_OCI_STEP3_PEM"):
        import json as _js
        tmp_f = "/tmp/oci_wizard_draft.json"
        draft = _js.load(open(tmp_f)) if os.path.exists(tmp_f) else {}
        kb_cancel = {"inline_keyboard": [[{"text": "❌ Cancelar Registro", "callback_data": "adm_oci_clients"}]]}

        if st == "WAIT_OCI_STEP1_NAME":
            alias = "".join(c for c in txt.strip() if c.isalnum() or c in ("-", "_"))
            if not alias:
                send_msg(cid, "⚠️ Nombre inválido. Usa solo letras o números (ej. <code>Cliente1</code>):", kb_cancel)
                return
            draft = {"alias": alias}
            open(tmp_f, "w").write(_js.dumps(draft))
            set_state("WAIT_OCI_STEP2_CFG")
            send_msg(cid, f"✅ Cliente: <b>{alias}</b>\n\n📋 <b>Paso 2 de 3:</b> Pega ahora el <b>Bloque de Configuración OCI</b> (<code>[DEFAULT] user=... fingerprint=... tenancy=... region=...</code>):", kb_cancel)
            return

        if st == "WAIT_OCI_STEP2_CFG":
            if "tenancy=" not in txt or "user=" not in txt:
                send_msg(cid, "⚠️ Faltan datos en la configuración. Asegúrate de pegar completo el texto que incluye <code>user=...</code>, <code>fingerprint=...</code>, <code>tenancy=...</code> y <code>region=...</code>:", kb_cancel)
                return
            draft["cfg"] = txt.strip()
            open(tmp_f, "w").write(_js.dumps(draft))
            set_state("WAIT_OCI_STEP3_PEM")
            send_msg(cid, f"✅ Configuración guardada para <b>{draft.get('alias')}</b>.\n\n🔑 <b>Paso 3 de 3:</b> Pega ahora el contenido completo de la <b>Llave Privada (.pem)</b> (<code>-----BEGIN PRIVATE KEY----- ...</code>):", kb_cancel)
            return

        if st == "WAIT_OCI_STEP3_PEM":
            set_state("")
            sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
            import vincel_oci_creator as _voc
            ok_c, res_c = _voc.save_client_oci_account(draft.get("alias", ""), draft.get("cfg", ""), txt.strip())
            if os.path.exists(tmp_f): os.remove(tmp_f)
            kb_done = {"inline_keyboard": [[{"text": "⚡ Control Energía VPS", "callback_data": "adm_oci_power"}, {"text": "👥 Cuentas OCI", "callback_data": "adm_oci_clients"}]]}
            send_msg(cid, res_c, kb_done)
            return
    if st == "WAIT_OCI_RENAME":
        set_state("")
        idx_r = open("/tmp/oci_rename_idx.txt").read().strip() if os.path.exists("/tmp/oci_rename_idx.txt") else "1"
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_oci_creator as _voc
        res_r = _voc.rename_oci_instance(idx_r, txt.strip())
        send_msg(cid, res_r, {"inline_keyboard": [[{"text": "⚡ Volver a Control Energía", "callback_data": "adm_oci_power"}, {"text": "🔙 Menú", "callback_data": "lic_menu"}]]})
        return

    if st == "WAIT_MDM_ADD":
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        p = txt.strip().split()
        if len(p) >= 6 and p[2].lower() == "ssh":
            _, r_add = _vmc.register_modem(p[0], p[1], "ssh", p[3], p[4], p[5])
        elif len(p) >= 3 and p[2].lower() == "linkzone2":
            w_pw = p[3] if len(p) >= 4 else "admin"
            _, r_add = _vmc.register_modem(p[0], p[1], "linkzone2", web_pass=w_pw)
        elif len(p) >= 2:
            _, r_add = _vmc.register_modem(p[0], p[1], "agent")
        else:
            r_add = "⚠️ Formato inválido. Envía: <code>LinkZone2 192.168.1.1 linkzone2 TuClaveAdmin</code>"
        return

    if txt.strip() == "🔄 Respaldos y GitHub":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_restore as _vgr
        t_g, kb_g = _vgr.get_restore_menu()
        send_msg(cid, t_g, {"inline_keyboard": kb_g})
        return

        _vgr.save_vps2_creds(ip2, pw2)
        t_g, kb_g = _vgr.get_restore_menu()
        send_msg(cid, f"✅ Segunda VPS vinculada (<code>{ip2}</code>).\n\n" + t_g, {"inline_keyboard": kb_g})
        return

    if st == "WAIT_CREATE":
        set_state("")
        parts = txt.split()
        days = int(parts[0]) if parts and parts[0].isdigit() else 30
        label = parts[1] if len(parts) > 1 else "Cliente"
        key = f"VINCEL-{secrets.token_hex(3).upper()}"
        exp = (datetime.date.today() + datetime.timedelta(days=days)).isoformat()
        line = f"{key}|ANY|{exp}|{label}\n"
        for lp in ("/etc/thevincel/licencias.txt", "/root/github_release/licencias.txt"):
            if os.path.exists(os.path.dirname(lp)): open(lp, "a", encoding="utf-8").write(line)
        send_msg(cid, f"✅ <b>LICENCIA GENERADA</b>\n\n🔑 Key: <code>{key}</code>\n👤 Cliente: <b>{label}</b>\n📅 Vence: <code>{exp}</code> ({days} días)", MAIN_INLINE_KB)
        return

    if st == "WAIT_RENEW":
        set_state("")
        parts = txt.split()
        if len(parts) >= 2 and parts[1].isdigit():
            k_target, add_d = parts[0].strip().upper(), int(parts[1])
            updated = False
            for lp in ("/etc/thevincel/licencias.txt", "/root/github_release/licencias.txt"):
                if os.path.exists(lp):
                    new_lines = []
                    for l in open(lp, encoding="utf-8"):
                        if l.startswith(k_target + "|"):
                            p = l.strip().split("|")
                            cur = p[2].split("_")[0] if len(p) > 2 else ""
                            base = datetime.date.fromisoformat(cur) if "-" in cur else datetime.date.today()
                            if base < datetime.date.today(): base = datetime.date.today()
                            p[2] = (base + datetime.timedelta(days=add_d)).isoformat()
                            new_lines.append("|".join(p) + "\n")
                            updated = True
                        else:
                            new_lines.append(l)
                    open(lp, "w", encoding="utf-8").writelines(new_lines)
            send_msg(cid, f"✅ Licencia <code>{k_target}</code> renovada (+{add_d} días)." if updated else f"⚠️ Key <code>{k_target}</code> no encontrada.", MAIN_INLINE_KB)
        else:
            send_msg(cid, "⚠️ Formato: <code>VINCEL-XXXXXX 30</code>", MAIN_INLINE_KB)
        return

    if st == "WAIT_REVOKE":
        set_state("")
        parts = txt.strip().upper().split()
        is_reset = len(parts) == 2 and parts[0] == "RESET"
        k_target = parts[1] if is_reset else parts[0]
        done = False
        for lp in ("/etc/thevincel/licencias.txt", "/root/github_release/licencias.txt"):
            if os.path.exists(lp):
                new_lines = []
                for l in open(lp, encoding="utf-8"):
                    if l.startswith(k_target + "|"):
                        done = True
                        if is_reset:
                            p = l.strip().split("|")
                            if len(p) > 1: p[1] = "ANY"
                            new_lines.append("|".join(p) + "\n")
                    else:
                        new_lines.append(l)
                open(lp, "w", encoding="utf-8").writelines(new_lines)
        msg_ok = f"🔓 IP liberada (ANY) para <code>{k_target}</code>." if is_reset else f"🗑️ Licencia <code>{k_target}</code> revocada."
        send_msg(cid, msg_ok if done else f"⚠️ Key <code>{k_target}</code> no encontrada.", MAIN_INLINE_KB)
        return

    send_msg(cid, "👑 <b>THE VINCEL ADMIN PRO</b>\nUsa los botones del panel:", MAIN_INLINE_KB)

def main():
    offset = 0
    print("The Vincel Admin PRO (Inline UI) iniciado...", flush=True)
    while True:
        try:
            r = requests.get(f"{API_URL}/getUpdates", params={"timeout": 20, "offset": offset, "allowed_updates": '["message","callback_query"]'}, timeout=25).json()
            for item in r.get("result", []):
                offset = item["update_id"] + 1
                if "callback_query" in item and item["callback_query"].get("from", {}).get("id") == ADMIN_ID:
                    handle_cb(item["callback_query"])
                elif "message" in item and item["message"].get("from", {}).get("id") == ADMIN_ID and item["message"].get("text"):
                    handle_text(item["message"]["chat"]["id"], item["message"]["text"])
        except Exception as e:
            print("Polling err:", e, flush=True)
            time.sleep(3)

if __name__ == "__main__":
    main()
