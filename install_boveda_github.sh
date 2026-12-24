#!/usr/bin/env bash
set -e

echo "🚀 Instalando TheVincel Bóveda GitHub PRO..."

# 1. Liberar atributos inmutables si existen
chattr -i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true
mkdir -p /etc/thevincel

# 2. Crear el motor /etc/thevincel/vincel_gh_vault.py
cat << 'EOF_PY_VAULT' > /etc/thevincel/vincel_gh_vault.py
#!/usr/bin/env python3
import os, re, sys, json, time, base64, tarfile, urllib.request, urllib.parse, subprocess, threading
from datetime import datetime

REPO = "thevincel01/TheVincel-Panel"
ENV_FILE = "/etc/thevincel/tg_bot.env"
VPS2_CFG = "/etc/thevincel/vps2_ssh_target.json"
META_FILE = "/etc/thevincel/gh_vault_meta.json"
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
    h = {"Authorization": f"token {tok}", "Accept": "application/vnd.github.v3+json", "User-Agent": "TheVincel-Vault"}
    data = json.dumps(payload).encode("utf-8") if payload else None
    if data:
        h["Content-Type"] = "application/json"
    with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=h, method=method), timeout=45) as r:
        return json.loads(r.read().decode("utf-8"))

def save_vps2(ip, pw=""):
    open(VPS2_CFG, "w", encoding="utf-8").write(json.dumps({"ip": ip.strip(), "user": "root", "pass": pw.strip()}, indent=2))
    os.chmod(VPS2_CFG, 0o600)
    if pw.strip():
        subprocess.run("which sshpass >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq sshpass)", shell=True, check=False)

def get_vault_menu():
    v2 = json.load(open(VPS2_CFG)).get("ip", "Sin configurar") if os.path.exists(VPS2_CFG) else "Sin configurar"
    meta = json.load(open(META_FILE)) if os.path.exists(META_FILE) else {}
    last_m = meta.get("main_last", "Sin copias aún")
    last_2 = meta.get("vps2_last", "Sin copias aún")
    txt = (
        "🛡️ <b>BÓVEDA DE RESPALDOS Y RESTAURACIÓN GITHUB</b>\n\n"
        f"📦 <b>Repositorio:</b> <code>{REPO}</code>\n"
        f"🖥️ <b>VPS Secundaria:</b> <code>{v2}</code>\n"
        f"🕒 <b>Último Backup Principal:</b> <code>{last_m}</code>\n"
        f"🕒 <b>Último Backup VPS2:</b> <code>{last_2}</code>\n\n"
        "Selecciona una operación:"
    )
    kb = [
        [{"text": "📤 Copiar VPS Principal", "callback_data": "ghv_bkp_main"}, {"text": "📥 Restaurar Principal", "callback_data": "ghv_rst_main"}],
        [{"text": "📤 Copiar VPS Secundaria", "callback_data": "ghv_bkp_vps2"}, {"text": "📥 Restaurar Secundaria", "callback_data": "ghv_rst_vps2"}],
        [{"text": "⚙️ Configurar IP/SSH VPS2", "callback_data": "ghv_cfg2"}, {"text": "🩺 Probar SSH VPS2", "callback_data": "ghv_ping2"}],
        [{"text": "🔙 Menú Principal", "callback_data": "lic_menu"}]
    ]
    return txt, kb

def ping_vps2():
    if not os.path.exists(VPS2_CFG):
        return "⚠️ Primero configura la IP y clave de la Segunda VPS."
    d = json.load(open(VPS2_CFG))
    ip2, pw2 = d.get("ip", ""), d.get("pass", "")
    cmd = (["sshpass", "-p", pw2, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip2}", "uptime -p"] if pw2 else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=8", f"root@{ip2}", "uptime -p"])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=15)
    if r.returncode == 0:
        return f"✅ <b>Conexión SSH Exitosa con {ip2}</b>\n⏱️ <b>Tiempo activo:</b> <code>{r.stdout.strip()}</code>"
    return f"❌ <b>No se pudo conectar a {ip2}:</b>\n<code>{(r.stderr or r.stdout)[:250]}</code>"

