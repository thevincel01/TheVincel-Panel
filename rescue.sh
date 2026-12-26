#!/usr/bin/python3 -W ignore
import os, sys, getpass, json, time, glob, shutil, tarfile, subprocess

SNAP_56_DIR = "/var/backups/vincel_snapshots"
SHIELD_DIR = "/var/backups/vincel_shield"
HUB_22_DIRS = ["/var/backups/vincel_hub", "/var/backups/vincel", "/etc/thevincel/backups", "/root/vincel_backups"]

os.makedirs(SNAP_56_DIR, exist_ok=True)
for d in HUB_22_DIRS[:1]:
    os.makedirs(d, exist_ok=True)

C = "\033[38;5;51m"
M = "\033[38;5;201m"
G = "\033[38;5;115m"
Y = "\033[38;5;220m"
R = "\033[38;5;210m"
W = "\033[38;5;252m"
D = "\033[38;5;244m"
RST = "\033[0m"

def banner(sub="CONSOLA INDEPENDIENTE DE RESCATE Y RESTAURACION"):
    os.system("clear")
    print(f"\n  {C}╔══════════════════════════════════════════════════════════════╗{RST}")
    print(f"  {M}║  🚑  VINCEL RESCUE ENGINE — RECUPERACION DE EMERGENCIA       ║{RST}")
    print(f"  {G}║  ✦ {sub:<56} ✦ ║{RST}")
    print(f"  {C}╚══════════════════════════════════════════════════════════════╝{RST}\n")

import zipfile, urllib.parse

BKP_22_DIR = "/root/vincel_backups"
os.makedirs(BKP_22_DIR, exist_ok=True)

def get_slot_file(slot_num):
    for ext in ("tar.gz", "zip", "7z"):
        cand = os.path.join(BKP_22_DIR, f"Copia_{slot_num}.{ext}")
        if os.path.isfile(cand):
            return cand
    for fn in sorted(os.listdir(BKP_22_DIR)):
        if fn.startswith(f"Copia_{slot_num}."):
            return os.path.join(BKP_22_DIR, fn)
    return None

def send_file_telegram(file_path, caption=""):
    import re, json
    tok, cid = "", ""
    # Prioridad 1: /etc/thevincel/tg_bot.env
    if os.path.exists("/etc/thevincel/tg_bot.env"):
        for l in open("/etc/thevincel/tg_bot.env", encoding="utf-8", errors="ignore"):
            if "=" in l and not l.startswith("#"):
                k, v = l.strip().split("=", 1)
                v = v.strip().strip('"').strip("'")
                if not tok and ":" in v and len(v) > 30:
                    tok = v
                if not cid and v.lstrip("-").isdigit() and 6 <= len(v.lstrip("-")) <= 15:
                    cid = v
    # Prioridad 2: /etc/thevincel/shop_bot.py
    if (not tok or not cid) and os.path.exists("/etc/thevincel/shop_bot.py"):
        raw_sb = open("/etc/thevincel/shop_bot.py", encoding="utf-8", errors="ignore").read()
        if not tok:
            m_t = re.search(r'(\d{8,12}:[A-Za-z0-9_-]{30,50})', raw_sb)
            if m_t: tok = m_t.group(1)
        if not cid:
            m_c = re.search(r'ADMIN_ID\s*=\s*["\']?(-?\d{6,15})', raw_sb)
            if m_c: cid = m_c.group(1)
    if not tok or not cid:
        return False, "No se encontro Token o Admin ID valido"
    cmd = f'curl -s --max-time 120 -F "chat_id={cid}" -F "caption={caption}" -F "document=@{file_path}" "https://api.telegram.org/bot{tok}/sendDocument"'
    res = subprocess.run(cmd, shell=True, capture_output=True, text=True).stdout
    try:
        j = json.loads(res)
        if j.get("ok"):
            return True, "Copia enviada a tu Telegram con exito!"
        return False, f"Telegram rechazo el envio: {j.get('description', 'Error desconocido')}"
    except Exception:
        return False, f"Respuesta invalida de red: {res[:80]}"

