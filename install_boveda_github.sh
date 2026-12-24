#!/usr/bin/env bash
set -e

echo "🚀 Instalando TheVincel Bóveda GitHub PRO (Multi-VPS hasta 10 servidores)..."
chattr -i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true
mkdir -p /etc/thevincel

cat << 'EOF_PY_10VPS' > /etc/thevincel/vincel_gh_vault.py
#!/usr/bin/env python3
import os, re, sys, json, time, base64, tarfile, urllib.request, urllib.parse, subprocess, threading
from datetime import datetime

REPO = "thevincel01/TheVincel-Panel"
ENV_FILE = "/etc/thevincel/tg_bot.env"
VPS_LIST_CFG = "/etc/thevincel/vps_vault_nodes.json"
_BOT_TOK_VAL = ""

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
    h = {"Authorization": f"token {tok}", "Accept": "application/vnd.github.v3+json", "User-Agent": "TheVincel-Vault10"}
    data = json.dumps(payload).encode("utf-8") if payload else None
    if data:
        h["Content-Type"] = "application/json"
    with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=h, method=method), timeout=45) as r:
        return json.loads(r.read().decode("utf-8"))

def load_nodes():
    if os.path.exists(VPS_LIST_CFG):
        try:
            d = json.load(open(VPS_LIST_CFG, encoding="utf-8"))
            if isinstance(d, dict):
                return d
        except Exception:
            pass
    # VPS 1 es siempre la VPS Principal local por defecto
    nodes = {"1": {"name": "VPS Principal (Local)", "ip": "LOCAL", "pass": "", "last": "Sin copias"}}
    if os.path.exists("/etc/thevincel/vps2_ssh_target.json"):
        v2 = json.load(open("/etc/thevincel/vps2_ssh_target.json"))
        nodes["2"] = {"name": "VPS 2 (Capizzz)", "ip": v2.get("ip", ""), "pass": v2.get("pass", ""), "last": "Sin copias"}
    save_nodes(nodes)
    return nodes

def save_nodes(d):
    open(VPS_LIST_CFG, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False))
    os.chmod(VPS_LIST_CFG, 0o600)

def save_vps_slot(slot, ip, pw="", name=""):
    slot = str(slot)
    nodes = load_nodes()
    label = name.strip() or (f"VPS {slot}" if slot != "1" else "VPS Principal (Local)")
    nodes[slot] = {"name": label, "ip": ip.strip(), "pass": pw.strip(), "last": nodes.get(slot, {}).get("last", "Sin copias")}
    save_nodes(nodes)
    if pw.strip():
        subprocess.run("which sshpass >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq sshpass)", shell=True, check=False)

def delete_vps_slot(slot):
    slot = str(slot)
    if slot == "1":
        return
    nodes = load_nodes()
    nodes.pop(slot, None)
    save_nodes(nodes)

def get_vault_menu():
    nodes = load_nodes()
    txt = (
        "🛡️ <b>BÓVEDA MULTI-VPS GITHUB (CAPACIDAD: 10 VPS)</b>\n\n"
        f"📦 <b>Repositorio:</b> <code>{REPO}</code>\n"
        f"🖥️ <b>Servidores activos:</b> <code>{len(nodes)} / 10</code>\n\n"
        "Selecciona una VPS para respaldar, restaurar o configurar:"
    )
    kb = []
    for i in range(1, 11):
        s = str(i)
        if s in nodes:
            n = nodes[s]
            lbl = f"🖥️ {i}. {n['name']} ({n['ip']})"
            kb.append([{"text": lbl[:36], "callback_data": f"ghv_node:{i}"}])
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
    txt = (
        f"🖥️ <b>PANEL DE RESPALDO — {n['name']}</b>\n\n"
        f"🔢 <b>Slot:</b> <code>#{slot} de 10</code>\n"
        f"🌐 <b>IP / Destino:</b> <code>{n['ip']}</code>\n"
        f"🕒 <b>Último Backup:</b> <code>{n.get('last', 'Sin copias')}</code>\n"
        f"📦 <b>Archivo GitHub:</b> <code>sync_vps{slot}.tar.gz</code>\n\n"
        "Elige una acción:"
    )
    kb = [
        [{"text": "📤 Copiar a GitHub", "callback_data": f"ghv_bkp:{slot}"}, {"text": "📥 Restaurar desde GH", "callback_data": f"ghv_rst:{slot}"}],
    ]
    if slot != "1":
        kb.append([{"text": "🩺 Probar SSH", "callback_data": f"ghv_ping:{slot}"}, {"text": "⚙️ Editar IP/Clave", "callback_data": f"ghv_cfg:{slot}"}])
        kb.append([{"text": "🗑️ Eliminar VPS", "callback_data": f"ghv_del:{slot}"}])
    kb.append([{"text": "🔙 Lista de 10 VPS", "callback_data": "ghv_menu"}])
    return txt, kb