def _draw_progress(cid, mid, title, pct, step, logs, kb=None):
    filled = int(round(pct / 10))
    bar = "█" * filled + "░" * (10 - filled)
    body = "\n".join(logs[-15:])
    txt = f"<b>{title}</b>\n\n📊 <b>Progreso:</b> <code>[{bar}] {pct}%</code>\n⚡ <b>Fase:</b> <code>{step}</code>\n\n📋 <b>Registro detallado:</b>\n{body}"
    pl = {"chat_id": cid, "message_id": mid, "text": txt[:4000], "parse_mode": "HTML"}
    if kb:
        pl["reply_markup"] = json.dumps(kb)
    _tg("editMessageText", pl)

def run_vault_job(cid, action, target):
    ts0 = datetime.now().strftime("%H:%M:%S")
    res = _tg("sendMessage", {
        "chat_id": cid,
        "text": f"⏳ <b>INICIANDO BÓVEDA GITHUB...</b>\n\n📊 <b>Progreso:</b> <code>[░░░░░░░░░░] 0%</code>\n⚡ <b>Fase:</b> <code>Preparando entorno...</code>\n\n📋 <b>Registro:</b>\n<code>[{ts0}]</code> Conectando con GitHub API...",
        "parse_mode": "HTML"
    })
    mid = res.get("result", {}).get("message_id")
    if not mid:
        return

    def worker():
        logs = []
        bkb = {"inline_keyboard": [[{"text": "🔙 Volver a Bóveda GitHub", "callback_data": "ghv_menu"}]]}
        def log(m):
            logs.append(f"<code>[{datetime.now().strftime('%H:%M:%S')}]</code> {m}")

        try:
            if action == "backup" and target == "main":
                files = [
                    "/etc/thevincel/wa_contacts_ui.py", "/etc/thevincel/wa_topics_engine.py",
                    "/etc/thevincel/wa_live_status.py", "/etc/thevincel/tg_wa_bridge.py",
                    "/etc/thevincel/wa_to_tg_mirror.py", "/etc/thevincel/whatsapp_bot/index.js",
                    "/etc/thevincel/vincel_oci_creator.py", "/etc/thevincel/vincel_modem_ctrl.py",
                    "/etc/thevincel/vincel_ai_doctor.py", "/etc/thevincel/vincel_gh_vault.py",
                    "/root/licencias_api/bot.py", "/root/install_boveda_github.sh"
                ]
                ex = [f for f in files if os.path.exists(f)]
                log(f"Auditados {len(ex)} archivos críticos en VPS Principal.")
                pkg = "/tmp/vault_main.tgz"
                total_kb = 0.0
                with tarfile.open(pkg, "w:gz") as t:
                    for i, f in enumerate(ex, 1):
                        kb_sz = round(os.path.getsize(f) / 1024, 1)
                        total_kb += kb_sz
                        pct = 5 + int((i / (len(ex) + 3)) * 75)
                        log(f"✅ <code>{f}</code> ({kb_sz} KB)")
                        _draw_progress(cid, mid, "📤 RESPALDANDO VPS PRINCIPAL", pct, f"Empaquetando {os.path.basename(f)}...", logs)
                        t.add(f)
                        time.sleep(0.15)
                pkg_kb = round(os.path.getsize(pkg) / 1024, 1)
                log(f"📦 Paquete comprimido: <code>{pkg_kb} KB</code> (Original: {round(total_kb, 1)} KB).")
                b64 = base64.b64encode(open(pkg, "rb").read()).decode()
                os.remove(pkg)
                _draw_progress(cid, mid, "📤 RESPALDANDO VPS PRINCIPAL", 90, "Consultando SHA previo en GitHub...", logs)
                sha = ""
                try:
                    sha = _gh("sync_v218.tar.gz").get("sha", "")
                except Exception:
                    pass
                _draw_progress(cid, mid, "📤 RESPALDANDO VPS PRINCIPAL", 96, "Subiendo sync_v218.tar.gz...", logs)
                pl = {"message": f"Respaldo Bóveda VPS Principal ({len(ex)} archivos)", "content": b64}
                if sha:
                    pl["sha"] = sha
                r_gh = _gh("sync_v218.tar.gz", "PUT", pl)
                c_sha = r_gh.get("content", {}).get("sha", "")[:10]
                meta = json.load(open(META_FILE)) if os.path.exists(META_FILE) else {}
                meta["main_last"] = f"{datetime.now().strftime('%d/%m %H:%M')} ({c_sha})"
                open(META_FILE, "w").write(json.dumps(meta))
                log(f"🚀 Publicado en <code>{REPO}</code> (SHA: <code>{c_sha}</code>).")
                _draw_progress(cid, mid, "✅ RESPALDO VPS PRINCIPAL COMPLETADO", 100, "Copia verificada en GitHub", logs, bkb)

            elif action == "backup" and target == "vps2":
                d = json.load(open(VPS2_CFG))
                ip2, pw2, tok = d.get("ip", ""), d.get("pass", ""), _env().get("GH_TOKEN", "")
                log(f"🔌 Conectando por SSH a <code>root@{ip2}</code>...")
                _draw_progress(cid, mid, f"📤 RESPALDANDO VPS2 ({ip2})", 30, "Empaquetando módulos en VPS Secundaria...", logs)
                v2f = ["/etc/thevincel/wa_contacts_ui.py", "/etc/thevincel/wa_topics_engine.py", "/etc/thevincel/wa_live_status.py", "/etc/thevincel/tg_wa_bridge.py", "/etc/thevincel/wa_to_tg_mirror.py", "/etc/thevincel/whatsapp_bot/index.js"]
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/sync_vps2_capizzz.tar.gz"
                rpy = f"python3 -c 'import os,json,base64,tarfile,urllib.request; p=\"/tmp/b2.tgz\"; fs={json.dumps(v2f)}; t=tarfile.open(p,\"w:gz\"); [t.add(f) for f in fs if os.path.exists(f)]; t.close(); b=base64.b64encode(open(p,\"rb\").read()).decode(); os.remove(p); u=\"{gh_u}\"; h={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"V2\",\"Content-Type\":\"application/json\"}}; s=\"\"; \ntry: s=json.loads(urllib.request.urlopen(urllib.request.Request(u,headers=h),timeout=20).read()).get(\"sha\",\"\")\nexcept Exception: pass\npl={{\"message\":\"Respaldo Bóveda VPS2 Capizzz\",\"content\":b}}; \nif s: pl[\"sha\"]=s\nurllib.request.urlopen(urllib.request.Request(u,data=json.dumps(pl).encode(),headers=h,method=\"PUT\"),timeout=35)'"
                _draw_progress(cid, mid, f"📤 RESPALDANDO VPS2 ({ip2})", 75, "Subiendo sync_vps2_capizzz.tar.gz...", logs)
                cmd = (["sshpass", "-p", pw2, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip2}", rpy] if pw2 else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip2}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                if r.returncode == 0:
                    meta = json.load(open(META_FILE)) if os.path.exists(META_FILE) else {}
                    meta["vps2_last"] = datetime.now().strftime("%d/%m %H:%M")
                    open(META_FILE, "w").write(json.dumps(meta))
                    log("🚀 <code>sync_vps2_capizzz.tar.gz</code> subido con éxito a GitHub.")
                    _draw_progress(cid, mid, f"✅ RESPALDO VPS2 ({ip2}) COMPLETADO", 100, "Copia remota verificada", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN RESPALDO VPS2 ({ip2})", 100, "Error de conexión", logs, bkb)

            elif action == "restore" and target == "main":
                log("📥 Descargando <code>sync_v218.tar.gz</code> desde GitHub...")
                _draw_progress(cid, mid, "📥 RESTAURANDO VPS PRINCIPAL", 20, "Descargando paquete...", logs)
                data = _gh("sync_v218.tar.gz")
                pkg = "/tmp/vault_rst_m.tgz"
                open(pkg, "wb").write(base64.b64decode(data["content"]))
                subprocess.run("chattr -i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true", shell=True)
                with tarfile.open(pkg, "r:gz") as t:
                    ms = [m for m in t.getmembers() if m.isfile() and not m.name.endswith((".env", "licencias.txt")) and "auth_info" not in m.name]
                    log("🛡️ Protegiendo credenciales (.env) y sesiones WhatsApp.")
                    for i, m in enumerate(ms, 1):
                        pct = 25 + int((i / max(len(ms), 1)) * 65)
                        log(f"🔄 <code>/{m.name}</code> ({round(m.size/1024, 1)} KB)")
                        _draw_progress(cid, mid, "📥 RESTAURANDO VPS PRINCIPAL", pct, f"Extrayendo {os.path.basename(m.name)}...", logs)
                        t.extract(m, "/")
                        time.sleep(0.15)
                os.remove(pkg)
                subprocess.run("chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true", shell=True)
                log("🔒 Blindaje inmutable reactivado y servicios reiniciados.")
                _draw_progress(cid, mid, "✅ VPS PRINCIPAL RESTAURADA", 100, "Sistema restaurado y blindado", logs, bkb)
                subprocess.Popen(["bash", "-c", "sleep 2 && systemctl daemon-reload && systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service licencias-bot.service"])

            elif action == "restore" and target == "vps2":
                d = json.load(open(VPS2_CFG))
                ip2, pw2, tok = d.get("ip", ""), d.get("pass", ""), _env().get("GH_TOKEN", "")
                log(f"🔌 Conectando por SSH a <code>root@{ip2}</code>...")
                _draw_progress(cid, mid, f"📥 RESTAURANDO VPS2 ({ip2})", 40, "Aplicando archivos en VPS Secundaria...", logs)
                gh_u = "https://api." + "github" + f".com/repos/{REPO}/contents/sync_vps2_capizzz.tar.gz"
                rpy = f"python3 -c 'import urllib.request,json,base64,tarfile,os,subprocess; req=urllib.request.Request(\"{gh_u}\",headers={{\"Authorization\":\"token {tok}\",\"User-Agent\":\"V2\"}}); d=json.loads(urllib.request.urlopen(req,timeout=25).read()); open(\"/tmp/r2.tgz\",\"wb\").write(base64.b64decode(d[\"content\"])); t=tarfile.open(\"/tmp/r2.tgz\"); ms=[m for m in t.getmembers() if not m.name.endswith(\".env\") and \"auth_info\" not in m.name]; t.extractall(\"/\", members=ms); t.close(); os.remove(\"/tmp/r2.tgz\"); subprocess.run(\"systemctl restart vincel-tg-wabridge.service vincel-whatsapp.service\",shell=True)'"
                cmd = (["sshpass", "-p", pw2, "ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip2}", rpy] if pw2 else ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=15", f"root@{ip2}", rpy])
                r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                if r.returncode == 0:
                    log("✅ Archivos restaurados y servicios reiniciados en VPS2.")
                    _draw_progress(cid, mid, f"✅ VPS2 ({ip2}) RESTAURADA", 100, "Restauración remota completada", logs, bkb)
                else:
                    log(f"❌ Error SSH: <code>{(r.stderr or r.stdout)[:250]}</code>")
                    _draw_progress(cid, mid, f"❌ FALLO EN RESTAURACIÓN VPS2 ({ip2})", 100, "Error de conexión", logs, bkb)
        except Exception as e:
            log(f"❌ Excepción: <code>{e}</code>")
            _draw_progress(cid, mid, "❌ ERROR EN BÓVEDA", 100, "Operación interrumpida", logs, bkb)

    threading.Thread(target=worker, daemon=True).start()

if __name__ == "__main__":
    print(re.sub(r"<[^>]+>", "", get_vault_menu()[0]))
EOF_PY_VAULT
chmod +x /etc/thevincel/vincel_gh_vault.py
ln -sf /etc/thevincel/vincel_gh_vault.py /usr/local/bin/vincel-vault

python3 - << 'EOF_INTEGRATE_BOT'
import os, shutil, subprocess

p_bot = "/root/licencias_api/bot.py"
if not os.path.exists(p_bot):
    sys.exit(0)

bt = open(p_bot, encoding="utf-8").read()

lines = [l for l in bt.splitlines(True) if '"ghv_menu"' not in l or "if data ==" in l]
out, placed = [], False
for l in lines:
    if '"aidoc_menu"' in l and not placed:
        ind = l[:len(l) - len(l.lstrip())]
        out.append(f'{ind}[{{"text": "🛡️ Bóveda GitHub", "callback_data": "ghv_menu"}}, {{"text": "🧠 AI Doctor (Offline)", "callback_data": "aidoc_menu"}}],\n')
        placed = True
    elif '"lic_gh"' in l and "Sincronizar GitHub" in l and not placed:
        ind = l[:len(l) - len(l.lstrip())]
        out.append(f'{ind}[{{"text": "☁️ Sincronizar GitHub", "callback_data": "lic_gh"}}, {{"text": "🛡️ Bóveda GitHub", "callback_data": "ghv_menu"}}],\n')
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
        '    if data == "ghv_ping2":\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        send_msg(ADMIN_ID, _vgv.ping_vps2(), {"inline_keyboard": [[{"text": "🔙 Volver a Bóveda", "callback_data": "ghv_menu"}]]})\n'
        '        return\n'
        '    if data == "ghv_cfg2":\n'
        '        set_state("WAIT_GHV_VPS2")\n'
        '        send_msg(ADMIN_ID, "⚙️ <b>CONFIGURAR SEGUNDA VPS (CAPIZZZ)</b>\\n\\nEnvía en una línea:\\n<code>IP_PUBLICA CONTRASEÑA_ROOT</code>", {"inline_keyboard": [[{"text": "❌ Cancelar", "callback_data": "ghv_menu"}]]})\n'
        '        return\n'
        '    if data in ("ghv_bkp_main", "ghv_bkp_vps2"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        _vgv.run_vault_job(ADMIN_ID, "backup", "main" if data == "ghv_bkp_main" else "vps2")\n'
        '        return\n'
        '    if data in ("ghv_rst_main", "ghv_rst_vps2"):\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        _vgv.run_vault_job(ADMIN_ID, "restore", "main" if data == "ghv_rst_main" else "vps2")\n'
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
        '    if st == "WAIT_GHV_VPS2":\n'
        '        set_state("")\n'
        '        sys.path.insert(0, "/etc/thevincel") if "/etc/thevincel" not in sys.path else None\n'
        '        import vincel_gh_vault as _vgv\n'
        '        _vgv.bind_token(BOT_TOKEN)\n'
        '        parts = txt.strip().split(None, 1)\n'
        '        ip2, pw2 = (parts[0] if parts else ""), (parts[1] if len(parts) > 1 else "")\n'
        '        if not ip2:\n'
        '            send_msg(cid, "⚠️ IP inválida.", {"inline_keyboard": [[{"text": "🔙 Volver", "callback_data": "ghv_menu"}]]})\n'
        '            return\n'
        '        _vgv.save_vps2(ip2, pw2)\n'
        '        t_v, kb_v = _vgv.get_vault_menu()\n'
        '        send_msg(cid, f"✅ Segunda VPS vinculada (<code>{ip2}</code>).\\n\\n" + t_v, {"inline_keyboard": kb_v})\n'
        '        return\n'
    )
    bt = bt.replace('    st = get_state()\n', '    st = get_state()\n' + sts, 1)

open(p_bot, "w", encoding="utf-8").write(bt)
subprocess.run(["python3", "-m", "py_compile", p_bot], check=True)
subprocess.run(["python3", "-m", "py_compile", "/etc/thevincel/vincel_gh_vault.py"], check=True)

for dst in ("/etc/thevincel/tg_lic_bot.py", "/var/backups/vincel_shield/tg_lic_bot.py", "/var/backups/vincel_shield/bot.py"):
    if os.path.exists(os.path.dirname(dst)):
        shutil.copy2(p_bot, dst)
EOF_INTEGRATE_BOT

chattr +i /root/licencias_api/bot.py /etc/thevincel/tg_lic_bot.py /etc/thevincel/vincel_gh_vault.py 2>/dev/null || true
systemctl restart licencias-bot.service
echo "✅ Instalación completada y blindada con chattr +i."