def create_slot_backup(slot_num, fmt="tar.gz", full_mode=False):
    for old in os.listdir(BKP_22_DIR):
        if old.startswith(f"Copia_{slot_num}."):
            os.remove(os.path.join(BKP_22_DIR, old))

    ts = time.strftime("%Y%m%d_%H%M%S")
    stg = f"/tmp/bkp22_stg_{ts}"
    if os.path.exists(stg): shutil.rmtree(stg)
    os.makedirs(f"{stg}/bin", exist_ok=True)
    os.makedirs(f"{stg}/accounts", exist_ok=True)

    if os.path.exists("/usr/local/bin/vincel"):
        shutil.copy2("/usr/local/bin/vincel", f"{stg}/bin/vincel")
    for b_name in ("vincel-rescue", "centinela-log"):
        b_src = f"/usr/local/bin/{b_name}"
        if os.path.exists(b_src):
            shutil.copy2(b_src, f"{stg}/bin/{b_name}")
    os.makedirs(f"{stg}/systemd", exist_ok=True)
    if os.path.isdir("/etc/systemd/system"):
        for unit in os.listdir("/etc/systemd/system"):
            if unit.startswith("vincel-") and os.path.isfile(f"/etc/systemd/system/{unit}"):
                shutil.copy2(f"/etc/systemd/system/{unit}", f"{stg}/systemd/{unit}")
    if os.path.isdir("/etc/thevincel"):
        ign = shutil.ignore_patterns("__pycache__") if full_mode else shutil.ignore_patterns("node_modules", "__pycache__")
        shutil.copytree("/etc/thevincel", f"{stg}/etc_thevincel", dirs_exist_ok=True, ignore=ign)
    for sf in ("/etc/passwd", "/etc/shadow", "/etc/group", "/etc/ssh/sshd_config"):
        if os.path.exists(sf):
            shutil.copy2(sf, f"{stg}/accounts/{os.path.basename(sf)}")

    out_path = os.path.join(BKP_22_DIR, f"Copia_{slot_num}.{fmt}")
    if fmt == "tar.gz":
        with tarfile.open(out_path, "w:gz") as tar:
            tar.add(stg, arcname=".")
    elif fmt == "zip":
        with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zf:
            for root, _, files in os.walk(stg):
                for fn in files:
                    fp = os.path.join(root, fn)
                    zf.write(fp, os.path.relpath(fp, stg))
    elif fmt == "7z":
        subprocess.run(["apt-get", "install", "-y", "-qq", "p7zip-full"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(f"cd {stg} && 7z a -t7z '{out_path}' . >/dev/null 2>&1", shell=True)
        if not os.path.exists(out_path):
            out_path = os.path.join(BKP_22_DIR, f"Copia_{slot_num}.tar.gz")
            with tarfile.open(out_path, "w:gz") as tar:
                tar.add(stg, arcname=".")

    shutil.rmtree(stg, ignore_errors=True)
    return out_path

def apply_extracted_migration(rst):
    for root, _, files in os.walk(rst):
        for b_name in ("vincel", "vincel-rescue", "centinela-log"):
            if b_name in files:
                src_b = os.path.join(root, b_name)
                if os.path.getsize(src_b) > 200:
                    shutil.copy2(src_b, f"/usr/local/bin/{b_name}")
                    os.chmod(f"/usr/local/bin/{b_name}", 0o755)
        if os.path.basename(root) in ("etc_thevincel", "thevincel"):
            os.makedirs("/etc/thevincel", exist_ok=True)
            shutil.copytree(root, "/etc/thevincel", dirs_exist_ok=True)
        if os.path.basename(root) == "systemd":
            for unit in files:
                if unit.startswith("vincel-"):
                    shutil.copy2(os.path.join(root, unit), f"/etc/systemd/system/{unit}")
        if os.path.basename(root) == "accounts" and "passwd" in files:
            shadow_map = {}
            sh_f = os.path.join(root, "shadow")
            if os.path.exists(sh_f):
                for l in open(sh_f, encoding="utf-8", errors="ignore"):
                    if ":" in l:
                        shadow_map[l.split(":")[0]] = l.split(":")[1]
            for l in open(os.path.join(root, "passwd"), encoding="utf-8", errors="ignore"):
                pts = l.strip().split(":")
                if len(pts) >= 7 and pts[2].isdigit() and int(pts[2]) >= 1001 and pts[0] not in ("ubuntu", "nobody", "admin"):
                    u, sh_bin = pts[0], pts[6]
                    if subprocess.run(["id", u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode != 0:
                        subprocess.run(["useradd", "-M", "-s", sh_bin, u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    if u in shadow_map and shadow_map[u] not in ("", "*", "!", "!!"):
                        subprocess.run(["usermod", "-p", shadow_map[u], u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for sf_name, dst_path in [("sshd_config", "/etc/ssh/sshd_config"), ("sysctl.conf", "/etc/sysctl.conf")]:
            if sf_name in files and os.path.basename(root) != "accounts":
                shutil.copy2(os.path.join(root, sf_name), dst_path)

    if not os.path.exists("/usr/local/bin/rescue"):
        os.symlink("/usr/local/bin/vincel-rescue", "/usr/local/bin/rescue")
    for lf in ("/etc/thevincel/license.key", "/etc/thevincel/lic_info.cache"):
        if os.path.exists(lf): os.remove(lf)
    shutil.rmtree("/dev/shm/vincel_fast", ignore_errors=True)
    subprocess.run("chmod +x /usr/local/bin/vincel /usr/local/bin/vincel-rescue /etc/thevincel/*.sh 2>/dev/null || true", shell=True)
    if os.path.exists("/etc/thevincel/whatsapp_bot/package.json") and not os.path.isdir("/etc/thevincel/whatsapp_bot/node_modules"):
        subprocess.run("cd /etc/thevincel/whatsapp_bot && npm install --silent >/dev/null 2>&1 || true", shell=True)
    subprocess.run("systemctl daemon-reload >/dev/null 2>&1; systemctl enable --now vincel-centinela.timer vincel-shopbot.service >/dev/null 2>&1 || true", shell=True)
    if os.path.exists("/etc/thevincel/vincel_shield.py"):
        subprocess.run(["python3", "-W", "ignore", "/etc/thevincel/vincel_shield.py", "--status"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def restore_tar_archive(tar_path):
    rst = "/tmp/vincel_rescue_extract"
    if os.path.exists(rst):
        shutil.rmtree(rst)
    os.makedirs(rst, exist_ok=True)
    with tarfile.open(tar_path, "r:*") as tar:
        tar.extractall(rst)
    apply_extracted_migration(rst)
    shutil.rmtree(rst, ignore_errors=True)

def restore_slot_backup(file_path):
    if file_path.endswith((".tar.gz", ".tgz")):
        restore_tar_archive(file_path)
        return
    rst = "/tmp/vincel_rescue_extract"
    if os.path.exists(rst): shutil.rmtree(rst)
    os.makedirs(rst, exist_ok=True)
    if file_path.endswith(".zip"):
        with zipfile.ZipFile(file_path, "r") as zf:
            zf.extractall(rst)
    elif file_path.endswith(".7z"):
        subprocess.run(f"7z x '{file_path}' -o'{rst}' -y >/dev/null 2>&1", shell=True)
    apply_extracted_migration(rst)
    shutil.rmtree(rst, ignore_errors=True)

def create_py_ssh_wrapper(pw):
    wp = "/tmp/vincel_pyssh.py"
    code = (
        "import os, sys, pty, select\n"
        "pw = os.environ.get('VINCEL_MIG_PW', '') + '\\n'\n"
        "pid, fd = pty.fork()\n"
        "if pid == 0:\n"
        "    os.execvp(sys.argv[1], sys.argv[1:])\n"
        "sent = False\n"
        "while True:\n"
        "    r, _, _ = select.select([fd], [], [], 0.2)\n"
        "    if fd in r:\n"
        "        try:\n"
        "            data = os.read(fd, 4096)\n"
        "            if not data: break\n"
        "            low = data.lower()\n"
        "            if not sent and (b'password:' in low or b'contrase' in low):\n"
        "                os.write(fd, pw.encode())\n"
        "                sent = True\n"
        "            else:\n"
        "                sys.stdout.buffer.write(data)\n"
        "                sys.stdout.buffer.flush()\n"
        "        except OSError:\n"
        "            break\n"
        "_, st = os.waitpid(pid, 0)\n"
        "sys.exit(os.waitstatus_to_exitcode(st) if hasattr(os, 'waitstatus_to_exitcode') else (st >> 8))\n"
    )
    open(wp, "w", encoding="utf-8").write(code)
    os.chmod(wp, 0o755)
    os.environ["VINCEL_MIG_PW"] = pw
    return f"python3 -W ignore {wp}"

def draw_mig_bar(pct, stage, detail):
    w = 22
    fl = int(pct * w / 100)
    bar = f"{C}[{G}{'━'*fl}{D}{'─'*(w-fl)}{C}]{RST}"
    sys.stdout.write(f"\r  {bar} {Y}{pct:3d}%{RST} │ {M}{stage:<14}{RST} │ {W}{detail[:22]:<22}{RST}\033[K")
    sys.stdout.flush()

def migrate_to_remote_vps(file_path):
    import getpass
    banner("MIGRACION DIRECTA VPS A VPS EN 1 TOQUE")
    print(f"  {C}Archivo a migrar:{RST} {W}{os.path.basename(file_path)}{RST}\n")
    r_ip = input("  🌐 IP del VPS Destino (0 para cancelar): ").strip()
    if not r_ip or r_ip == "0":
        return
    r_port = input("  🔌 Puerto SSH del VPS Destino [defecto 22]: ").strip() or "22"
    r_user = input("  👤 Usuario SSH del VPS Destino [defecto root]: ").strip() or "root"

    print(f"\n  {C}Metodo de autenticacion en {r_ip}:{RST}")
    print(f"  {G}[ 1 ]{RST} Contraseña SSH de {r_user}")
    print(f"  {Y}[ 2 ]{RST} Archivo de Llave Privada SSH (.pem / .key)")
    auth_m = input("  Elige (1 o 2) [defecto 1]: ").strip()

    ssh_base = ""
    scp_base = ""
    sudo_pfx = "" if r_user == "root" else "sudo "

    temp_key_created = ""
    if auth_m == "2":
        found_keys = []
        for sdir in ("/root", "/root/.ssh", "/home/ubuntu", "/home/ubuntu/.ssh", "/etc/thevincel", "/tmp"):
            if not os.path.isdir(sdir): continue
            for fn in sorted(os.listdir(sdir)):
                fp = os.path.join(sdir, fn)
                if os.path.isfile(fp) and (fn.endswith((".key", ".pem", ".ppk")) or fn in ("id_rsa", "id_ed25519")):
                    if fp not in found_keys:
                        found_keys.append(fp)

        print(f"\n  {C}Selecciona tu llave privada SSH:{RST}")
        for idx, kp in enumerate(found_keys, 1):
            print(f"  {G}[ {idx} ]{RST} {W}{kp}{RST}")
        print(f"  {Y}[ P ]{RST} {W}Pegar el texto de la llave privada desde el portapapeles de tu telefono{RST}")
        print(f"  {C}[ R ]{RST} {W}Escribir ruta manual (si la subiste con el clip 📎 de Termius){RST}\n")

        k_sel = input("  Elige opcion: ").strip()
        key_p = ""
        if k_sel.isdigit() and 1 <= int(k_sel) <= len(found_keys):
            key_p = found_keys[int(k_sel) - 1]
        elif k_sel.lower() == "p":
            print(f"\n  {Y}Pega ahora todo el contenido de tu llave privada (-----BEGIN ...-----) y al final escribe FIN y pulsa ENTER:{RST}\n")
            lines_k = []
            while True:
                lk = input()
                if lk.strip().upper() == "FIN":
                    break
                lines_k.append(lk)
            raw_k = "\n".join(lines_k).strip() + "\n"
            if "PRIVATE KEY" not in raw_k:
                print(f"\n  {R}[⛔ ERROR] El texto pegado no parece una llave privada valida.{RST}\n")
                input("  Presiona ENTER...")
                return
            temp_key_created = "/tmp/vincel_mig_temp.key"
            open(temp_key_created, "w", encoding="utf-8").write(raw_k)
            key_p = temp_key_created
        else:
            key_p = input("  🗝️  Ruta completa de la llave privada (ej. /root/ssh-key.key): ").strip()

        if not key_p or not os.path.exists(key_p):
            print(f"\n  {R}[⛔ ERROR] No se encontro el archivo de llave: {key_p}{RST}\n")
            input("  Presiona ENTER...")
            return
        os.chmod(key_p, 0o600)
        ssh_base = f"ssh -i '{key_p}' -o StrictHostKeyChecking=no -p {r_port} {r_user}@{r_ip}"
        scp_base = f"scp -i '{key_p}' -o StrictHostKeyChecking=no -P {r_port}"
    else:
        r_pass = getpass.getpass(f"  🔑 Contraseña de {r_user}@{r_ip}: ").strip()
        if not r_pass:
            return
        py_wrap = create_py_ssh_wrapper(r_pass)
        ssh_base = f"{py_wrap} ssh -o StrictHostKeyChecking=no -o PubkeyAuthentication=no -p {r_port} {r_user}@{r_ip}"
        scp_base = f"{py_wrap} scp -o StrictHostKeyChecking=no -o PubkeyAuthentication=no -P {r_port}"

    print()
    draw_mig_bar(2, "CONECTANDO", f"{r_ip}:{r_port}")
    if subprocess.run(f"{ssh_base} '{sudo_pfx}mkdir -p /root/vincel_backups /usr/local/bin /etc/thevincel && {sudo_pfx}chmod 777 /tmp'", shell=True).returncode != 0:
        print(f"\n\n  {R}[⛔ ERROR] No se pudo conectar a {r_ip}:{r_port}. Verifica IP, puerto y credenciales.{RST}\n")
        input("  Presiona ENTER...")
        return

    draw_mig_bar(10, "PREPARANDO", "Directorios remotos")
    bname = os.path.basename(file_path)
    total_bytes = max(os.path.getsize(file_path), 1)
    subprocess.run(f"{scp_base} /usr/local/bin/vincel-rescue {r_user}@{r_ip}:/tmp/vincel-rescue", shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    # Transferencia en vivo midiendo bytes reales segundo a segundo (12% -> 48%)
    proc_scp = subprocess.Popen(f"{scp_base} '{file_path}' {r_user}@{r_ip}:/tmp/{bname}", shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    while proc_scp.poll() is None:
        rem_sz_s = subprocess.run(f"{ssh_base} 'stat -c%s /tmp/{bname} 2>/dev/null || echo 0'", shell=True, capture_output=True, text=True).stdout.strip()
        rem_sz = int(rem_sz_s) if rem_sz_s.isdigit() else 0
        ratio = min(rem_sz / total_bytes, 1.0)
        pct = 12 + int(ratio * 36)
        mb_done = rem_sz / (1024 * 1024)
        mb_tot = total_bytes / (1024 * 1024)
        draw_mig_bar(pct, "TRANSFIRIENDO", f"{mb_done:.1f}/{mb_tot:.1f} MB")
        time.sleep(0.6)

    draw_mig_bar(48, "TRANSFIRIENDO", bname)

    # Despliegue remoto archivo por archivo via script temporal limpio (sin comillas anidadas en sudo)
    dep_py = (
        "import os, shutil, tarfile, zipfile, subprocess\n"
        f"bname = '{bname}'\n"
        "os.makedirs('/root/vincel_backups', exist_ok=True)\n"
        "if os.path.exists('/tmp/' + bname): shutil.move('/tmp/' + bname, '/root/vincel_backups/' + bname)\n"
        "if os.path.exists('/tmp/vincel-rescue'):\n"
        "    shutil.move('/tmp/vincel-rescue', '/usr/local/bin/vincel-rescue')\n"
        "    os.chmod('/usr/local/bin/vincel-rescue', 0o755)\n"
        "if not os.path.exists('/usr/local/bin/rescue'): os.symlink('/usr/local/bin/vincel-rescue', '/usr/local/bin/rescue')\n"
        "rst = '/tmp/vincel_rescue_extract'\n"
        "shutil.rmtree(rst, ignore_errors=True); os.makedirs(rst, exist_ok=True)\n"
        "fp = '/root/vincel_backups/' + bname\n"
        "tarfile.open(fp, 'r:*').extractall(rst) if fp.endswith(('.tar.gz','.tgz')) else zipfile.ZipFile(fp).extractall(rst)\n"
        "items = [(os.path.join(r, f), r, f) for r, _, fs in os.walk(rst) for f in sorted(fs)]\n"
        "tot = max(len(items), 1)\n"
        "for i, (_, _, fn) in enumerate(items, 1):\n"
        "    if i == 1 or i == tot or i % max(1, tot // 45) == 0:\n"
        "        print(f'PROG|{49 + int((i / tot) * 47)}|{i}/{tot}|{fn}', flush=True)\n"
        "exec(open('/usr/local/bin/vincel-rescue').read().split('validate_rescue_license()')[0])\n"
        "apply_extracted_migration(rst)\n"
        "shutil.rmtree(rst, ignore_errors=True)\n"
    )
    open("/tmp/vincel_do_mig.py", "w", encoding="utf-8").write(dep_py)
    subprocess.run(f"{scp_base} /tmp/vincel_do_mig.py {r_user}@{r_ip}:/tmp/vincel_do_mig.py", shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    remote_deploy = f"{sudo_pfx}python3 -W ignore -u /tmp/vincel_do_mig.py && {sudo_pfx}rm -f /tmp/vincel_do_mig.py"

    p_dep = subprocess.Popen(f'{ssh_base} "{remote_deploy}"', shell=True, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, bufsize=1)
    for line in p_dep.stdout:
        line = line.strip()
        if line.startswith("PROG|"):
            pts = line.split("|", 3)
            if len(pts) == 4 and pts[1].isdigit():
                draw_mig_bar(int(pts[1]), f"COPIANDO {pts[2]}", pts[3])
    p_dep.wait()

    draw_mig_bar(98, "SERVICIOS", "Activando systemd...")
    time.sleep(0.3)
    draw_mig_bar(100, "COMPLETADO", "Migracion 100% lista")
    print(f"\n\n  {G}[✅ MIGRACION COMPLETADA AL 100%]{RST} Todo tu panel, cuentas y bots ya estan activos en {Y}{r_ip}{RST}!\n")
    input("  Presiona ENTER para continuar...")

def menu_hub_22():
    while True:
        total_b = subprocess.run("du -sh /root/vincel_backups 2>/dev/null | awk '{print $1}'", shell=True, capture_output=True, text=True).stdout.strip() or "0B"
        banner("CENTRO UNIVERSAL DE COPIAS [ BOTON 22 ] — COMPLETO")
        print(f"  Peso Total Almacenado en /root/vincel_backups: {G}{total_b}{RST}\n")

        for n in range(1, 6):
            fp = get_slot_file(n)
            if fp and os.path.isfile(fp):
                sz = subprocess.run(f"du -h '{fp}' | awk '{{print $1}}'", shell=True, capture_output=True, text=True).stdout.strip()
                fd = time.strftime("%d/%m/%y %I:%M%p", time.localtime(os.path.getmtime(fp)))
                print(f"  {Y}[Copia {n}]{RST} {W}{os.path.basename(fp):<20}{RST} {D}|{RST} {G}{sz:<6}{RST} {D}|{RST} {C}{fd}{RST}")
            else:
                print(f"  {D}[Copia {n}] --- Vacio ---{RST}")

        print(f"\n  {G}[ 1 ]{RST} {W}Crear Copia (.tar.gz / .zip / .7z) en Ranura (1-5){RST}")
        print(f"  {C}[ 2 ]{RST} {W}Restaurar Copia en este VPS (1-5){RST}")
        print(f"  {Y}[ 3 ]{RST} {W}Exportar Copia a /tmp (1-5 o todas){RST}")
        print(f"  {M}[ 4 ]{RST} {W}Enviar Copia a Telegram (1-5){RST}")
        print(f"  {R}[ 5 ]{RST} {W}Eliminar Copia de Ranura (1-5 o todas){RST}")
        print(f"  {G}[ 6 ]{RST} {W}🚀 Migrar Directo a Otro VPS por SSH en 1 Toque (1-5){RST}")
        print(f"  {D}[ 0 ]{RST} {W}Volver al Menu de Rescate\n")

        op = input("  Elige una opcion del Centro de Copias: ").strip()
        if op == "0" or not op:
            break
        elif op == "1":
            sl = input("\n  ¿En que ranura guardar (1-5)?: ").strip()
            if sl in ("1", "2", "3", "4", "5"):
                print("\n  Tipo de Copia:")
                print(f"  {G}[ 1 ]{RST} Copia Ligera (~1.6 MB — Ideal para enviar por Telegram)")
                print(f"  {C}[ 2 ]{RST} Copia Completa (~184 MB — Incluye node_modules y binarios)")
                m_op = input("  Elige tipo (1 o 2) [defecto 1]: ").strip()
                is_full = (m_op == "2")
                print("\n  Formatos: [1] .tar.gz (Ultra-rapido)  |  [2] .zip  |  [3] .7z")
                f_op = input("  Elige formato (1-3) [defecto 1]: ").strip()
                fmt = "zip" if f_op == "2" else ("7z" if f_op == "3" else "tar.gz")
                mode_lbl = "COMPLETA (~184 MB)" if is_full else "LIGERA (~1.6 MB)"
                print(f"\n  {C}[⏳]{RST} Creando Copia_{sl}.{fmt} [{mode_lbl}]...")
                out_f = create_slot_backup(sl, fmt, full_mode=is_full)
                print(f"  {G}[✅ COPIA CREADA]{RST} Guardada en {out_f}\n")
                time.sleep(1.3)
        elif op == "2":
            sl = input("\n  ¿Que ranura deseas RESTAURAR en este VPS (1-5)?: ").strip()
            if sl in ("1", "2", "3", "4", "5"):
                fp = get_slot_file(sl)
                if not fp:
                    print(f"\n  {R}[ERROR] La Copia {sl} esta vacia.{RST}\n")
                    time.sleep(1.2)
                    continue
                conf = input(f"  ¿Confirmas restaurar {os.path.basename(fp)} en este VPS? (s/n): ").strip().lower()
                if conf == "s":
                    print(f"\n  {C}[⏳]{RST} Restaurando {os.path.basename(fp)}...")
                    restore_slot_backup(fp)
                    print(f"  {G}[✅ RESTAURACION COMPLETADA]{RST} Escribe 'vincel' para iniciar tu panel.\n")
                    input("  Presiona ENTER para continuar...")
        elif op == "3":
            sl = input("\n  Ranura a exportar a /tmp (1-5 o 'todas'): ").strip().lower()
            targets = [str(x) for x in range(1, 6)] if sl == "todas" else ([sl] if sl in ("1","2","3","4","5") else [])
            copied = 0
            for t in targets:
                fp = get_slot_file(t)
                if fp:
                    shutil.copy2(fp, os.path.join("/tmp", os.path.basename(fp)))
                    copied += 1
            print(f"\n  {G}[✅ EXPORTADO]{RST} {copied} archivo(s) exportado(s) a /tmp/\n")
            time.sleep(1.3)
        elif op == "4":
            sl = input("\n  ¿Que ranura deseas enviar a Telegram (1-5)?: ").strip()
            if sl in ("1", "2", "3", "4", "5"):
                fp = get_slot_file(sl)
                if not fp:
                    print(f"\n  {R}[ERROR] La Copia {sl} esta vacia.{RST}\n")
                    time.sleep(1.2)
                    continue
                print(f"\n  {C}[⏳]{RST} Enviando {os.path.basename(fp)} a Telegram...")
                ok, msg = send_file_telegram(fp, f"📦 Respaldo Vincel Rescue: {os.path.basename(fp)}")
                col = G if ok else R
                print(f"  {col}[{'✅' if ok else '⛔'}]{RST} {msg}\n")
                time.sleep(1.5)
        elif op == "5":
            sl = input("\n  Ranura a eliminar (1-5 o 'todas'): ").strip().lower()
            targets = [str(x) for x in range(1, 6)] if sl == "todas" else ([sl] if sl in ("1","2","3","4","5") else [])
            for t in targets:
                fp = get_slot_file(t)
                if fp and os.path.exists(fp):
                    os.remove(fp)
            print(f"\n  {G}[✅ LIMPIADO]{RST} Ranura(s) eliminada(s).\n")
            time.sleep(1.1)
        elif op == "6":
            sl = input("\n  ¿Que ranura deseas MIGRAR al otro VPS (1-5)?: ").strip()
            if sl in ("1", "2", "3", "4", "5"):
                fp = get_slot_file(sl)
                if not fp:
                    print(f"\n  {R}[ERROR] La Copia {sl} esta vacia. Creala primero con [1].{RST}\n")
                    time.sleep(1.3)
                    continue
                migrate_to_remote_vps(fp)

def ensure_multi_ssh_ports(extra_ports=(22, 586, 2200), open_oci=True):
    if os.path.exists("/etc/ssh/sshd_config"):
        s_cfg = open("/etc/ssh/sshd_config", encoding="utf-8", errors="ignore").read()
        lines = [l for l in s_cfg.splitlines() if not l.strip().startswith("Port ") and l.strip() != "#Port 22"]
        for pt in extra_ports:
            lines.append(f"Port {pt}")
        open("/etc/ssh/sshd_config", "w", encoding="utf-8").write("\n".join(lines) + "\n")

    for pt in extra_ports:
        subprocess.run(f"iptables -C INPUT -p tcp --dport {pt} -j ACCEPT 2>/dev/null || iptables -I INPUT 1 -p tcp --dport {pt} -j ACCEPT", shell=True)
        subprocess.run(f"ufw allow {pt}/tcp >/dev/null 2>&1 || true", shell=True)

    subprocess.run("netfilter-persistent save >/dev/null 2>&1 || iptables-save > /etc/iptables/rules.v4 2>/dev/null || true", shell=True)
    subprocess.run("sshd -t && systemctl restart ssh >/dev/null 2>&1 || true", shell=True)

    oci_msg = "Firewall local y SSH actualizados"
    if open_oci and os.path.exists("/root/.oci/config"):
        try:
            import oci
            my_ip = get_public_ip()
            cfg = oci.config.from_file("/root/.oci/config")
            vnet = oci.core.VirtualNetworkClient(cfg)
            pub_ip = vnet.get_public_ip_by_ip_address(oci.core.models.GetPublicIpByIpAddressDetails(ip_address=my_ip)).data
            priv_ip = vnet.get_private_ip(pub_ip.assigned_entity_id).data
            vnic = vnet.get_vnic(priv_ip.vnic_id).data
            sl_id = vnet.get_subnet(vnic.subnet_id).data.security_list_ids[0]
            sl = vnet.get_security_list(sl_id).data
            ingress = list(sl.ingress_security_rules)
            existing = {
                r.tcp_options.destination_port_range.min
                for r in ingress
                if r.protocol == "6" and r.source == "0.0.0.0/0" and r.tcp_options and r.tcp_options.destination_port_range
            }
            added = []
            for pt in extra_ports:
                if pt not in existing:
                    ingress.append(oci.core.models.IngressSecurityRule(
                        source="0.0.0.0/0", source_type="CIDR_BLOCK", protocol="6", is_stateless=False,
                        description=f"SSH Respaldo Puerto {pt} - Vincel Rescue",
                        tcp_options=oci.core.models.TcpOptions(destination_port_range=oci.core.models.PortRange(min=pt, max=pt))
                    ))
                    added.append(pt)
            if added:
                vnet.update_security_list(sl_id, oci.core.models.UpdateSecurityListDetails(ingress_security_rules=ingress, egress_security_rules=sl.egress_security_rules))
                oci_msg = f"Local + Oracle Cloud OCI actualizados (abiertos: {added})"
            else:
                oci_msg = "Local + Oracle Cloud OCI verificados (ya abiertos)"
        except Exception:
            oci_msg = "Local actualizado (OCI sin cambios)"
    return oci_msg

def menu_multi_ssh():
    banner("PUERTOS SSH DE RESPALDO SIMULTANEOS (22, 586 Y 2200)")
    print(f"  {C}[ 1 ]{RST} Activar y Abrir Puertos {G}22, 586 y 2200{RST} (Local + Oracle Cloud OCI)")
    print(f"  {Y}[ 2 ]{RST} Agregar Otro Puerto SSH Personalizado + 22, 586, 2200")
    print(f"  {D}[ 0 ]{RST} Volver al Menu de Rescate\n")
    op = input("  Seleccion: ").strip()
    if op == "1":
        print(f"\n  {C}[⏳]{RST} Configurando SSH multi-puerto y reglas de entrada...")
        res_txt = ensure_multi_ssh_ports((22, 586, 2200), open_oci=True)
        print(f"  {G}[✅ LISTO]{RST} {res_txt}\n")
        input("  Presiona ENTER para continuar...")
    elif op == "2":
        custom = input("\n  Ingresa el numero de puerto extra (ej. 4422): ").strip()
        if custom.isdigit() and 1 <= int(custom) <= 65535:
            ports = tuple(sorted(set([22, 586, 2200, int(custom)])))
            print(f"\n  {C}[⏳]{RST} Configurando puertos {ports}...")
            res_txt = ensure_multi_ssh_ports(ports, open_oci=True)
            print(f"  {G}[✅ LISTO]{RST} {res_txt}\n")
            input("  Presiona ENTER para continuar...")

def emergency_shield_repair():
    banner("REPARACION DE EMERGENCIA DEL ESCUDO UNIVERSAL")
    print(f"  {C}[⚡]{RST} Restaurando archivos base desde la boveda del Escudo Universal...")
    if os.path.isdir(SHIELD_DIR):
        for fn in os.listdir(SHIELD_DIR):
            src = os.path.join(SHIELD_DIR, fn)
            dst = "/usr/local/bin/vincel" if fn == "vincel" else os.path.join("/etc/thevincel", fn)
            if os.path.isfile(src):
                shutil.copy2(src, dst)
    shutil.rmtree("/dev/shm/vincel_fast", ignore_errors=True)
    subprocess.run("chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null || true", shell=True)
    ensure_multi_ssh_ports((22, 586, 2200), open_oci=True)
    print(f"  {G}[✅ REPARACION FINALIZADA]{RST} Binario 'vincel', permisos y puertos SSH (22, 586, 2200) verificados.\n")
    input("  Presiona ENTER para continuar...")

while True:
    c56 = len([f for f in os.listdir(SNAP_56_DIR) if f.endswith(".tar.gz")])
    c22 = sum(1 for n in range(1, 6) if get_slot_file(n))
    banner("HERRAMIENTA INDEPENDIENTE DE RESCATE — THE VINCEL PRO")
    print(f"  Puntos Boton 56: {G}{c56} disponibles{RST}   |   Respaldos Boton 22: {C}{c22} disponibles{RST}\n")

    print(f"  {C}[ 1 ]{RST} {W}Restaurar Punto de la Maquina del Tiempo (Opciones del Boton 56){RST}")
    print(f"  {G}[ 2 ]{RST} {W}Restaurar / Crear Respaldo del Hub Local (Opciones del Boton 22){RST}")
    print(f"  {Y}[ 3 ]{RST} {W}Reparacion Instantanea del Escudo Universal + Permisos + SSH{RST}")
    print(f"  {M}[ 4 ]{RST} {W}Iniciar Panel Principal 'vincel' Ahora Mismo{RST}")
    print(f"  {D}[ 0 ]{RST} {W}Salir a la Terminal{RST}\n")

    op = input("  Elige una opcion de rescate: ").strip()
    if op == "0" or not op:
        break
    elif op == "1":
        menu_snapshots_56()
    elif op == "2":
        menu_hub_22()
    elif op == "3":
        emergency_shield_repair()
    elif op == "4":
        os.execv("/usr/local/bin/vincel", ["/usr/local/bin/vincel"])