EOF_PY_10VPS

cat << 'EOF_PY_10VPS_B' >> /etc/thevincel/vincel_gh_vault.py

def ping_node(slot):
    n = load_nodes().get(str(slot), {})
    ip, pw = n.get("ip", ""), n.get("pass", "")
    if not ip or ip == "LOCAL":
        return "✅ <b>VPS Principal (Local) operativa.</b>"
    cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip}", "uptime -p"] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip}", "uptime -p"])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=15)
    if r.returncode == 0:
        return f"✅ <b>Conexión SSH Exitosa con {n.get('name')} ({ip})</b>\n⏱️ <b>Uptime:</b> <code>{r.stdout.strip()}</code>"
    return f"❌ <b>Fallo SSH con {ip}:</b>\n<code>{(r.stderr or r.stdout)[:250]}</code>"

def _draw_progress(cid, mid, title, pct, step, logs, kb=None):
    filled = int(round(pct / 10))
    bar = "█" * filled + "░" * (10 - filled)
    body = "\n".join(logs[-15:])
    txt = f"<b>{title}</b>\n\n📊 <b>Progreso:</b> <code>[{bar}] {pct}%</code>\n⚡ <b>Fase:</b> <code>{step}</code>\n\n📋 <b>Registro detallado:</b>\n{body}"
    pl = {"chat_id": cid, "message_id": mid, "text": txt[:4000], "parse_mode": "HTML"}
    if kb:
        pl["reply_markup"] = json.dumps(kb)
    _tg("editMessageText", pl)

