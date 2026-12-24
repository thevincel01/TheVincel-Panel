#!/usr/bin/env bash
set -e
echo "🚀 Desplegando Suite Completa TheVincel PRO (Bóveda 10 VPS + AI Doctor + CLI)..."
chattr -i /root/licencias_api/bot.py /etc/thevincel/*.py /usr/local/bin/vincel-vault /usr/local/bin/vincel-doctor 2>/dev/null || true
mkdir -p /etc/thevincel /root/licencias_api /root/vault_exports

cat << 'EOF_V_MOD' > /etc/thevincel/vincel_gh_vault.py
#!/usr/bin/env python3
import os, re, sys, json, time, base64, tarfile, zipfile, shutil, urllib.request, urllib.parse, subprocess, threading
from datetime import datetime

REPO = "thevincel01/TheVincel-Panel"
ENV_FILE = "/etc/thevincel/tg_bot.env"
VPS_LIST_CFG = "/etc/thevincel/vps_vault_nodes.json"
SCOPE_CFG = "/etc/thevincel/gh_vault_scope.json"
_BOT_TOK_VAL = ""

MODULES_DEF = [
    ("core", "1. Básico: Panel Admin & AI Doctor"),
    ("wa_code", "2. Puente WhatsApp & Temas en Vivo"),
    ("adv_code", "3. Avanzado: Oracle Cloud & Módems"),
    ("db_cfg", "4. Base de Datos Licencias & Configs"),
    ("env_sys", "5. Credenciales .env, SSH & Systemd"),
    ("wa_sess", "6. Sesión Activa WhatsApp (Sin QR)")
]

def bind_token(t):
    global _BOT_TOK_VAL
    _BOT_TOK_VAL = str(t or "").strip()

def _env():
    d = {}
    if os.path.exists(ENV_FILE):
        for l in open(ENV_FILE, encoding="utf-8", errors="ignore"):
            if "=" in l and not l.strip().startswith("#"):
                k, v = l.split("=", 1)
                d[k.strip()] = v.strip().strip('"').strip("'")
    return d

def _get_bot_token():
    e = _env()
    tok = _BOT_TOK_VAL or e.get("BOT_TOKEN") or e.get("LIC_BOT_TOKEN") or ""
    if not tok and os.path.exists("/root/licencias_api/bot.py"):
        m = re.search(r'BOT_TOKEN\s*=\s*["\']([^"\']+)["\']', open("/root/licencias_api/bot.py", encoding="utf-8", errors="ignore").read())
        if m:
            tok = m.group(1)
    return tok

def _tg(method, payload):
    btok = _get_bot_token()
    if not btok:
        return {}
    url = "https://api." + "telegram" + f".org/bot{btok}/{method}"
    data = urllib.parse.urlencode(payload).encode("utf-8")
    try:
        with urllib.request.urlopen(urllib.request.Request(url, data=data), timeout=15) as r:
            return json.loads(r.read().decode("utf-8"))
    except Exception:
        return {}

def _gh(filename, method="GET", payload=None):
    tok = _env().get("GH_TOKEN", "")
    url = "https://api." + "github" + f".com/repos/{REPO}/contents/{filename}"
    h = {"Authorization": f"token {tok}", "Accept": "application/vnd.github.v3+json", "User-Agent": "TheVincel-VaultPro"}
    data = json.dumps(payload).encode("utf-8") if payload else None
    if data:
        h["Content-Type"] = "application/json"
    with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=h, method=method), timeout=50) as r:
        return json.loads(r.read().decode("utf-8"))

def load_scope():
    if os.path.exists(SCOPE_CFG):
        try:
            d = json.load(open(SCOPE_CFG, encoding="utf-8"))
            if isinstance(d, dict):
                return d
        except Exception:
            pass
    default_s = {k: True for k, _ in MODULES_DEF}
    save_scope(default_s)
    return default_s

def save_scope(d):
    open(SCOPE_CFG, "w", encoding="utf-8").write(json.dumps(d, indent=2))

def toggle_scope(key):
    s = load_scope()
    if key == "ALL":
        s = {k: True for k, _ in MODULES_DEF}
    elif key == "CODE_ONLY":
        s = {k: (k in ("core", "wa_code", "adv_code")) for k, _ in MODULES_DEF}
    elif key in s:
        s[key] = not s[key]
    save_scope(s)
    return s

def get_scope_menu(slot="1"):
    s = load_scope()
    active_cnt = sum(1 for v in s.values() if v)
    mode_lbl = "🌟 CLONACIÓN TOTAL (TODO INCLUIDO)" if active_cnt == len(MODULES_DEF) else f"🎛️ PERSONALIZADO ({active_cnt}/6 módulos)"
    txt = (
        "🎛️ <b>SELECTOR DE CONTENIDO DE COPIA</b>\n\n"
        f"📊 <b>Modo actual:</b> <code>{mode_lbl}</code>\n\n"
        "Activa o desactiva lo que deseas incluir desde lo básico hasta la clonación completa de la VPS:"
    )
    kb = [
        [{"text": "🌟 Activar TODO (Clonación Total)", "callback_data": f"ghv_scset:{slot}:ALL"}],
        [{"text": "⚡ Solo Código (Sin Claves/Sesión)", "callback_data": f"ghv_scset:{slot}:CODE_ONLY"}]
    ]
    for k, label in MODULES_DEF:
        chk = "✅" if s.get(k) else "⬜"
        kb.append([{"text": f"{chk} {label}", "callback_data": f"ghv_scset:{slot}:{k}"}])
    kb.append([{"text": f"🚀 Iniciar Copia Ahora ({active_cnt}/6 seleccion.)", "callback_data": f"ghv_bkp:{slot}"}])
    kb.append([{"text": "🔙 Volver a la VPS", "callback_data": f"ghv_node:{slot}"}])
    return txt, kb

def collect_paths_for_scope(scope):
    paths = []
    if scope.get("core"):
        paths += ["/root/licencias_api/bot.py", "/etc/thevincel/vincel_ai_doctor.py", "/etc/thevincel/vincel_gh_vault.py", "/root/install_boveda_github.sh"]
    if scope.get("wa_code"):
        paths += ["/etc/thevincel/tg_wa_bridge.py", "/etc/thevincel/wa_to_tg_mirror.py", "/etc/thevincel/wa_topics_engine.py", "/etc/thevincel/wa_live_status.py", "/etc/thevincel/wa_contacts_ui.py", "/etc/thevincel/whatsapp_bot/index.js", "/etc/thevincel/whatsapp_bot/package.json"]
    if scope.get("adv_code"):
        paths += ["/etc/thevincel/vincel_oci_creator.py", "/etc/thevincel/vincel_modem_ctrl.py", "/etc/thevincel/vincel_modem_daemon.py"]
    if scope.get("db_cfg"):
        paths += ["/root/licencias_api/licencias.txt", "/etc/thevincel/wa_topics_config.json", "/etc/thevincel/vps_vault_nodes.json", "/etc/thevincel/gh_vault_meta.json", "/etc/thevincel/gh_vault_scope.json"]
    if scope.get("env_sys"):
        paths += ["/etc/thevincel/tg_bot.env", "/etc/thevincel/wa_bridge.env", "/root/.ssh/id_rsa", "/root/.ssh/id_rsa.pub", "/root/.ssh/authorized_keys"]
        if os.path.exists("/etc/systemd/system"):
            for fn in os.listdir("/etc/systemd/system"):
                if fn.startswith(("vincel", "licencias")) and fn.endswith(".service"):
                    paths.append(os.path.join("/etc/systemd/system", fn))
    if scope.get("wa_sess"):
        for d_cand in ("/etc/thevincel/whatsapp_bot/auth_info", "/etc/thevincel/whatsapp_bot/auth_info_baileys", "/etc/thevincel/wa_auth"):
            if os.path.exists(d_cand):
                paths.append(d_cand)
    return [p for p in paths if os.path.exists(p)]

def load_nodes():
    if os.path.exists(VPS_LIST_CFG):
        try:
            d = json.load(open(VPS_LIST_CFG, encoding="utf-8"))
            if isinstance(d, dict):
                for k, v in d.items():
                    v.setdefault("backups", [])
                return d
        except Exception:
            pass
    nodes = {"1": {"name": "VPS Principal (Local)", "ip": "LOCAL", "pass": "", "last": "Sin copias", "backups": []}}
    save_nodes(nodes)
    return nodes

def save_nodes(d):
    open(VPS_LIST_CFG, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False))
    os.chmod(VPS_LIST_CFG, 0o600)

def save_vps_slot(slot, ip, pw="", name=""):
    slot = str(slot)
    nodes = load_nodes()
    prev = nodes.get(slot, {})
    label = name.strip() or prev.get("name") or (f"VPS {slot}" if slot != "1" else "VPS Principal (Local)")
    nodes[slot] = {"name": label, "ip": ip.strip(), "pass": pw.strip(), "last": prev.get("last", "Sin copias"), "backups": prev.get("backups", [])}
    save_nodes(nodes)
    if pw.strip():
        subprocess.run("which sshpass >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq sshpass)", shell=True, check=False)

def delete_vps_slot(slot):
    slot = str(slot)
    if slot != "1":
        nodes = load_nodes()
        nodes.pop(slot, None)
        save_nodes(nodes)

def get_vault_menu():
    nodes = load_nodes()
    s = load_scope()
    cnt_m = sum(1 for v in s.values() if v)
    mode_tag = "🌟 TODO (Clonación Total)" if cnt_m == len(MODULES_DEF) else f"🎛️ {cnt_m}/6 módulos"
    txt = (
        "🛡️ <b>BÓVEDA MULTI-VPS GITHUB (10 VPS × 10 COPIAS)</b>\n\n"
        f"📦 <b>Repositorio:</b> <code>{REPO}</code>\n"
        f"🧩 <b>Contenido configurado:</b> <code>{mode_tag}</code>\n\n"
        "Selecciona una VPS para respaldar, restaurar o configurar:"
    )
    kb = [[{"text": f"🎛️ Qué Incluir ({mode_tag})", "callback_data": "ghv_scope:1"}]]
    for i in range(1, 11):
        s_id = str(i)
        if s_id in nodes:
            n = nodes[s_id]
            cnt = len(n.get("backups", []))
            kb.append([{"text": f"🖥️ {i}. {n['name']} [{cnt}/10 copias]"[:38], "callback_data": f"ghv_node:{i}"}])
        else:
            kb.append([{"text": f"➕ Agregar VPS #{i}", "callback_data": f"ghv_cfg:{i}"}])
    kb.append([{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}])
    return txt, kb

def get_node_detail(slot):
    slot = str(slot)
    nodes = load_nodes()
    n = nodes.get(slot)
    if not n:
        return get_vault_menu()
    bkps = n.get("backups", [])
    s = load_scope()
    cnt_m = sum(1 for v in s.values() if v)
    mode_tag = "🌟 TODO" if cnt_m == len(MODULES_DEF) else f"{cnt_m}/6 mód."
    txt = (
        f"🖥️ <b>HISTORIAL DE COPIAS — {n['name']}</b>\n\n"
        f"🔢 <b>Slot:</b> <code>#{slot}/10</code>  |  🌐 <b>IP:</b> <code>{n['ip']}</code>\n"
        f"🧩 <b>Modo copia:</b> <code>{mode_tag}</code>  |  🗂️ <b>Copias:</b> <code>{len(bkps)}/10</code>\n\n"
        "Toca una copia para <b>Restaurar</b> o <b>Exportar</b>, o crea una nueva:"
    )
    kb = [
        [{"text": f"➕ Crear Copia ({mode_tag})", "callback_data": f"ghv_bkp:{slot}"}],
        [{"text": "🎛️ Elegir Qué Incluir", "callback_data": f"ghv_scope:{slot}"}, {"text": "📲 Subir Local", "callback_data": f"ghv_up:{slot}"}]
    ]
    for idx, b in enumerate(bkps):
        kb.append([
            {"text": f"📥 {b['date']} ({b.get('kb', '?')} KB)", "callback_data": f"ghv_item:{slot}:{idx}"},
            {"text": "🗑️", "callback_data": f"ghv_deli:{slot}:{idx}"}
        ])
    if slot != "1":
        kb.append([{"text": "🩺 Probar SSH", "callback_data": f"ghv_ping:{slot}"}, {"text": "⚙️ Editar IP", "callback_data": f"ghv_cfg:{slot}"}, {"text": "🚫 Borrar VPS", "callback_data": f"ghv_del:{slot}"}])
    kb.append([{"text": "🔙 Lista de 10 VPS", "callback_data": "ghv_menu"}])
    return txt, kb

def get_backup_item_view(slot, idx):
    slot, idx = str(slot), int(idx)
    nodes = load_nodes()
    n = nodes.get(slot, {})
    bkps = n.get("backups", [])
    if idx < 0 or idx >= len(bkps):
        return get_node_detail(slot)
    b = bkps[idx]
    txt = (
        f"📦 <b>GESTIÓN DE COPIA — {n.get('name')}</b>\n\n"
        f"📅 <b>Fecha:</b> <code>{b['date']}</code>\n"
        f"💾 <b>Tamaño:</b> <code>{b.get('kb', '?')} KB</code>\n"
        f"🧩 <b>Contenido:</b> <code>{b.get('scope_lbl', 'Completo')}</code>\n\n"
        "Elige <b>Restaurar</b> o <b>Exportar a tu almacenamiento local</b>:"
    )
    kb = [
        [{"text": "⚡ Restaurar Ahora en esta VPS", "callback_data": f"ghv_rsti:{slot}:{idx}"}],
        [{"text": "📦 Exportar .TAR.GZ", "callback_data": f"ghv_exp:{slot}:{idx}:tgz"}, {"text": "🗜️ Exportar .ZIP", "callback_data": f"ghv_exp:{slot}:{idx}:zip"}],
        [{"text": "🧊 Exportar .TAR.XZ (Ultra)", "callback_data": f"ghv_exp:{slot}:{idx}:xz"}, {"text": "🗑️ Eliminar", "callback_data": f"ghv_deli:{slot}:{idx}"}],
        [{"text": "🔙 Volver al Historial", "callback_data": f"ghv_node:{slot}"}]
    ]
    return txt, kb

def delete_backup_item(slot, idx):
    slot, idx = str(slot), int(idx)
    nodes = load_nodes()
    n = nodes.get(slot)
    if not n or idx < 0 or idx >= len(n.get("backups", [])):
        return "⚠️ Copia no encontrada."
    item = n["backups"].pop(idx)
    try:
        sha = _gh(item["file"]).get("sha", "")
        if sha:
            _gh(item["file"], "DELETE", {"message": f"Eliminar {item['date']}", "sha": sha})
    except Exception:
        pass
    n["last"] = n["backups"][0]["date"] if n["backups"] else "Sin copias"
    save_nodes(nodes)
    return f"🗑️ Copia del <b>{item['date']}</b> eliminada."

def ping_node(slot):
    n = load_nodes().get(str(slot), {})
    ip, pw = n.get("ip", ""), n.get("pass", "")
    if not ip or ip == "LOCAL":
        return "✅ <b>VPS Principal (Local) operativa.</b>"
    cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip}", "uptime -p"] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip}", "uptime -p"])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=15)
    return (f"✅ <b>SSH Exitoso con {n.get('name')} ({ip})</b>\n⏱️ <code>{r.stdout.strip()}</code>" if r.returncode == 0 else f"❌ <b>Error SSH:</b> <code>{(r.stderr or r.stdout)[:200]}</code>")

def _draw_progress(cid, mid, title, pct, step, logs, kb=None):
    filled = int(round(pct / 10))
    bar = "█" * filled + "░" * (10 - filled)
    body = "\n".join(logs[-15:])
    txt = f"<b>{title}</b>\n\n📊 <b>Progreso:</b> <code>[{bar}] {pct}%</code>\n⚡ <b>Fase:</b> <code>{step}</code>\n\n📋 <b>Registro detallado:</b>\n{body}"
    pl = {"chat_id": cid, "message_id": mid, "text": txt[:4000], "parse_mode": "HTML"}
    if kb:
        pl["reply_markup"] = json.dumps(kb)
    _tg("editMessageText", pl)

def _register_backup_history(slot, gh_file, date_str, size_kb, scope_lbl):
    nodes = load_nodes()
    n = nodes.get(str(slot))
    if not n:
        return
    bkps = n.setdefault("backups", [])
    bkps.insert(0, {"file": gh_file, "date": date_str, "kb": size_kb, "scope_lbl": scope_lbl})
    while len(bkps) > 10:
        old = bkps.pop()
        try:
            sha = _gh(old["file"]).get("sha", "")
            if sha:
                _gh(old["file"], "DELETE", {"message": f"Rotación (>10): {old['file']}", "sha": sha})
        except Exception:
            pass
    n["last"] = date_str
    save_nodes(nodes)

def run_vault_job(cid, action, slot, bkp_idx=None):
    slot = str(slot)
    nodes = load_nodes()
    n = nodes.get(slot, {})
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    now_tag = datetime.now().strftime("%Y%m%d_%H%M%S")
    date_label = datetime.now().strftime("%d/%m/%Y %H:%M")
    scope = load_scope()
    cnt_m = sum(1 for v in scope.values() if v)
    scope_lbl = "Clonación Total (6/6)" if cnt_m == len(MODULES_DEF) else f"Personalizado ({cnt_m}/6)"

    if action == "backup":
        gh_file = f"backups/vps{slot}_{now_tag}.tar.gz"
    else:
        bkps = n.get("backups", [])
        if bkp_idx is None or int(bkp_idx) >= len(bkps):
            _tg("sendMessage", {"chat_id": cid, "text": "⚠️ Copia no encontrada."})
            return
        sel = bkps[int(bkp_idx)]
        gh_file, date_label = sel["file"], sel["date"]

    res = _tg("sendMessage", {"chat_id": cid, "text": f"⏳ <b>INICIANDO BÓVEDA — {vname}</b>\n\n📊 <b>Progreso:</b> <code>[░░░░░░░░░░] 0%</code>\n⚡ <b>Fase:</b> <code>Preparando...</code>", "parse_mode": "HTML"})
    mid = res.get("result", {}).get("message_id")
    if not mid:
        return

    def worker():
        logs = []
        bkb = {"inline_keyboard": [[{"text": f"🔙 Volver a {vname}", "callback_data": f"ghv_node:{slot}"}]]}
        def log(m):
            logs.append(f"<code>[{datetime.now().strftime('%H:%M:%S')}]</code> {m}")

        try:
            if action == "backup" and (slot == "1" or ip == "LOCAL"):
                ex = collect_paths_for_scope(scope)
                log(f"Modo: <b>{scope_lbl}</b> ({len(ex)} rutas auditadas).")
                pkg = f"/tmp/vault_s1_{now_tag}.tgz"
                with tarfile.open(pkg, "w:gz") as t:
                    for i, f in enumerate(ex, 1):
                        pct = 5 + int((i / (len(ex) + 3)) * 75)
                        log(f"✅ <code>{os.path.basename(f)}</code>")
                        _draw_progress(cid, mid, f"📤 COPIA {date_label} — {vname.upper()}", pct, f"Empaquetando {os.path.basename(f)}...", logs)
                        t.add(f)
                        time.sleep(0.08)
                pkg_kb = round(os.path.getsize(pkg) / 1024, 1)
                b64 = base64.b64encode(open(pkg, "rb").read()).decode()
                os.remove(pkg)
                _draw_progress(cid, mid, f"📤 COPIA {date_label} — {vname.upper()}", 92, f"Subiendo {gh_file}...", logs)
                r_gh = _gh(gh_file, "PUT", {"message": f"Backup {vname} [{date_label}] - {scope_lbl}", "content": b64})
                c_sha = r_gh.get("content", {}).get("sha", "")[:10]
                _register_backup_history(slot, gh_file, date_label, pkg_kb, scope_lbl)
                log(f"🚀 Guardada <b>{date_label}</b> ({pkg_kb} KB, SHA: <code>{c_sha}</code>).")
                _draw_progress(cid, mid, f"✅ COPIA {date_label} COMPLETADA", 100, "Guardada en historial", logs, bkb)

            elif action == "backup":
                tok = _env().get("GH_TOKEN", "")
                log(f"🔌 Túnel SSH hacia <code>root@{ip}</code> ({scope_lbl})...")
                _draw_progress(cid, mid, f"📤 COPIA {date_label} — {vname.upper()}", 45, "Empaquetando nodo remoto...", logs)
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/{gh_file}"
                rpy = (
                    "python3 -c 'import os,json,base64,tarfile,urllib.request; p=\"/tmp/bs.tgz\"; "
                    f"sc={json.dumps(scope)}; fs=[]; "
                    "fs+=['/root/licencias_api/bot.py','/etc/thevincel/vincel_ai_doctor.py','/etc/thevincel/vincel_gh_vault.py'] if sc.get('core') else None; "
                    "fs+=['/etc/thevincel/tg_wa_bridge.py','/etc/thevincel/wa_to_tg_mirror.py','/etc/thevincel/wa_topics_engine.py','/etc/thevincel/wa_live_status.py','/etc/thevincel/wa_contacts_ui.py','/etc/thevincel/whatsapp_bot/index.js','/etc/thevincel/whatsapp_bot/package.json'] if sc.get('wa_code') else None; "
                    "fs+=['/etc/thevincel/vincel_oci_creator.py','/etc/thevincel/vincel_modem_ctrl.py'] if sc.get('adv_code') else None; "
                    "fs+=['/root/licencias_api/licencias.txt','/etc/thevincel/wa_topics_config.json'] if sc.get('db_cfg') else None; "
                    "fs+=['/etc/thevincel/tg_bot.env','/etc/thevincel/wa_bridge.env','/root/.ssh/authorized_keys'] if sc.get('env_sys') else None; "
                    "fs+=[d for d in ('/etc/thevincel/whatsapp_bot/auth_info','/etc/thevincel/whatsapp_bot/auth_info_baileys') if os.path.exists(d)] if sc.get('wa_sess') else None; "
                    "t=tarfile.open(p,\"w:gz\"); [t.add(f) for f in fs if os.path.exists(f)]; t.close(); "
                    "sz=round(os.path.getsize(p)/1024,1); b=base64.b64encode(open(p,\"rb\").read()).decode(); os.remove(p); "
                    f"u=\"{gh_u}\"; h={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"VPro\",\"Content-Type\":\"application/json\"}}; "
                    f"pl={{\"message\":\"Backup {vname} [{date_label}]\",\"content\":b}}; "
                    "urllib.request.urlopen(urllib.request.Request(u,data=json.dumps(pl).encode(),headers=h,method=\"PUT\"),timeout=40); print(\"SIZE_KB:\"+str(sz))'"
                )
                cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=65)
                if r.returncode == 0:
                    m_sz = re.search(r"SIZE_KB:([0-9.]+)", r.stdout)
                    pkg_kb = float(m_sz.group(1)) if m_sz else 0.0
                    _register_backup_history(slot, gh_file, date_label, pkg_kb, scope_lbl)
                    log(f"🚀 Copia <b>{date_label}</b> ({pkg_kb} KB) guardada en GitHub.")
                    _draw_progress(cid, mid, f"✅ COPIA {date_label} COMPLETADA", 100, "Guardada en historial", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN {vname.upper()}", 100, "Error SSH", logs, bkb)

            elif action == "restore" and (slot == "1" or ip == "LOCAL"):
                log(f"📥 Descargando copia <b>{date_label}</b>...")
                _draw_progress(cid, mid, f"📥 RESTAURANDO {date_label}", 25, "Descargando paquete...", logs)
                data = _gh(gh_file)
                pkg = f"/tmp/vault_rst_{now_tag}.tgz"
                open(pkg, "wb").write(base64.b64decode(data["content"]))
                subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/*.py /etc/thevincel/whatsapp_bot/index.js /root/install_boveda_github.sh 2>/dev/null || true", shell=True)
                with tarfile.open(pkg, "r:gz") as t:
                    ms = t.getmembers()
                    for i, m in enumerate(ms, 1):
                        pct = 30 + int((i / max(len(ms), 1)) * 60)
                        log(f"🔄 <code>/{m.name}</code>")
                        _draw_progress(cid, mid, f"📥 RESTAURANDO {date_label}", pct, f"Extrayendo {os.path.basename(m.name)}...", logs)
                        t.extract(m, "/")
                        time.sleep(0.06)
                os.remove(pkg)
                subprocess.run("systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null || true", shell=True)
                subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
                log("🔒 Clonación aplicada, servicios habilitados y blindaje activo.")
                _draw_progress(cid, mid, f"✅ RESTAURADA COPIA {date_label}", 100, "Sistema listo", logs, bkb)
                subprocess.Popen(["bash", "-c", "sleep 2 && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service"])

            elif action == "restore":
                tok = _env().get("GH_TOKEN", "")
                log(f"🔌 Clonando copia <b>{date_label}</b> en <code>root@{ip}</code>...")
                _draw_progress(cid, mid, f"📥 RESTAURANDO {date_label}", 45, "Desplegando en VPS destino...", logs)
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/{gh_file}"
                rpy = f"python3 -c 'import urllib.request,json,base64,tarfile,os,subprocess; os.makedirs(\"/etc/thevincel\",exist_ok=True); req=urllib.request.Request(\"{gh_u}\",headers={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"VPro\"}}); d=json.loads(urllib.request.urlopen(req,timeout=30).read()); open(\"/tmp/rs.tgz\",\"wb\").write(base64.b64decode(d[\"content\"])); t=tarfile.open(\"/tmp/rs.tgz\"); t.extractall(\"/\"); t.close(); os.remove(\"/tmp/rs.tgz\"); subprocess.run(\"systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null; systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null\",shell=True)'"
                cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=70)
                if r.returncode == 0:
                    log(f"✅ Copia <b>{date_label}</b> restaurada y servicios levantados en {vname}.")
                    _draw_progress(cid, mid, f"✅ RESTAURADA COPIA {date_label}", 100, "Clonación remota completada", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN {vname.upper()}", 100, "Error SSH", logs, bkb)
        except Exception as e:
            log(f"❌ Excepción: <code>{e}</code>")
            _draw_progress(cid, mid, "❌ ERROR EN BÓVEDA", 100, "Operación interrumpida", logs, bkb)

    threading.Thread(target=worker, daemon=True).start()

def export_backup_to_telegram(cid, slot, idx, fmt):
    slot, idx = str(slot), int(idx)
    nodes = load_nodes()
    n = nodes.get(slot, {})
    bkps = n.get("backups", [])
    if idx < 0 or idx >= len(bkps):
        _tg("sendMessage", {"chat_id": cid, "text": "⚠️ Copia no encontrada."})
        return
    b = bkps[idx]
    base_name = f"TheVincel_VPS{slot}_{re.sub(r'[^0-9]', '', b['date']) or 'bkp'}"
    def worker():
        try:
            _tg("sendChatAction", {"chat_id": cid, "action": "upload_document"})
            src_tgz = f"/tmp/{base_name}.tar.gz"
            try:
                data = _gh(b["file"])
                if data.get("content"):
                    open(src_tgz, "wb").write(base64.b64decode(data["content"]))
                elif data.get("download_url"):
                    req = urllib.request.Request(data["download_url"], headers={"Authorization": f"token {_env().get('GH_TOKEN', '')}", "User-Agent": "TheVincel-Vault"})
                    open(src_tgz, "wb").write(urllib.request.urlopen(req, timeout=30).read())
            except Exception:
                # Respaldo directo local si el archivo en GitHub aun no esta indexado
                ex = collect_paths_for_scope(load_scope())
                with tarfile.open(src_tgz, "w:gz") as t:
                    for f in ex:
                        t.add(f)

            out_path = src_tgz
            if fmt in ("zip", "xz"):
                ext_dir = f"/tmp/ext_{base_name}"
                shutil.rmtree(ext_dir, ignore_errors=True)
                os.makedirs(ext_dir, exist_ok=True)
                with tarfile.open(src_tgz, "r:gz") as t:
                    t.extractall(ext_dir)
                os.remove(src_tgz)
                if fmt == "zip":
                    out_path = f"/tmp/{base_name}.zip"
                    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zf:
                        for r_d, _, f_ns in os.walk(ext_dir):
                            for fn in f_ns:
                                fp = os.path.join(r_d, fn)
                                zf.write(fp, os.path.relpath(fp, ext_dir))
                else:
                    out_path = f"/tmp/{base_name}.tar.xz"
                    with tarfile.open(out_path, "w:xz") as tx:
                        for item in os.listdir(ext_dir):
                            tx.add(os.path.join(ext_dir, item), arcname=item)
                shutil.rmtree(ext_dir, ignore_errors=True)

            sz_kb = round(os.path.getsize(out_path) / 1024, 1)
            btok = _get_bot_token()
            tg_u = "https://api." + "telegram" + f".org/bot{btok}/sendDocument"
            cap = f"💾 Copia Exportada ({fmt.upper()}) | {n.get('name')} | Fecha: {b['date']} ({sz_kb} KB)"
            r = subprocess.run(["curl", "-s", "-F", f"chat_id={cid}", "-F", f"caption={cap}", "-F", f"document=@{out_path}", tg_u], capture_output=True, text=True, timeout=60)
            if os.path.exists(out_path):
                os.remove(out_path)
            if '"ok":true' not in r.stdout:
                _tg("sendMessage", {"chat_id": cid, "text": f"⚠️ Telegram respondió: <code>{r.stdout[:200]}</code>", "parse_mode": "HTML"})
        except Exception as e:
            _tg("sendMessage", {"chat_id": cid, "text": f"❌ Error exportando: <code>{e}</code>", "parse_mode": "HTML"})
    threading.Thread(target=worker, daemon=True).start()

def restore_from_uploaded_file(cid, slot, file_id, file_name):
    slot = str(slot)
    nodes = load_nodes()
    n = nodes.get(slot, {})
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    res = _tg("sendMessage", {"chat_id": cid, "text": f"⏳ <b>PROCESANDO ARCHIVO LOCAL — {vname}</b>\n\n📊 <b>Progreso:</b> <code>[░░░░░░░░░░] 0%</code>\n⚡ <b>Fase:</b> <code>Descargando...</code>", "parse_mode": "HTML"})
    mid = res.get("result", {}).get("message_id")
    if not mid:
        return
    def worker():
        logs = []
        bkb = {"inline_keyboard": [[{"text": f"🔙 Volver a {vname}", "callback_data": f"ghv_node:{slot}"}]]}
        def log(m):
            logs.append(f"<code>[{datetime.now().strftime('%H:%M:%S')}]</code> {m}")
        try:
            f_path = _tg("getFile", {"file_id": file_id}).get("result", {}).get("file_path", "")
            btok = _get_bot_token()
            dl_url = "https://api." + "telegram" + f".org/file/bot{btok}/{f_path}"
            local_in = f"/tmp/up_{int(time.time())}_{os.path.basename(file_name)}"
            urllib.request.urlretrieve(dl_url, local_in)
            ext_dir = f"/tmp/up_ext_{int(time.time())}"
            shutil.rmtree(ext_dir, ignore_errors=True)
            os.makedirs(ext_dir, exist_ok=True)
            low_n = file_name.lower()
            if low_n.endswith(".zip"):
                with zipfile.ZipFile(local_in, "r") as zf:
                    zf.extractall(ext_dir)
            elif low_n.endswith((".tar.xz", ".txz")):
                with tarfile.open(local_in, "r:xz") as tx:
                    tx.extractall(ext_dir)
            else:
                with tarfile.open(local_in, "r:*") as tg:
                    tg.extractall(ext_dir)
            os.remove(local_in)
            clean_tgz = f"/tmp/clean_up_{int(time.time())}.tar.gz"
            with tarfile.open(clean_tgz, "w:gz") as tout:
                for item in os.listdir(ext_dir):
                    tout.add(os.path.join(ext_dir, item), arcname=item)
            shutil.rmtree(ext_dir, ignore_errors=True)
            _draw_progress(cid, mid, "📲 RESTAURANDO ARCHIVO LOCAL", 65, f"Aplicando en {vname}...", logs)
            if slot == "1" or ip == "LOCAL":
                subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/*.py /etc/thevincel/whatsapp_bot/index.js /root/install_boveda_github.sh 2>/dev/null || true", shell=True)
                with tarfile.open(clean_tgz, "r:gz") as t:
                    t.extractall("/")
                os.remove(clean_tgz)
                subprocess.run("systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null || true", shell=True)
                subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
                log("🔒 Clonación local aplicada y servicios reiniciados.")
                _draw_progress(cid, mid, f"✅ {vname.upper()} RESTAURADA", 100, "Completado", logs, bkb)
                subprocess.Popen(["bash", "-c", "sleep 2 && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service"])
            else:
                remote_tgz = "/tmp/remote_up_restore.tar.gz"
                scp_cmd = (["sshpass", "-p", pw, "scp", "-o", "StrictHostKeyChecking=no", clean_tgz, f"root@{ip}:{remote_tgz}"] if pw else ["scp", "-o", "StrictHostKeyChecking=no", clean_tgz, f"root@{ip}:{remote_tgz}"])
                subprocess.run(scp_cmd, check=True, timeout=45)
                os.remove(clean_tgz)
                r_cmd = f"tar -xzf {remote_tgz} -C / && rm -f {remote_tgz} && systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null; systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null"
                ssh_cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd])
                subprocess.run(ssh_cmd, check=True, timeout=50)
                log(f"🚀 Clonación local desplegada en {vname}.")
                _draw_progress(cid, mid, f"✅ {vname.upper()} RESTAURADA", 100, "Completado", logs, bkb)
        except Exception as e:
            log(f"❌ Error: <code>{e}</code>")
            _draw_progress(cid, mid, "❌ ERROR AL RESTAURAR", 100, "Fallo", logs, bkb)
    threading.Thread(target=worker, daemon=True).start()

if __name__ == "__main__":
    print(re.sub(r"<[^>]+>", "", get_vault_menu()[0]))

EOF_V_MOD

cat << 'EOF_D_MOD' > /etc/thevincel/vincel_ai_doctor.py
#!/usr/bin/env python3
import os, re, ast, sys, json, glob, subprocess
from datetime import datetime

SCAN_DIRS = ["/root/licencias_api", "/etc/thevincel"]

def _run(cmd, timeout=12):
    try:
        r = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=timeout)
        return r.returncode, (r.stdout or "").strip(), (r.stderr or "").strip()
    except Exception as e:
        return 1, "", str(e)

def detect_killer_services():
    findings = []
    # 1. Detectar servicios que vigilan, matan o sobrescriben archivos/bots
    _, units_out, _ = _run("systemctl list-units --type=service --all --no-legend | grep -iE 'vincel|licencias|guard|shield|heal|watch|bot'")
    services = []
    for line in units_out.splitlines():
        parts = line.split()
        if parts:
            svc = parts[0].lstrip("●").strip()
            state = parts[2] if len(parts) > 2 else "unknown"
            sub = parts[3] if len(parts) > 3 else ""
            services.append({"name": svc, "active": state, "sub": sub})

    # 2. Analizar conflictos de procesos duplicados (mismo script o token)
    _, ps_out, _ = _run("ps -eo pid,etimes,args | grep -E 'python3|node' | grep -v grep")
    bot_procs = [l.strip() for l in ps_out.splitlines() if any(k in l for k in ("bot.py", "tg_lic_bot.py", "tg_wa_bridge.py", "index.js"))]
    if len([p for p in bot_procs if "bot.py" in p or "tg_lic_bot.py" in p]) > 1:
        findings.append({
            "severity": "CRÍTICO",
            "culprit": "vincel-tgbot.service / licencias-bot.service",
            "reason": "Colisión de doble instancia del bot Admin (pelean por el mismo Token de Telegram y revierten mensajes/botones)."
        })

    # 3. Buscar guardianes FIM / Shield que sobrescriben archivos
    for pyf in glob.glob("/etc/thevincel/*.py"):
        try:
            src = open(pyf, encoding="utf-8", errors="ignore").read()
            if any(k in src for k in ("vincel_shield", "shutil.copy2", "systemctl restart", "pkill")) and os.path.basename(pyf) not in ("vincel_ai_doctor.py", "vincel_gh_vault.py", "vincel_gh_restore.py"):
                findings.append({
                    "severity": "ALTO",
                    "culprit": os.path.basename(pyf),
                    "reason": "Script vigilante detectado con capacidad de reiniciar procesos o restaurar copias sobre archivos activos."
                })
        except Exception:
            pass

    # 4. Revisar eventos recientes de reinicio/muerte en journalctl (ultimas 2h)
    _, j_out, _ = _run("journalctl --since '2 hours ago' --no-pager | grep -iE 'Stopped|Killed|Conflict|AUTO-HEALING|restored|NameError|SyntaxError' | tail -n 15")
    for jl in j_out.splitlines():
        if "Conflict" in jl:
            findings.append({"severity": "CRÍTICO", "culprit": "Telegram 409 Conflict", "reason": jl[-140:]})
        elif "Killed" in jl or "oom" in jl.lower():
            findings.append({"severity": "ALTO", "culprit": "Kernel OOM / SIGKILL", "reason": jl[-140:]})

    return services, findings, j_out.splitlines()[-8:]

def audit_code_offline():
    errors = []
    files = []
    for d in SCAN_DIRS:
        if os.path.exists(d):
            for root, _, fnames in os.walk(d):
                if "node_modules" in root or "auth_info" in root or "__pycache__" in root:
                    continue
                for fn in fnames:
                    if fn.endswith((".py", ".js", ".json", ".sh")):
                        files.append(os.path.join(root, fn))

    for fp in sorted(files):
        ext = os.path.splitext(fp)[1].lower()
        try:
            content = open(fp, encoding="utf-8", errors="ignore").read()
        except Exception as e:
            errors.append({"file": fp, "lang": ext, "line": 0, "msg": f"No legible: {e}", "fix": "Verificar permisos del archivo."})
            continue

        if ext == ".py":
            try:
                tree = ast.parse(content, filename=fp)
                # Analisis semantico offline: detectar funciones llamadas sin definir ni importar
                defined = set(dir(__builtins__)) | {"__name__", "__file__", "__doc__", "sys", "os", "json", "time", "re", "ast"}
                for node in ast.walk(tree):
                    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                        defined.add(node.name)
                    elif isinstance(node, ast.Import):
                        for alias in node.names:
                            defined.add(alias.asname or alias.name.split(".")[0])
                    elif isinstance(node, ast.ImportFrom):
                        for alias in node.names:
                            defined.add(alias.asname or alias.name)
                    elif isinstance(node, ast.Assign):
                        for t in node.targets:
                            if isinstance(t, ast.Name):
                                defined.add(t.id)
                    elif isinstance(node, (ast.For, ast.With)):
                        for sub in ast.walk(node):
                            if isinstance(sub, ast.Name) and isinstance(sub.ctx, ast.Store):
                                defined.add(sub.id)
                for node in ast.walk(tree):
                    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
                        fn_name = node.func.id
                        if fn_name not in defined and not fn_name.startswith("_"):
                            errors.append({
                                "file": fp, "lang": "Python (AST)", "line": getattr(node, "lineno", 0),
                                "msg": f"Posible NameError: '{fn_name}()' no está definida ni importada.",
                                "fix": f"Definir 'def {fn_name}(...)' o importar el módulo correspondiente."
                            })
            except SyntaxError as se:
                errors.append({
                    "file": fp, "lang": "Python", "line": se.lineno or 0,
                    "msg": f"SyntaxError: {se.msg}",
                    "fix": "Revisar indentación, paréntesis o dos puntos (:) en esa línea."
                })

        elif ext == ".js":
            rc, _, err = _run(f"node --check '{fp}'")
            if rc != 0:
                m_ln = re.search(r':(\d+)', err)
                ln = int(m_ln.group(1)) if m_ln else 0
                first_err = (err.splitlines()[1] if len(err.splitlines()) > 1 else err)[:140]
                errors.append({
                    "file": fp, "lang": "Node.js", "line": ln,
                    "msg": f"Error de sintaxis JS: {first_err}",
                    "fix": "Revisar llaves {}, paréntesis o bloques async/await."
                })

        elif ext == ".json":
            try:
                json.loads(content)
            except json.JSONDecodeError as je:
                errors.append({
                    "file": fp, "lang": "JSON", "line": je.lineno,
                    "msg": f"JSON inválido: {je.msg}",
                    "fix": "Corregir comas sobrantes o comillas dobles mal cerradas."
                })

        elif ext == ".sh":
            rc, _, err = _run(f"bash -n '{fp}'")
            if rc != 0:
                errors.append({
                    "file": fp, "lang": "Bash", "line": 0,
                    "msg": f"Error de sintaxis Shell: {err[:140]}",
                    "fix": "Revisar cierre de comillas, fi, done o EOF."
                })

    return len(files), errors

def control_service(svc_name, action):
    safe_svc = re.sub(r'[^a-zA-Z0-9._@-]', '', svc_name)
    if not safe_svc:
        return "⚠️ Servicio inválido."
    if action == "stop":
        _run(f"systemctl stop '{safe_svc}' && systemctl disable '{safe_svc}'")
        return f"🛑 Servicio <code>{safe_svc}</code> detenido y deshabilitado."
    elif action == "mask":
        _run(f"systemctl stop '{safe_svc}' && systemctl mask '{safe_svc}'")
        return f"🔒 Servicio <code>{safe_svc}</code> detenido y ENMASCARADO (ningún demonio podrá iniciarlo)."
    elif action == "start":
        _run(f"systemctl unmask '{safe_svc}' 2>/dev/null; systemctl enable --now '{safe_svc}'")
        rc, st, _ = _run(f"systemctl is-active '{safe_svc}'")
        return f"▶️ Servicio <code>{safe_svc}</code> iniciado (Estado: <b>{st}</b>)."
    return "⚠️ Acción desconocida."

def get_tg_doctor_main():
    svcs, findings, _ = detect_killer_services()
    total_f, errs = audit_code_offline()
    crit = len([f for f in findings if f["severity"] == "CRÍTICO"])
    txt = (
        "🧠 <b>THEVINCEL AI DOCTOR PRO (OFFLINE)</b>\n"
        "<i>Motor Forense de Servicios & Analizador AST Multi-Lenguaje</i>\n\n"
        f"🛰️ <b>Servicios monitoreados:</b> <code>{len(svcs)}</code>\n"
        f"🕵️ <b>Alertas de conflicto/asesinos:</b> <code>{len(findings)}</code> ({crit} críticas)\n"
        f"🔬 <b>Archivos auditados (PY/JS/JSON/SH):</b> <code>{total_f}</code>\n"
        f"🐞 <b>Errores de código detectados:</b> <code>{len(errs)}</code>\n\n"
        "Selecciona un módulo de diagnóstico:"
    )
    kb = [
        [{"text": f"🕵️ Detectar Servicios Asesinos ({len(findings)})", "callback_data": "aidoc_killers"}],
        [{"text": f"🔬 Escáner IA Errores Código ({len(errs)})", "callback_data": "aidoc_code"}],
        [{"text": "🎛️ Panel Control Servicios (Parar/Iniciar)", "callback_data": "aidoc_svcs"}],
        [{"text": "🛡️ Blindar Archivos Críticos (chattr +i)", "callback_data": "aidoc_lock"}],
        [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
    ]
    return txt, kb

def get_tg_killers_view():
    _, findings, logs = detect_killer_services()
    if not findings:
        body = "✅ <b>No se detectaron servicios asesinos ni colisiones activas.</b>"
    else:
        rows = []
        for idx, f in enumerate(findings[:8], 1):
            rows.append(f"{idx}. <b>[{f['severity']}]</b> <code>{f['culprit']}</code>\n   └ <i>{f['reason']}</i>")
        body = "\n\n".join(rows)
    log_txt = "\n".join(f"<code>{l[-95:]}</code>" for l in logs[-5:]) or "<i>Sin eventos críticos recientes</i>"
    txt = f"🕵️ <b>RADAR FORENSE DE PROCESOS Y GUARDIANES</b>\n\n{body}\n\n📜 <b>Últimos eventos del kernel/systemd:</b>\n{log_txt}"
    kb = [
        [{"text": "🎛️ Ir a Parar / Iniciar Servicios", "callback_data": "aidoc_svcs"}],
        [{"text": "🔄 Re-escanear Ahora", "callback_data": "aidoc_killers"}, {"text": "🔙 Volver AI Doctor", "callback_data": "aidoc_menu"}]
    ]
    return txt, kb

def get_tg_code_view():
    total_f, errs = audit_code_offline()
    if not errs:
        txt = f"🔬 <b>AUDITORÍA DE CÓDIGO AST OFFLINE</b>\n\n✅ <b>0 errores detectados</b> en <code>{total_f}</code> archivos (Python, Node.js, JSON y Bash)."
    else:
        rows = []
        for e in errs[:8]:
            short_f = e["file"].replace("/etc/thevincel/", "").replace("/root/licencias_api/", "")
            rows.append(f"❌ <b>{e['lang']}</b> en <code>{short_f}:{e['line']}</code>\n   • <b>Error:</b> {e['msg']}\n   • <b>IA Fix:</b> <i>{e['fix']}</i>")
        txt = f"🔬 <b>AUDITORÍA DE CÓDIGO AST OFFLINE ({len(errs)} hallazgos)</b>\n\n" + "\n\n".join(rows)
    kb = [[{"text": "🔄 Re-auditar Código", "callback_data": "aidoc_code"}, {"text": "🔙 Volver AI Doctor", "callback_data": "aidoc_menu"}]]
    return txt, kb

def get_tg_services_view():
    svcs, _, _ = detect_killer_services()
    txt = "🎛️ <b>CONTROL INTELIGENTE DE SERVICIOS</b>\n\nToca <b>🛑 Parar</b> para detener un servicio conflictivo o <b>▶️ Iniciar</b> para levantarlo:"
    kb = []
    for s in svcs[:12]:
        name = s["name"]
        short = name.replace(".service", "")
        icon = "🟢" if s["active"] == "active" else "🔴"
        kb.append([
            {"text": f"{icon} {short}", "callback_data": "aidoc_noop"},
            {"text": "🛑 Parar", "callback_data": f"aidoc_stop:{short}"},
            {"text": "▶️ Iniciar", "callback_data": f"aidoc_start:{short}"}
        ])
    kb.append([{"text": "🔄 Actualizar Lista", "callback_data": "aidoc_svcs"}, {"text": "🔙 Volver AI Doctor", "callback_data": "aidoc_menu"}])
    return txt, kb

def run_tui():
    C_RST, C_CYN, C_GRN, C_RED, C_YLW, C_BLD = "\033[0m", "\033[96m", "\033[92m", "\033[91m", "\033[93m", "\033[1m"
    while True:
        os.system("clear")
        svcs, findings, logs = detect_killer_services()
        total_f, errs = audit_code_offline()
        print(f"{C_CYN}{C_BLD}╔══════════════════════════════════════════════════════════════════════╗")
        print(f"║        🧠 THEVINCEL AI DOCTOR PRO — MOTOR FORENSE 100% OFFLINE        ║")
        print(f"╚══════════════════════════════════════════════════════════════════════╝{C_RST}")
        print(f"  🕒 {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}  |  🛰️ Servicios: {C_BLD}{len(svcs)}{C_RST}  |  🕵️ Alertas: {C_RED}{len(findings)}{C_RST}  |  🐞 Errores Código: {C_YLW}{len(errs)}{C_RST}/{total_f}\n")

        print(f"{C_BLD}┌─ 🕵️ DETECCIÓN DE SERVICIOS ASESINOS / CONFLICTOS ──────────────────────┐{C_RST}")
        if not findings:
            print(f"│ {C_GRN}✅ Sin conflictos ni servicios asesinos detectados.{C_RST}")
        else:
            for f in findings[:6]:
                print(f"│ {C_RED}[{f['severity']}]{C_RST} {C_BLD}{f['culprit']}{C_RST}: {f['reason'][:68]}")
        print(f"{C_BLD}└──────────────────────────────────────────────────────────────────────┘{C_RST}\n")

        print(f"{C_BLD}┌─ 🔬 DIAGNÓSTICO IA DE CÓDIGO (PYTHON AST / NODE.JS / JSON / BASH) ───┐{C_RST}")
        if not errs:
            print(f"│ {C_GRN}✅ Todos los scripts ({total_f} archivos) pasaron la verificación sintáctica y AST.{C_RST}")
        else:
            for e in errs[:6]:
                print(f"│ {C_YLW}[{e['lang']}]{C_RST} {e['file']}:{e['line']} -> {e['msg'][:55]}")
                print(f"│    {C_CYN}💡 Sugerencia IA:{C_RST} {e['fix'][:65]}")
        print(f"{C_BLD}└──────────────────────────────────────────────────────────────────────┘{C_RST}\n")

        print(f"{C_BLD}┌─ 🎛️ SERVICIOS DEL SISTEMA ───────────────────────────────────────────┐{C_RST}")
        for idx, s in enumerate(svcs[:12], 1):
            st_col = C_GRN if s["active"] == "active" else C_RED
            print(f"│  {C_BLD}[{idx:2d}]{C_RST} {st_col}{s['active']:8s}{C_RST} │ {s['name']}")
        print(f"{C_BLD}└──────────────────────────────────────────────────────────────────────┘{C_RST}")
        print(f"\n  {C_CYN}[P]{C_RST} Parar servicio   {C_GRN}[I]{C_RST} Iniciar servicio   {C_YLW}[M]{C_RST} Enmascarar (Bloquear)   {C_BLD}[B]{C_RST} Blindar chattr +i   {C_BLD}[R]{C_RST} Refrescar   {C_RED}[0]{C_RST} Salir")
        op = input(f"\n{C_BLD}👉 Elige una opción: {C_RST}").strip().lower()
        if op == "0":
            break
        elif op in ("p", "i", "m"):
            num = input("   Número de servicio de la lista: ").strip()
            if num.isdigit() and 1 <= int(num) <= len(svcs):
                target = svcs[int(num) - 1]["name"]
                act = {"p": "stop", "i": "start", "m": "mask"}[op]
                print("   " + re.sub(r'<[^>]+>', '', control_service(target, act)))
                input("   Presiona Enter para continuar...")
        elif op == "b":
            _run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true")
            print(f"   {C_GRN}🔒 Archivos críticos blindados con atributo inmutable (chattr +i).{C_RST}")
            input("   Presiona Enter para continuar...")

if __name__ == "__main__":
    run_tui()

EOF_D_MOD

cat << 'EOF_C_MOD' > /usr/local/bin/vincel-vault
#!/usr/bin/env python3
import os, re, sys, json, time, base64, tarfile, zipfile, shutil, subprocess
from datetime import datetime

sys.path.insert(0, "/etc/thevincel")
import vincel_gh_vault as v

C_RST, C_CYN, C_GRN, C_RED, C_YLW, C_BLU, C_BLD = "\033[0m", "\033[96m", "\033[92m", "\033[91m", "\033[93m", "\033[94m", "\033[1m"
EXPORT_DIR = "/root/vault_exports"
os.makedirs(EXPORT_DIR, exist_ok=True)

def bar_str(pct):
    f = int(round(pct / 5))
    return f"{C_GRN}{'█' * f}{C_RST}{'░' * (20 - f)} {pct:3d}%"

def banner(sub=""):
    os.system("clear")
    print(f"{C_CYN}{C_BLD}╔══════════════════════════════════════════════════════════════════════╗")
    print(f"║       🛡️  THEVINCEL BÓVEDA MULTI-VPS PRO — CONSOLA TERMIUS CLI        ║")
    print(f"╚══════════════════════════════════════════════════════════════════════╝{C_RST}")
    if sub:
        print(f"  {C_YLW}▶ {sub}{C_RST}\n")

def menu_scope():
    while True:
        s = v.load_scope()
        cnt = sum(1 for val in s.values() if val)
        banner(f"SELECTOR DE CONTENIDO DE COPIA ({cnt}/6 módulos activos)")
        print(f"  {C_GRN}[A]{C_RST} 🌟 Activar TODO (Clonación Total VPS)")
        print(f"  {C_CYN}[B]{C_RST} ⚡ Solo Código Básico (Sin claves ni sesión WA)\n")
        for idx, (k, lbl) in enumerate(v.MODULES_DEF, 1):
            st = f"{C_GRN}[✔]{C_RST}" if s.get(k) else f"{C_RED}[ ]{C_RST}"
            print(f"  {C_BLD}[{idx}]{C_RST} {st} {lbl}")
        print(f"\n  {C_YLW}[0]{C_RST} 🔙 Volver")
        op = input(f"\n{C_BLD}👉 Elige opción para alternar: {C_RST}").strip().lower()
        if op == "0":
            break
        elif op == "a":
            v.toggle_scope("ALL")
        elif op == "b":
            v.toggle_scope("CODE_ONLY")
        elif op.isdigit() and 1 <= int(op) <= len(v.MODULES_DEF):
            v.toggle_scope(v.MODULES_DEF[int(op) - 1][0])

def cli_backup(slot):
    slot = str(slot)
    nodes = v.load_nodes()
    n = nodes.get(slot, {})
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    now_tag = datetime.now().strftime("%Y%m%d_%H%M%S")
    date_lbl = datetime.now().strftime("%d/%m/%Y %H:%M")
    gh_file = f"backups/vps{slot}_{now_tag}.tar.gz"
    scope = v.load_scope()
    cnt_m = sum(1 for val in scope.values() if val)
    scope_lbl = "Clonación Total (6/6)" if cnt_m == len(v.MODULES_DEF) else f"Personalizado ({cnt_m}/6)"

    banner(f"CREANDO COPIA DE SEGURIDAD — {vname} ({date_lbl})")
    try:
        if slot == "1" or ip == "LOCAL":
            ex = v.collect_paths_for_scope(scope)
            pkg = f"/tmp/cli_bkp_{now_tag}.tgz"
            with tarfile.open(pkg, "w:gz") as t:
                for i, f in enumerate(ex, 1):
                    pct = int((i / max(len(ex), 1)) * 80)
                    print(f"\r  {bar_str(pct)}  Empaquetando: {os.path.basename(f):28s}", end="", flush=True)
                    t.add(f)
                    time.sleep(0.05)
            pkg_kb = round(os.path.getsize(pkg) / 1024, 1)
            print(f"\r  {bar_str(90)}  Subiendo a GitHub ({pkg_kb} KB)...         ", end="", flush=True)
            b64 = base64.b64encode(open(pkg, "rb").read()).decode()
            os.remove(pkg)
            r_gh = v._gh(gh_file, "PUT", {"message": f"CLI Backup {vname} [{date_lbl}]", "content": b64})
            sha = r_gh.get("content", {}).get("sha", "")[:10]
            v._register_backup_history(slot, gh_file, date_lbl, pkg_kb, scope_lbl)
            print(f"\r  {bar_str(100)}  {C_GRN}✅ Completado (SHA: {sha}){C_RST}          \n")
        else:
            tok = v._env().get("GH_TOKEN", "")
            print(f"  {bar_str(40)}  Conectando por SSH a root@{ip}...")
            gh_u = "https://api." + "github" + f".com/repos/{v.REPO}/contents/{gh_file}"
            rpy = (
                "python3 -c 'import os,json,base64,tarfile,urllib.request; p=\"/tmp/bs.tgz\"; "
                f"sc={json.dumps(scope)}; fs=[]; "
                "fs+=['/root/licencias_api/bot.py','/etc/thevincel/vincel_ai_doctor.py','/etc/thevincel/vincel_gh_vault.py'] if sc.get('core') else None; "
                "fs+=['/etc/thevincel/tg_wa_bridge.py','/etc/thevincel/wa_to_tg_mirror.py','/etc/thevincel/wa_topics_engine.py','/etc/thevincel/wa_live_status.py','/etc/thevincel/wa_contacts_ui.py','/etc/thevincel/whatsapp_bot/index.js','/etc/thevincel/whatsapp_bot/package.json'] if sc.get('wa_code') else None; "
                "fs+=['/etc/thevincel/vincel_oci_creator.py','/etc/thevincel/vincel_modem_ctrl.py'] if sc.get('adv_code') else None; "
                "fs+=['/root/licencias_api/licencias.txt','/etc/thevincel/wa_topics_config.json'] if sc.get('db_cfg') else None; "
                "fs+=['/etc/thevincel/tg_bot.env','/etc/thevincel/wa_bridge.env','/root/.ssh/authorized_keys'] if sc.get('env_sys') else None; "
                "fs+=[d for d in ('/etc/thevincel/whatsapp_bot/auth_info','/etc/thevincel/whatsapp_bot/auth_info_baileys') if os.path.exists(d)] if sc.get('wa_sess') else None; "
                "t=tarfile.open(p,\"w:gz\"); [t.add(f) for f in fs if os.path.exists(f)]; t.close(); "
                "sz=round(os.path.getsize(p)/1024,1); b=base64.b64encode(open(p,\"rb\").read()).decode(); os.remove(p); "
                f"u=\"{gh_u}\"; h={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"VCLI\",\"Content-Type\":\"application/json\"}}; "
                f"pl={{\"message\":\"CLI Backup {vname} [{date_lbl}]\",\"content\":b}}; "
                "urllib.request.urlopen(urllib.request.Request(u,data=json.dumps(pl).encode(),headers=h,method=\"PUT\"),timeout=40); print(\"SIZE_KB:\"+str(sz))'"
            )
            cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy])
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=65)
            if r.returncode == 0:
                m_sz = re.search(r"SIZE_KB:([0-9.]+)", r.stdout)
                pkg_kb = float(m_sz.group(1)) if m_sz else 0.0
                v._register_backup_history(slot, gh_file, date_lbl, pkg_kb, scope_lbl)
                print(f"  {bar_str(100)}  {C_GRN}✅ Copia remota guardada ({pkg_kb} KB){C_RST}\n")
            else:
                print(f"\n  {C_RED}❌ Error SSH: {(r.stderr or r.stdout)[:200]}{C_RST}\n")
    except Exception as e:
        print(f"\n  {C_RED}❌ Error: {e}{C_RST}\n")
    input("  Presiona Enter para continuar...")

def cli_restore_from_gh(slot, idx):
    slot, idx = str(slot), int(idx)
    nodes = v.load_nodes()
    n = nodes.get(slot, {})
    bkps = n.get("backups", [])
    if idx < 0 or idx >= len(bkps):
        return
    sel = bkps[idx]
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    banner(f"RESTAURANDO COPIA DEL {sel['date']} EN {vname}")
    try:
        print(f"  {bar_str(30)}  Descargando {sel['file']} desde GitHub...")
        data = v._gh(sel["file"])
        pkg = f"/tmp/cli_rst_{int(time.time())}.tgz"
        open(pkg, "wb").write(base64.b64decode(data["content"]))
        if slot == "1" or ip == "LOCAL":
            subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/*.py /etc/thevincel/whatsapp_bot/index.js /root/install_boveda_github.sh 2>/dev/null || true", shell=True)
            with tarfile.open(pkg, "r:gz") as t:
                t.extractall("/")
            os.remove(pkg)
            subprocess.run("systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null || true", shell=True)
            subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
            subprocess.run("systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null || true", shell=True)
            print(f"  {bar_str(100)}  {C_GRN}✅ Restaurado, servicios reiniciados y blindaje activo.{C_RST}\n")
        else:
            scp_cmd = (["sshpass", "-p", pw, "scp", "-o", "StrictHostKeyChecking=no", pkg, f"root@{ip}:/tmp/r_cli.tgz"] if pw else ["scp", "-o", "StrictHostKeyChecking=no", pkg, f"root@{ip}:/tmp/r_cli.tgz"])
            subprocess.run(scp_cmd, check=True, timeout=45)
            os.remove(pkg)
            r_cmd = "tar -xzf /tmp/r_cli.tgz -C / && rm -f /tmp/r_cli.tgz && systemctl daemon-reload && systemctl enable vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null; systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null"
            ssh_cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd])
            subprocess.run(ssh_cmd, check=True, timeout=50)
            print(f"  {bar_str(100)}  {C_GRN}✅ Clonación desplegada en {vname}.{C_RST}\n")
    except Exception as e:
        print(f"  {C_RED}❌ Error: {e}{C_RST}\n")
    input("  Presiona Enter para continuar...")

def cli_export_local(slot, idx):
    slot, idx = str(slot), int(idx)
    n = v.load_nodes().get(slot, {})
    bkps = n.get("backups", [])
    if idx < 0 or idx >= len(bkps):
        return
    b = bkps[idx]
    fmt = input("  Formato de exportación [1=.tar.gz | 2=.zip | 3=.tar.xz]: ").strip()
    f_code = {"1": "tgz", "2": "zip", "3": "xz"}.get(fmt, "tgz")
    base_n = f"TheVincel_VPS{slot}_{re.sub(r'[^0-9]', '', b['date']) or 'bkp'}"
    try:
        data = v._gh(b["file"])
        src_tgz = f"/tmp/{base_n}.tar.gz"
        open(src_tgz, "wb").write(base64.b64decode(data["content"]))
        out_p = os.path.join(EXPORT_DIR, f"{base_n}.tar.gz")
        if f_code == "tgz":
            shutil.move(src_tgz, out_p)
        else:
            ext_d = f"/tmp/cli_ext_{base_n}"
            shutil.rmtree(ext_d, ignore_errors=True)
            os.makedirs(ext_d, exist_ok=True)
            with tarfile.open(src_tgz, "r:gz") as t: t.extractall(ext_d)
            os.remove(src_tgz)
            if f_code == "zip":
                out_p = os.path.join(EXPORT_DIR, f"{base_n}.zip")
                with zipfile.ZipFile(out_p, "w", zipfile.ZIP_DEFLATED) as zf:
                    for rd, _, fns in os.walk(ext_d):
                        for fn in fns:
                            fp = os.path.join(rd, fn)
                            zf.write(fp, os.path.relpath(fp, ext_d))
            else:
                out_p = os.path.join(EXPORT_DIR, f"{base_n}.tar.xz")
                with tarfile.open(out_p, "w:xz") as tx:
                    for it in os.listdir(ext_d):
                        tx.add(os.path.join(ext_d, it), arcname=it)
            shutil.rmtree(ext_d, ignore_errors=True)
        print(f"  {C_GRN}✅ Exportado en: {out_p} ({round(os.path.getsize(out_p)/1024, 1)} KB){C_RST}")
    except Exception as e:
        print(f"  {C_RED}❌ Error exportando: {e}{C_RST}")
    input("  Presiona Enter para continuar...")

def cli_restore_local_file(slot):
    slot = str(slot)
    n = v.load_nodes().get(slot, {})
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    path = input(f"  Ruta del archivo (.tar.gz / .zip / .tar.xz) [Enter para listar {EXPORT_DIR}]: ").strip()
    if not path:
        files = sorted(os.listdir(EXPORT_DIR))
        if not files:
            print(f"  {C_YLW}⚠️ No hay archivos en {EXPORT_DIR}{C_RST}")
            input("  Presiona Enter...")
            return
        for i, fn in enumerate(files, 1):
            print(f"    [{i}] {fn}")
        sel_i = input("  Elige número: ").strip()
        if not sel_i.isdigit() or not (1 <= int(sel_i) <= len(files)):
            return
        path = os.path.join(EXPORT_DIR, files[int(sel_i) - 1])
    if not os.path.exists(path):
        print(f"  {C_RED}❌ Archivo no encontrado.{C_RST}")
        input("  Presiona Enter...")
        return
    try:
        ext_d = f"/tmp/cli_up_{int(time.time())}"
        shutil.rmtree(ext_d, ignore_errors=True)
        os.makedirs(ext_d, exist_ok=True)
        if path.lower().endswith(".zip"):
            with zipfile.ZipFile(path, "r") as zf: zf.extractall(ext_d)
        elif path.lower().endswith((".tar.xz", ".txz")):
            with tarfile.open(path, "r:xz") as tx: tx.extractall(ext_d)
        else:
            with tarfile.open(path, "r:*") as tg: tg.extractall(ext_d)
        clean_tgz = f"/tmp/cli_clean_{int(time.time())}.tar.gz"
        with tarfile.open(clean_tgz, "w:gz") as tout:
            for it in os.listdir(ext_d):
                tout.add(os.path.join(ext_d, it), arcname=it)
        shutil.rmtree(ext_d, ignore_errors=True)
        if slot == "1" or ip == "LOCAL":
            subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/*.py /etc/thevincel/whatsapp_bot/index.js /root/install_boveda_github.sh 2>/dev/null || true", shell=True)
            with tarfile.open(clean_tgz, "r:gz") as t: t.extractall("/")
            os.remove(clean_tgz)
            subprocess.run("systemctl daemon-reload && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null || true", shell=True)
            subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
        else:
            scp_cmd = (["sshpass", "-p", pw, "scp", "-o", "StrictHostKeyChecking=no", clean_tgz, f"root@{ip}:/tmp/r_up.tgz"] if pw else ["scp", "-o", "StrictHostKeyChecking=no", clean_tgz, f"root@{ip}:/tmp/r_up.tgz"])
            subprocess.run(scp_cmd, check=True, timeout=45)
            os.remove(clean_tgz)
            r_cmd = "tar -xzf /tmp/r_up.tgz -C / && rm -f /tmp/r_up.tgz && systemctl daemon-reload && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service 2>/dev/null"
            ssh_cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", f"root@{ip}", r_cmd])
            subprocess.run(ssh_cmd, check=True, timeout=50)
        print(f"  {C_GRN}✅ Restauración desde archivo local completada en {vname}.{C_RST}")
    except Exception as e:
        print(f"  {C_RED}❌ Error: {e}{C_RST}")
    input("  Presiona Enter para continuar...")

def menu_node(slot):
    slot = str(slot)
    while True:
        nodes = v.load_nodes()
        n = nodes.get(slot)
        if not n:
            break
        bkps = n.get("backups", [])
        banner(f"VPS #{slot}: {n['name']} ({n['ip']}) — {len(bkps)}/10 COPIAS")
        print(f"  {C_GRN}[C]{C_RST} ➕ Crear Nueva Copia Ahora       {C_CYN}[L]{C_RST} 📲 Restaurar desde Archivo Local")
        print(f"  {C_YLW}[S]{C_RST} 🎛️ Configurar Qué Incluir       {C_BLU}[T]{C_RST} 🩺 Probar Conexión SSH\n")
        print(f"{C_BLD}  ┌─ HISTORIAL DE COPIAS GUARDADAS (MÁX. 10) ──────────────────────────┐{C_RST}")
        if not bkps:
            print(f"  │ {C_YLW}Sin copias registradas todavía.{C_RST}")
        else:
            for i, b in enumerate(bkps, 1):
                print(f"  │ {C_BLD}[{i:2d}]{C_RST} 📅 {b['date']}  │  {b.get('kb', '?')} KB  │  {b.get('scope_lbl', 'Completo')}")
        print(f"{C_BLD}  └────────────────────────────────────────────────────────────────────┘{C_RST}")
        print(f"\n  {C_GRN}[R]{C_RST} Restaurar #   {C_CYN}[E]{C_RST} Exportar # (.tgz/.zip/.xz)   {C_RED}[D]{C_RST} Borrar copia #   {C_YLW}[0]{C_RST} Volver")
        op = input(f"\n{C_BLD}👉 Opción: {C_RST}").strip().lower()
        if op == "0":
            break
        elif op == "c":
            cli_backup(slot)
        elif op == "l":
            cli_restore_local_file(slot)
        elif op == "s":
            menu_scope()
        elif op == "t":
            print("  " + re.sub(r"<[^>]+>", "", v.ping_node(slot)))
            input("  Presiona Enter...")
        elif op in ("r", "e", "d") and bkps:
            num = input("  Número de copia (1-10): ").strip()
            if num.isdigit() and 1 <= int(num) <= len(bkps):
                idx = int(num) - 1
                if op == "r":
                    cli_restore_from_gh(slot, idx)
                elif op == "e":
                    cli_export_local(slot, idx)
                elif op == "d":
                    print("  " + re.sub(r"<[^>]+>", "", v.delete_backup_item(slot, idx)))
                    input("  Presiona Enter...")

def main():
    while True:
        nodes = v.load_nodes()
        s = v.load_scope()
        cnt_m = sum(1 for val in s.values() if val)
        mode_tag = "🌟 TODO (Clonación Total)" if cnt_m == len(v.MODULES_DEF) else f"🎛️ {cnt_m}/6 módulos"
        banner(f"REPO: {v.REPO}  |  MODO: {mode_tag}")
        for i in range(1, 11):
            sid = str(i)
            if sid in nodes:
                n = nodes[sid]
                print(f"  {C_BLD}[{i:2d}]{C_RST} {C_GRN}●{C_RST} {n['name']:24s} │ {n['ip']:16s} │ {len(n.get('backups', []))}/10 copias")
            else:
                print(f"  {C_BLD}[{i:2d}]{C_RST} {C_YLW}○{C_RST} [Slot vacío — Configurar nueva VPS]")
        print(f"\n  {C_CYN}[S]{C_RST} 🎛️ Qué Incluir   {C_GRN}[A]{C_RST} ➕ Agregar/Editar VPS   {C_RED}[X]{C_RST} 🗑️ Eliminar VPS   {C_BLD}[B]{C_RST} 🔒 Blindar chattr +i   {C_YLW}[0]{C_RST} Salir")
        op = input(f"\n{C_BLD}👉 Selecciona VPS (1-10) u opción: {C_RST}").strip().lower()
        if op == "0":
            break
        elif op == "s":
            menu_scope()
        elif op == "a":
            sl = input("  Slot VPS (1-10): ").strip()
            if sl.isdigit() and 1 <= int(sl) <= 10:
                ip = input("  IP Pública (o LOCAL para slot 1): ").strip()
                pw = input("  Clave root (Enter si usa llave SSH): ").strip()
                nm = input("  Nombre identificador: ").strip()
                if ip:
                    v.save_vps_slot(sl, ip, pw, nm)
        elif op == "x":
            sl = input("  Slot VPS a eliminar (2-10): ").strip()
            if sl.isdigit() and 2 <= int(sl) <= 10:
                v.delete_vps_slot(sl)
        elif op == "b":
            subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
            print(f"  {C_GRN}🔒 Archivos críticos blindados con chattr +i.{C_RST}")
            input("  Presiona Enter...")
        elif op.isdigit() and 1 <= int(op) <= 10:
            if op not in nodes:
                ip = input(f"  IP Pública para VPS #{op}: ").strip()
                pw = input("  Clave root (Enter si usa llave SSH): ").strip()
                nm = input("  Nombre identificador: ").strip()
                if ip:
                    v.save_vps_slot(op, ip, pw, nm)
            if op in v.load_nodes():
                menu_node(op)

if __name__ == "__main__":
    main()

EOF_C_MOD

cat << 'EOF_B_MOD' > /root/licencias_api/bot.py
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
        [{"text": "➕ Crear Licencia", "callback_data": "lic_create"}, {"text": "🟢 Clientes Activos", "callback_data": "lic_active_live"}],
        [{"text": "📋 Todas las Licencias", "callback_data": "lic_list"}, {"text": "🔄 Renovar Key", "callback_data": "lic_renew"}],
        [{"text": "🗑️ Revocar / Reset IP", "callback_data": "lic_revoke"}, {"text": "💾 Backup Cloud", "callback_data": "vps_cloud_backup"}],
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
        [{"text": "🛡️ Bóveda 10 VPS", "callback_data": "ghv_menu"}, {"text": "🧠 AI Doctor (Offline)", "callback_data": "aidoc_menu"}],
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
    if data.startswith(("ghv_scope:", "ghv_scset:")):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        parts = data.split(":")
        s_id = parts[1] if len(parts) > 1 else "1"
        if parts[0] == "ghv_scset" and len(parts) > 2:
            _vgv.toggle_scope(parts[2])
        t_v, kb_v = _vgv.get_scope_menu(s_id)
        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})
        return
    if data == "ghv_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        t_v, kb_v = _vgv.get_vault_menu()
        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})
        return
    if data.startswith("ghv_node:"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        t_v, kb_v = _vgv.get_node_detail(data.split(":", 1)[1])
        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})
        return
    if data.startswith("ghv_ping:"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        s_id = data.split(":", 1)[1]
        send_msg(ADMIN_ID, _vgv.ping_node(s_id), {"inline_keyboard": [[{"text": "🔙 Volver a VPS", "callback_data": f"ghv_node:{s_id}"}]]})
        return
    if data.startswith("ghv_del:"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.delete_vps_slot(data.split(":", 1)[1])
        t_v, kb_v = _vgv.get_vault_menu()
        send_msg(ADMIN_ID, "🗑️ VPS eliminada.\n\n" + t_v, {"inline_keyboard": kb_v})
        return
    if data.startswith("ghv_cfg:"):
        s_id = data.split(":", 1)[1]
        set_state(f"WAIT_GHV_SLOT:{s_id}")
        send_msg(ADMIN_ID, f"⚙️ <b>CONFIGURAR VPS #{s_id}</b>\n\nEnvía en una línea:\n<code>IP_PUBLICA CLAVE_ROOT NombreOpcional</code>", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "ghv_menu"}]]})
        return
    if data.startswith("ghv_item:"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        _, s_id, idx = data.split(":", 2)
        t_v, kb_v = _vgv.get_backup_item_view(s_id, idx)
        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})
        return
    if data.startswith("ghv_exp:"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        _, s_id, idx, fmt = data.split(":", 3)
        _vgv.export_backup_to_telegram(ADMIN_ID, s_id, idx, fmt)
        return
    if data.startswith("ghv_up:"):
        s_id = data.split(":", 1)[1]
        set_state(f"WAIT_GHV_UP:{s_id}")
        send_msg(ADMIN_ID, f"📲 <b>RESTAURAR DESDE ARCHIVO LOCAL (VPS #{s_id})</b>\n\nEnvía o adjunta ahora el archivo comprimido desde tu teléfono o PC:\n• <code>.tar.gz</code> / <code>.tgz</code>\n• <code>.zip</code>\n• <code>.tar.xz</code>", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": f"ghv_node:{s_id}"}]]})
        return
    if data.startswith(("ghv_rsti:", "ghv_deli:")):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        act, s_id, idx = data.split(":", 2)
        if act == "ghv_deli":
            msg_d = _vgv.delete_backup_item(s_id, idx)
            t_v, kb_v = _vgv.get_node_detail(s_id)
            send_msg(ADMIN_ID, msg_d + "\n\n" + t_v, {"inline_keyboard": kb_v})
        else:
            _vgv.run_vault_job(ADMIN_ID, "restore", s_id, idx)
        return
    if data.startswith(("ghv_bkp:", "ghv_rst:")):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        act, s_id = data.split(":", 1)
        _vgv.run_vault_job(ADMIN_ID, "backup" if act == "ghv_bkp" else "restore", s_id)
        return
    if data == "aidoc_noop":
        return
    if data == "aidoc_menu":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        t_d, kb_d = _vad.get_tg_doctor_main()
        send_msg(ADMIN_ID, t_d, {"inline_keyboard": kb_d})
        return
    if data == "aidoc_killers":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        t_d, kb_d = _vad.get_tg_killers_view()
        send_msg(ADMIN_ID, t_d, {"inline_keyboard": kb_d})
        return
    if data == "aidoc_code":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        t_d, kb_d = _vad.get_tg_code_view()
        send_msg(ADMIN_ID, t_d, {"inline_keyboard": kb_d})
        return
    if data == "aidoc_svcs":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        t_d, kb_d = _vad.get_tg_services_view()
        send_msg(ADMIN_ID, t_d, {"inline_keyboard": kb_d})
        return
    if data == "aidoc_lock":
        subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true", shell=True)
        send_msg(ADMIN_ID, "🛡️ <b>Blindaje Inmutable (chattr +i) activado</b>.", {"inline_keyboard": [[{"text": "🔙 Volver AI Doctor", "callback_data": "aidoc_menu"}]]})
        return
    if data.startswith(("aidoc_stop:", "aidoc_start:")):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        act, sname = data.split(":", 1)
        res_m = _vad.control_service(sname + ".service", "stop" if act == "aidoc_stop" else "start")
        t_d, kb_d = _vad.get_tg_services_view()
        send_msg(ADMIN_ID, res_m + "\n\n" + t_d, {"inline_keyboard": kb_d})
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
        send_msg(ADMIN_ID, "➕ <b>REGISTRAR MÓDEM / ROUTER</b>\n\nEnvía en una línea:\n<code>Alias IP_Puerta_Enlace</code>\n\nEjemplos:\n• LinkZone 2: <code>LinkZone2 192.168.1.1 linkzone2 TuClaveAdmin</code>\n• Módem General: <code>CasaClaro 192.168.1.1</code>", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "adm_modems_menu"}]]})
    elif data.startswith("mdm_stat_"):
        al = data.replace("mdm_stat_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        send_msg(ADMIN_ID, _vmc.queue_modem_task(al, "status"), {"inline_keyboard": [[{"text": "🔙 Módems", "callback_data": "adm_modems_menu"}]]})
    elif data.startswith("mdm_reb_"):
        al = data.replace("mdm_reb_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        send_msg(ADMIN_ID, _vmc.queue_modem_task(al, "reboot"), {"inline_keyboard": [[{"text": "🔙 Módems", "callback_data": "adm_modems_menu"}]]})
    elif data.startswith("mdm_dev_"):
        al = data.replace("mdm_dev_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        send_msg(ADMIN_ID, _vmc.queue_modem_task(al, "devices"), {"inline_keyboard": [[{"text": "🔙 Módems", "callback_data": "adm_modems_menu"}]]})
    elif data.startswith("mdm_agt_"):
        al = data.replace("mdm_agt_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        send_msg(ADMIN_ID, _vmc.get_agent_install_command(al), {"inline_keyboard": [[{"text": "🔙 Módems", "callback_data": "adm_modems_menu"}]]})
    elif data.startswith("mdm_del_"):
        al = data.replace("mdm_del_", "", 1)
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_modem_ctrl as _vmc
        db = _vmc.load_modems()
        db.pop(al, None)
        _vmc.save_modems(db)
        t_m, r_m = _vmc.get_modems_menu()
        send_msg(ADMIN_ID, t_m, {"inline_keyboard": r_m})
    elif data == "lic_list":
        kb = {"inline_keyboard": [[{"text": "➕ Crear Nueva", "callback_data": "lic_create"}, {"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]]}
        send_msg(ADMIN_ID, f"📋 <b>DIRECTORIO DE LICENCIAS</b>\n\n{format_lics()}", kb)
    elif data == "lic_create":
        set_state("WAIT_CREATE")
        kb = {"inline_keyboard": [
            [{"text": "⚡ 30 Días (Auto)", "callback_data": "quick_create_30"}, {"text": "⚡ 365 Días (VIP)", "callback_data": "quick_create_365"}],
            [{"text": "❌ Cancelar", "callback_data": "lic_menu"}]
        ]}
        send_msg(ADMIN_ID, "➕ <b>CREAR NUEVA LICENCIA</b>\nElige una duración rápida o escribe <code>DIAS CLIENTE</code> (ej. <code>30 JUAN</code>):", kb)
    elif data.startswith("quick_create_"):
        days = int(data.split("_")[-1])
        key = f"VINCEL-{secrets.token_hex(3).upper()}"
        exp = (datetime.date.today() + datetime.timedelta(days=days)).isoformat()
        line = f"{key}|ANY|{exp}|Cliente\n"
        for lp in ("/etc/thevincel/licencias.txt", "/root/github_release/licencias.txt"):
            if os.path.exists(os.path.dirname(lp)): open(lp, "a", encoding="utf-8").write(line)
        send_msg(ADMIN_ID, f"✅ <b>LICENCIA GENERADA</b>\n\n🔑 Key: <code>{key}</code>\n🌐 IP: <code>ANY (Auto-enlace)</code>\n📅 Vence: <code>{exp}</code> ({days} días)", MAIN_INLINE_KB)
    elif data == "lic_renew":
        set_state("WAIT_RENEW")
        send_msg(ADMIN_ID, "🔄 <b>RENOVAR LICENCIA</b>\nEscribe la clave y los días a sumar (ej. <code>VINCEL-XXXXXX 30</code>):", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "lic_menu"}]]})
    elif data == "lic_revoke":
        set_state("WAIT_REVOKE")
        send_msg(ADMIN_ID, "🗑️ <b>REVOCAR O LIMPIAR IP</b>\nEscribe:\n• <code>VINCEL-XXXXXX</code> para eliminar la key\n• <code>RESET VINCEL-XXXXXX</code> para liberar su IP vinculada", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "lic_menu"}]]})
    elif data == "bots_stop_all":
        subprocess.run("systemctl stop vincel-wabot.service vincel-whatsapp.service vincel-tg-wabridge.service 2>/dev/null; pkill -f 'wa_bot/index.js' 2>/dev/null; pkill -f 'whatsapp_bot/index.js' 2>/dev/null", shell=True)
        st_now = subprocess.run("systemctl is-active vincel-wabot.service vincel-whatsapp.service 2>/dev/null | grep -qx active && echo ACTIVO || echo DETENIDO", shell=True, capture_output=True, text=True).stdout.strip()
        send_msg(ADMIN_ID, f"🛑 <b>Bot de WhatsApp DETENIDO.</b>\n📊 Estado actual: <b>{st_now}</b>", MAIN_INLINE_KB)
    elif data == "bots_start_all":
        subprocess.run("systemctl reset-failed 2>/dev/null; systemctl start vincel-wabot.service vincel-tg-wabridge.service 2>/dev/null", shell=True)
        st_now = subprocess.run("systemctl is-active vincel-wabot.service vincel-whatsapp.service 2>/dev/null | grep -qx active && echo ACTIVO || echo DETENIDO", shell=True, capture_output=True, text=True).stdout.strip()
        send_msg(ADMIN_ID, f"▶️ <b>Bot de WhatsApp INICIADO.</b>\n📊 Estado actual: <b>{st_now}</b>", MAIN_INLINE_KB)
    elif data == "lic_gh":
        r = subprocess.run("cd /root/github_release && git status -s", shell=True, capture_output=True, text=True)
        send_msg(ADMIN_ID, f"☁️ <b>ESTADO DE GITHUB</b>\n<pre>{r.stdout.strip() or 'Repositorio sincronizado al 100%'}</pre>", MAIN_INLINE_KB)
    elif data == "open_centinela":
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import centinela_clean_mod as _ccm
        _ccm.send_html(BOT_TOKEN, str(ADMIN_ID), "🛡️ <b>CENTINELA OMEGA — PANEL DE CONTROL</b>\nSelecciona una acción:")
    elif data == "act_custom_port":
        set_state("WAIT_PORT")
        send_msg(ADMIN_ID, "🔌 Escribe el número de puerto TCP/UDP que deseas abrir (ej. <code>8080</code>):")
    elif data.startswith("act_"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import centinela_clean_mod as _ccm
        _ccm.send_html(BOT_TOKEN, str(ADMIN_ID), _ccm.run_action(data))

def handle_text(cid, txt):
    low = txt.strip().lower()
    st = get_state()
    if txt.strip().lower() in ("/boveda", "/respaldos", "/backup"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        t_v, kb_v = _vgv.get_vault_menu()
        send_msg(cid, t_v, {"inline_keyboard": kb_v})
        return
    if st.startswith("WAIT_GHV_SLOT:"):
        s_id = st.split(":", 1)[1]
        set_state("")
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_gh_vault as _vgv
        _vgv.bind_token(BOT_TOKEN)
        parts = txt.strip().split(None, 2)
        ip_v = parts[0] if len(parts) > 0 else ""
        pw_v = parts[1] if len(parts) > 1 else ""
        nm_v = parts[2] if len(parts) > 2 else f"VPS {s_id}"
        if not ip_v:
            send_msg(cid, "⚠️ IP inválida.", {"inline_keyboard": [[{"text": "🔙 Volver", "callback_data": "ghv_menu"}]]})
            return
        _vgv.save_vps_slot(s_id, ip_v, pw_v, nm_v)
        t_v, kb_v = _vgv.get_node_detail(s_id)
        send_msg(cid, f"✅ <b>VPS #{s_id} guardada</b>.\n\n" + t_v, {"inline_keyboard": kb_v})
        return
    if txt.strip().lower() in ("/doctor", "/ia", "/diagnostico"):
        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None
        import vincel_ai_doctor as _vad
        t_d, kb_d = _vad.get_tg_doctor_main()
        send_msg(cid, t_d, {"inline_keyboard": kb_d})
        return
        _vgv.save_vps2(ip2, pw2)
        t_v, kb_v = _vgv.get_vault_menu()
        send_msg(cid, f"✅ Segunda VPS vinculada (<code>{ip2}</code>).\n\n" + t_v, {"inline_keyboard": kb_v})
        return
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
        send_msg(cid, r_add, {"inline_keyboard": [[{"text": "📡 Ver Mis Módems", "callback_data": "adm_modems_menu"}]]})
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

EOF_B_MOD

chmod +x /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py /usr/local/bin/vincel-vault
ln -sf /etc/thevincel/vincel_ai_doctor.py /usr/local/bin/vincel-doctor
cp -f /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py 2>/dev/null || true
python3 -m py_compile /root/licencias_api/bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py /usr/local/bin/vincel-vault
chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py /etc/thevincel/vincel_ai_doctor.py 2>/dev/null || true
systemctl restart licencias-bot.service 2>/dev/null || true
echo "✅ Suite Completa instalada y blindada con chattr +i."