def run_vault_job(cid, action, slot):
    slot = str(slot)
    nodes = load_nodes()
    n = nodes.get(slot, {})
    ip, pw, vname = n.get("ip", ""), n.get("pass", ""), n.get("name", f"VPS {slot}")
    gh_file = "sync_v218.tar.gz" if slot == "1" else f"sync_vps{slot}.tar.gz"

    ts0 = datetime.now().strftime("%H:%M:%S")
    res = _tg("sendMessage", {
        "chat_id": cid,
        "text": f"⏳ <b>INICIANDO BÓVEDA — {vname}</b>\n\n📊 <b>Progreso:</b> <code>[░░░░░░░░░░] 0%</code>\n⚡ <b>Fase:</b> <code>Inicializando...</code>\n\n📋 <b>Registro:</b>\n<code>[{ts0}]</code> Preparando operación...",
        "parse_mode": "HTML"
    })
    mid = res.get("result", {}).get("message_id")
    if not mid:
        return

    def worker():
        logs = []
        bkb = {"inline_keyboard": [[{"text": f"🔙 Volver a {vname}", "callback_data": f"ghv_node:{slot}"}]]}
        def log(m):
            logs.append(f"<code>[{datetime.now().strftime('%H:%M:%S')}]</code> {m}")

        try:
            files = [
                "/etc/thevincel/wa_contacts_ui.py", "/etc/thevincel/wa_topics_engine.py",
                "/etc/thevincel/wa_live_status.py", "/etc/thevincel/tg_wa_bridge.py",
                "/etc/thevincel/wa_to_tg_mirror.py", "/etc/thevincel/whatsapp_bot/index.js",
                "/etc/thevincel/vincel_oci_creator.py", "/etc/thevincel/vincel_modem_ctrl.py",
                "/etc/thevincel/vincel_ai_doctor.py", "/etc/thevincel/vincel_gh_vault.py",
                "/root/licencias_api/bot.py", "/root/install_boveda_github.sh"
            ]
            if action == "backup" and (slot == "1" or ip == "LOCAL"):
                ex = [f for f in files if os.path.exists(f)]
                log(f"Auditados {len(ex)} módulos en {vname}.")
                pkg = "/tmp/vault_slot1.tgz"
                with tarfile.open(pkg, "w:gz") as t:
                    for i, f in enumerate(ex, 1):
                        kb_sz = round(os.path.getsize(f) / 1024, 1)
                        pct = 5 + int((i / (len(ex) + 3)) * 75)
                        log(f"✅ <code>{os.path.basename(f)}</code> ({kb_sz} KB)")
                        _draw_progress(cid, mid, f"📤 RESPALDANDO {vname.upper()}", pct, f"Empaquetando {os.path.basename(f)}...", logs)
                        t.add(f)
                        time.sleep(0.12)
                b64 = base64.b64encode(open(pkg, "rb").read()).decode()
                os.remove(pkg)
                _draw_progress(cid, mid, f"📤 RESPALDANDO {vname.upper()}", 92, f"Subiendo {gh_file}...", logs)
                sha = ""
                try:
                    sha = _gh(gh_file).get("sha", "")
                except Exception:
                    pass
                pl = {"message": f"Respaldo {vname} ({len(ex)} archivos)", "content": b64}
                if sha:
                    pl["sha"] = sha
                r_gh = _gh(gh_file, "PUT", pl)
                c_sha = r_gh.get("content", {}).get("sha", "")[:10]
                nodes[slot]["last"] = f"{datetime.now().strftime('%d/%m %H:%M')} ({c_sha})"
                save_nodes(nodes)
                log(f"🚀 Commit SHA: <code>{c_sha}</code>")
                _draw_progress(cid, mid, f"✅ {vname.upper()} RESPALDADA", 100, "Copia verificada en GitHub", logs, bkb)

            elif action == "backup":
                tok = _env().get("GH_TOKEN", "")
                log(f"🔌 Túnel SSH hacia <code>root@{ip}</code>...")
                _draw_progress(cid, mid, f"📤 RESPALDANDO {vname.upper()} ({ip})", 45, "Empaquetando y subiendo desde nodo remoto...", logs)
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/{gh_file}"
                rpy = f"python3 -c 'import os,json,base64,tarfile,urllib.request; p=\"/tmp/bs.tgz\"; fs={json.dumps(files[:6])}; t=tarfile.open(p,\"w:gz\"); [t.add(f) for f in fs if os.path.exists(f)]; t.close(); b=base64.b64encode(open(p,\"rb\").read()).decode(); os.remove(p); u=\"{gh_u}\"; h={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"V10\",\"Content-Type\":\"application/json\"}}; s=\"\"; \ntry: s=json.loads(urllib.request.urlopen(urllib.request.Request(u,headers=h),timeout=20).read()).get(\"sha\",\"\")\nexcept Exception: pass\npl={{\"message\":\"Respaldo {vname}\",\"content\":b}}; \nif s: pl[\"sha\"]=s\nurllib.request.urlopen(urllib.request.Request(u,data=json.dumps(pl).encode(),headers=h,method=\"PUT\"),timeout=35)'"
                cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                if r.returncode == 0:
                    nodes[slot]["last"] = datetime.now().strftime("%d/%m %H:%M")
                    save_nodes(nodes)
                    log(f"🚀 <code>{gh_file}</code> publicado en GitHub.")
                    _draw_progress(cid, mid, f"✅ {vname.upper()} RESPALDADA", 100, "Copia remota verificada", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN {vname.upper()}", 100, "Error de conexión SSH", logs, bkb)

            elif action == "restore" and (slot == "1" or ip == "LOCAL"):
                log(f"📥 Descargando <code>{gh_file}</code>...")
                _draw_progress(cid, mid, f"📥 RESTAURANDO {vname.upper()}", 25, "Descargando paquete...", logs)
                data = _gh(gh_file)
                pkg = "/tmp/vault_rst_s1.tgz"
                open(pkg, "wb").write(base64.b64decode(data["content"]))
                subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true", shell=True)
                with tarfile.open(pkg, "r:gz") as t:
                    ms = [m for m in t.getmembers() if m.isfile() and not m.name.endswith((".env", "licencias.txt")) and "auth_info" not in m.name]
                    for i, m in enumerate(ms, 1):
                        pct = 30 + int((i / max(len(ms), 1)) * 60)
                        log(f"🔄 <code>/{m.name}</code> ({round(m.size/1024, 1)} KB)")
                        _draw_progress(cid, mid, f"📥 RESTAURANDO {vname.upper()}", pct, f"Extrayendo {os.path.basename(m.name)}...", logs)
                        t.extract(m, "/")
                        time.sleep(0.12)
                os.remove(pkg)
                subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true", shell=True)
                log("🔒 Blindaje reactivado y servicios reiniciados.")
                _draw_progress(cid, mid, f"✅ {vname.upper()} RESTAURADA", 100, "Restauración completada", logs, bkb)
                subprocess.Popen(["bash", "-c", "sleep 2 && systemctl daemon-reload && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service"])

            elif action == "restore":
                tok = _env().get("GH_TOKEN", "")
                log(f"🔌 Conectando por SSH a <code>root@{ip}</code>...")
                _draw_progress(cid, mid, f"📥 RESTAURANDO {vname.upper()} ({ip})", 45, "Aplicando archivos remotos...", logs)
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/{gh_file}"
                rpy = f"python3 -c 'import urllib.request,json,base64,tarfile,os,subprocess; req=urllib.request.Request(\"{gh_u}\",headers={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"V10\"}}); d=json.loads(urllib.request.urlopen(req,timeout=25).read()); open(\"/tmp/rs.tgz\",\"wb\").write(base64.b64decode(d[\"content\"])); t=tarfile.open(\"/tmp/rs.tgz\"); ms=[m for m in t.getmembers() if not m.name.endswith(\".env\") and \"auth_info\" not in m.name]; t.extractall(\"/\", members=ms); t.close(); os.remove(\"/tmp/rs.tgz\"); subprocess.run(\"systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service\",shell=True)'"
                cmd = (["sshpass", "-p", pw, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy] if pw else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                if r.returncode == 0:
                    log(f"✅ Archivos restaurados y servicios reiniciados en {vname}.")
                    _draw_progress(cid, mid, f"✅ {vname.upper()} RESTAURADA", 100, "Restauración remota completada", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN {vname.upper()}", 100, "Error de conexión SSH", logs, bkb)
        except Exception as e:
            log(f"❌ Excepción: <code>{e}</code>")
            _draw_progress(cid, mid, "❌ ERROR EN BÓVEDA", 100, "Operación interrumpida", logs, bkb)

    threading.Thread(target=worker, daemon=True).start()

if __name__ == "__main__":
    print(re.sub(r"<[^>]+>", "", get_vault_menu()[0]))
EOF_PY_10VPS_B

chmod +x /etc/thevincel/vincel_gh_vault.py
ln -sf /etc/thevincel/vincel_gh_vault.py /usr/local/bin/vincel-vault

python3 - << 'EOF_INTEGRATE_10VPS_BOT'
import os, sys, shutil, subprocess

p_bot = "/root/licencias_api/bot.py"
if not os.path.exists(p_bot):
    sys.exit(0)

bt = open(p_bot, encoding="utf-8").read()
lines = [l for l in bt.splitlines(True) if '"ghv_menu"' not in l or "if data ==" in l]
out, placed = [], False
for l in lines:
    if '"aidoc_menu"' in l and not placed:
        ind = l[:len(l) - len(l.lstrip())]
        out.append(f'{ind}[{{"text": "🛡️ Bóveda 10 VPS", "callback_data": "ghv_menu"}}, {{"text": "🧠 AI Doctor (Offline)", "callback_data": "aidoc_menu"}}],\n')
        placed = True
    elif '"lic_gh"' in l and "Sincronizar GitHub" in l and not placed:
        ind = l[:len(l) - len(l.lstrip())]
        out.append(f'{ind}[{{"text": "☁️ Sincronizar GitHub", "callback_data": "lic_gh"}}, {{"text": "🛡️ Bóveda 10 VPS", "callback_data": "ghv_menu"}}],\n')
        placed = True
    else:
        out.append(l)
bt = "".join(out)

if 'data == "ghv_menu"' not in bt:
    cbs = (
        '    if data == "ghv_menu":\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        t_v, kb_v = _vgv.get_vault_menu()\n'
        '        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
        '    if data.startswith("ghv_node:"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        t_v, kb_v = _vgv.get_node_detail(data.split(":", 1)[1])\n'
        '        send_msg(ADMIN_ID, t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
        '    if data.startswith("ghv_ping:"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        s_id = data.split(":", 1)[1]\n'
        '        send_msg(ADMIN_ID, _vgv.ping_node(s_id), {"inline_keyboard": [[{"text": "🔙 Volver a VPS", "callback_data": f"ghv_node:{s_id}"}]]})\n'
        '        return\n'
        '    if data.startswith("ghv_del:"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.delete_vps_slot(data.split(":", 1)[1])\n'
        '        t_v, kb_v = _vgv.get_vault_menu()\n'
        '        send_msg(ADMIN_ID, "🗑️ VPS eliminada.\\n\\n" + t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
        '    if data.startswith("ghv_cfg:"):\n'
        '        s_id = data.split(":", 1)[1]\n'
        '        set_state(f"WAIT_GHV_SLOT:{s_id}")\n'
        '        send_msg(ADMIN_ID, f"⚙️ <b>CONFIGURAR VPS #{s_id}</b>\\n\\nEnvía en una línea:\\n<code>IP_PUBLICA CLAVE_ROOT NombreOpcional</code>", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "ghv_menu"}]]})\n'
        '        return\n'
        '    if data.startswith(("ghv_bkp:", "ghv_rst:")):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        act, s_id = data.split(":", 1)\n'
        '        _vgv.run_vault_job(ADMIN_ID, "backup" if act == "ghv_bkp" else "restore", s_id)\n'
        '        return\n'
    )
    bt = bt.replace('    set_state("")\n', '    set_state("")\n' + cbs, 1)

if '"/boveda"' not in bt:
    sts = (
        '    if txt.strip().lower() in ("/boveda", "/respaldos", "/backup"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        t_v, kb_v = _vgv.get_vault_menu()\n'
        '        send_msg(cid, t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
        '    if st.startswith("WAIT_GHV_SLOT:"):\n'
        '        s_id = st.split(":", 1)[1]\n'
        '        set_state("")\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        parts = txt.strip().split(None, 2)\n'
        '        ip_v = parts[0] if len(parts) > 0 else ""\n'
        '        pw_v = parts[1] if len(parts) > 1 else ""\n'
        '        nm_v = parts[2] if len(parts) > 2 else f"VPS {s_id}"\n'
        '        if not ip_v:\n'
        '            send_msg(cid, "⚠️ IP inválida.", {"inline_keyboard": [[{"text": "🔙 Volver", "callback_data": "ghv_menu"}]]})\n'
        '            return\n'
        '        _vgv.save_vps_slot(s_id, ip_v, pw_v, nm_v)\n'
        '        t_v, kb_v = _vgv.get_node_detail(s_id)\n'
        '        send_msg(cid, f"✅ <b>VPS #{s_id} guardada</b>.\\n\\n" + t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
    )
    bt = bt.replace('    st = get_state()\n', '    st = get_state()\n' + sts, 1)

open(p_bot, "w", encoding="utf-8").write(bt)
subprocess.run(["python3", "-m", "py_compile", p_bot], check=True)
subprocess.run(["python3", "-m", "py_compile", "/etc/thevincel/vincel_gh_vault.py"], check=True)

for dst in ("/etc/thevincel/tg_lic_bot.py", "/var/backups/vincel_shield/tg_lic_bot.py", "/var/backups/vincel_shield/bot.py"):
    if os.path.exists(os.path.dirname(dst)):
        shutil.copy2(p_bot, dst)
EOF_INTEGRATE_10VPS_BOT

chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true
systemctl restart licencias-bot.service
echo "✅ Bóveda Multi-VPS (hasta 10 servidores) instalada y blindada."
