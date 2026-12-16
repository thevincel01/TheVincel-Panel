#!/usr/bin/env python3
import os, sys, json, time, glob, shutil, tarfile, subprocess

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

def find_hub22_backups():
    found = list()
    seen = set()
    for base in HUB_22_DIRS:
        if not os.path.isdir(base):
            continue
        for fn in sorted(os.listdir(base), reverse=True):
            fp = os.path.join(base, fn)
            if fp in seen:
                continue
            if fn.endswith((".tar.gz", ".tgz", ".zip")) or os.path.isdir(fp):
                seen.add(fp)
                found.append(fp)
    return found

def restore_tar_archive(tar_path):
    rst = "/tmp/vincel_rescue_extract"
    if os.path.exists(rst):
        shutil.rmtree(rst)
    os.makedirs(rst, exist_ok=True)
    with tarfile.open(tar_path, "r:*") as tar:
        tar.extractall(rst)

    # Buscar binario vincel en cualquier subcarpeta del respaldo
    for root, dirs, files in os.walk(rst):
        if "vincel" in files:
            src_bin = os.path.join(root, "vincel")
            if os.path.getsize(src_bin) > 5000:
                shutil.copy2(src_bin, "/usr/local/bin/vincel")
                os.chmod("/usr/local/bin/vincel", 0o755)
        if os.path.basename(root) in ("etc_thevincel", "thevincel"):
            os.makedirs("/etc/thevincel", exist_ok=True)
            shutil.copytree(root, "/etc/thevincel", dirs_exist_ok=True)
        for sf_name, dst_path in [("sshd_config", "/etc/ssh/sshd_config"), ("sysctl.conf", "/etc/sysctl.conf")]:
            if sf_name in files:
                shutil.copy2(os.path.join(root, sf_name), dst_path)

    shutil.rmtree(rst, ignore_errors=True)
    shutil.rmtree("/dev/shm/vincel_fast", ignore_errors=True)
    subprocess.run("chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null || true", shell=True)
    subprocess.run("sysctl -p >/dev/null 2>&1; systemctl reload ssh >/dev/null 2>&1 || true", shell=True)
    if os.path.exists("/etc/thevincel/vincel_shield.py"):
        subprocess.run(["python3", "-W", "ignore", "/etc/thevincel/vincel_shield.py", "--status"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def menu_snapshots_56():
    while True:
        banner("MAQUINA DEL TIEMPO [ BOTON 56 ] — PUNTOS DE RESTAURACION")
        snaps = sorted([f for f in os.listdir(SNAP_56_DIR) if f.endswith(".tar.gz")], reverse=True)
        if not snaps:
            print(f"  {Y}No hay puntos de restauracion del Boton 56 guardados todavia.{RST}\n")
        else:
            for idx, fn in enumerate(snaps, 1):
                lbl = fn.replace("snap_", "").replace(".tar.gz", "")
                sz = os.path.getsize(os.path.join(SNAP_56_DIR, fn)) // 1024
                print(f"  {C}[ {idx:02d} ]{RST} Punto Profundo: {W}{lbl}{RST}  {D}({sz} KB){RST}")
            print()

        if snaps:
            print(f"  {G}[ # ]{RST} Escribe el numero (#) para RESTAURAR ese punto exacto")
        print(f"  {D}[ 0 ]{RST} Volver al Menu de Rescate\n")
        op = input("  Seleccion: ").strip()
        if op == "0" or not op:
            break
        if op.isdigit() and 1 <= int(op) <= len(snaps):
            chosen = os.path.join(SNAP_56_DIR, snaps[int(op) - 1])
            conf = input(f"\n  ¿Confirmas restaurar todo el sistema a {snaps[int(op) - 1]}? (s/n): ").strip().lower()
            if conf == "s":
                print(f"\n  {C}[⏳]{RST} Restaurando archivos, configuracion de red y modulos...")
                restore_tar_archive(chosen)
                print(f"  {G}[✅ RESTAURACION EXITOSA]{RST} Ya puedes iniciar el panel escribiendo: {Y}vincel{RST}\n")
                input("  Presiona ENTER para continuar...")

def menu_hub_22():
    while True:
        banner("HUB DE RESPALDOS LOCALES [ BOTON 22 ] — RESTAURACION")
        bks = find_hub22_backups()
        if not bks:
            print(f"  {Y}No se encontraron archivos en el Hub de Respaldos Locales (Boton 22).{RST}\n")
        else:
            for idx, fp in enumerate(bks, 1):
                name = os.path.basename(fp)
                sz = (os.path.getsize(fp) // 1024) if os.path.isfile(fp) else 0
                print(f"  {C}[ {idx:02d} ]{RST} Respaldo: {W}{name}{RST}  {D}({sz} KB — {os.path.dirname(fp)}){RST}")
            print()

        print(f"  {M}[ C ]{RST} Crear Nuevo Respaldo Local Completo Ahora Mismo")
        if bks:
            print(f"  {G}[ # ]{RST} Escribe el numero (#) para RESTAURAR ese respaldo del Boton 22")
        print(f"  {D}[ 0 ]{RST} Volver al Menu de Rescate\n")
        op = input("  Seleccion: ").strip().lower()
        if op == "0" or not op:
            break
        elif op == "c":
            ts = time.strftime("%Y%m%d_%H%M%S")
            out_tar = os.path.join(HUB_22_DIRS[0], f"vincel_hub22_{ts}.tar.gz")
            stg = f"/tmp/hub22_{ts}"
            os.makedirs(f"{stg}/bin", exist_ok=True)
            if os.path.exists("/usr/local/bin/vincel"):
                shutil.copy2("/usr/local/bin/vincel", f"{stg}/bin/vincel")
            if os.path.isdir("/etc/thevincel"):
                shutil.copytree("/etc/thevincel", f"{stg}/etc_thevincel", dirs_exist_ok=True, ignore=shutil.ignore_patterns("node_modules", "__pycache__"))
            with tarfile.open(out_tar, "w:gz") as tar:
                tar.add(stg, arcname=".")
            shutil.rmtree(stg, ignore_errors=True)
            print(f"\n  {G}[✅ RESPALDO CREADO]{RST} Guardado en {out_tar}\n")
            time.sleep(1.3)
        elif op.isdigit() and 1 <= int(op) <= len(bks):
            chosen = bks[int(op) - 1]
            conf = input(f"\n  ¿Confirmas restaurar el respaldo {os.path.basename(chosen)}? (s/n): ").strip().lower()
            if conf == "s":
                print(f"\n  {C}[⏳]{RST} Restaurando respaldo local...")
                if os.path.isfile(chosen) and chosen.endswith((".tar.gz", ".tgz")):
                    restore_tar_archive(chosen)
                elif os.path.isdir(chosen):
                    shutil.copytree(chosen, "/etc/thevincel", dirs_exist_ok=True)
                print(f"  {G}[✅ COMPLETADO]{RST} Respaldo restaurado correctamente. Prueba escribir: {Y}vincel{RST}\n")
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
    subprocess.run("iptables -C INPUT -p tcp --dport 22 -j ACCEPT 2>/dev/null || iptables -I INPUT 1 -p tcp --dport 22 -j ACCEPT", shell=True)
    print(f"  {G}[✅ REPARACION FINALIZADA]{RST} Binario 'vincel', permisos y puerto 22 verificados.\n")
    input("  Presiona ENTER para continuar...")

import datetime, urllib.request

KEY_FILE = "/etc/thevincel/license.key"
LIC_RAW_URL = "https://raw." + "githubusercontent." + "com/thevincel01/TheVincel-Panel/main/licencias.txt"

def get_public_ip():
    for srv in ("https://ifconfig.me", "https://ipify.org"):
        try:
            ip = urllib.request.urlopen(srv, timeout=4).read().decode().strip()
            if ip and "." in ip:
                return ip
        except Exception:
            pass
    return os.popen("hostname -I | awk '{print $1}'").read().strip()

def validate_rescue_license():
    my_ip = get_public_ip()
    saved_key = open(KEY_FILE, encoding="utf-8", errors="ignore").read().strip() if os.path.exists(KEY_FILE) else ""

    for attempt in range(1, 4):
        banner("VERIFICACION OFICIAL DE LICENCIA — VINCEL RESCUE")
        print(f"  {D}IP del Servidor:{RST} {W}{my_ip}{RST}   |   {D}Intento {attempt}/3{RST}\n")
        if saved_key:
            print(f"  {G}[🔑]{RST} Serial detectado en VPS: {Y}{saved_key}{RST}")
            in_key = input("  Pulsa ENTER para validar este serial o escribe otro (0 para salir): ").strip().upper()
            if in_key == "0":
                sys.exit(0)
            serial = in_key if in_key else saved_key.upper()
        else:
            serial = input("  🔑 Ingresa tu SERIAL / LICENCIA oficial (0 para salir): ").strip().upper()
            if serial == "0" or not serial:
                sys.exit(0)

        try:
            raw = urllib.request.urlopen(LIC_RAW_URL + f"?t={int(time.time())}", timeout=8).read().decode("utf-8", errors="ignore")
            matched = None
            for line in raw.splitlines():
                pts = [x.strip() for x in line.split("|")]
                if len(pts) >= 3 and pts[0].upper() == serial:
                    matched = pts
                    break

            if not matched:
                print(f"\n  {R}[⛔ LICENCIA INVALIDA] El serial '{serial}' no existe en el servidor oficial.{RST}\n")
                time.sleep(1.5)
                saved_key = ""
                continue

            allowed_ip = matched[1]
            if allowed_ip not in (my_ip, "ANY"):
                print(f"\n  {R}[⛔ IP NO AUTORIZADA] Esta licencia pertenece a la IP {allowed_ip} (Tu IP: {my_ip}).{RST}\n")
                time.sleep(1.8)
                saved_key = ""
                continue

            exp_raw = matched[2] if "_" in matched[2] else matched[2] + "_23:59:59"
            if exp_raw.count(":") == 1:
                exp_raw += ":59"
            if not exp_raw.startswith("2099"):
                exp_dt = datetime.datetime.strptime(exp_raw, "%Y-%m-%d_%H:%M:%S")
                if datetime.datetime.now() > exp_dt:
                    print(f"\n  {R}[⛔ LICENCIA VENCIDA] Expiro el {exp_raw.replace('_', ' ')}.{RST}\n")
                    time.sleep(1.8)
                    saved_key = ""
                    continue

            os.makedirs("/etc/thevincel", exist_ok=True)
            open(KEY_FILE, "w", encoding="utf-8").write(serial + "\n")
            print(f"\n  {G}[✅ LICENCIA ACTIVA VERIFICADA]{RST} Acceso concedido a Vincel Rescue Engine.\n")
            time.sleep(0.9)
            return True

        except Exception:
            if saved_key and serial == saved_key.upper() and serial.startswith("VINCEL-"):
                print(f"\n  {Y}[⚠️ MODO EMERGENCIA SIN RED]{RST} Serial local valido detectado. Acceso permitido.\n")
                time.sleep(1.0)
                return True
            print(f"\n  {R}[⛔ ERROR DE RED]{RST} No se pudo conectar al servidor de licencias.\n")
            time.sleep(1.5)

    sys.exit(1)

validate_rescue_license()

import hashlib, getpass

RESCUE_VAULT = "/etc/thevincel/rescue_vault.json"

def sha_exact(txt):
    return hashlib.sha256(txt.strip().encode("utf-8")).hexdigest()

def sha_norm(txt):
    return hashlib.sha256(txt.strip().lower().encode("utf-8")).hexdigest()

def load_rescue_vault():
    if os.path.exists(RESCUE_VAULT):
        try:
            return json.load(open(RESCUE_VAULT, encoding="utf-8"))
        except Exception:
            pass
    return {}

def save_rescue_vault(data):
    os.makedirs("/etc/thevincel", exist_ok=True)
    open(RESCUE_VAULT, "w", encoding="utf-8").write(json.dumps(data, indent=2, ensure_ascii=False))
    os.chmod(RESCUE_VAULT, 0o600)

def setup_rescue_security(is_first=True):
    title = "PRIMER INICIO — CONFIGURAR CLAVE PRIVADA DE RESCATE" if is_first else "CONFIGURAR CLAVE Y PREGUNTAS DE SEGURIDAD"
    banner(title)
    print(f"  {Y}Define una clave personal adicional a la licencia para blindar el rescate:{RST}\n")
    while True:
        pw1 = getpass.getpass("  🔐 Nueva Clave Privada de Rescate (min. 4 caracteres): ").strip()
        if len(pw1) < 4:
            print(f"  {R}[ERROR] La clave debe tener al menos 4 caracteres.{RST}\n")
            continue
        pw2 = getpass.getpass("  🔐 Confirma tu Clave Privada de Rescate: ").strip()
        if pw1 != pw2:
            print(f"  {R}[ERROR] Las claves no coinciden. Intenta de nuevo.{RST}\n")
            continue
        break

    print(f"\n  {C}Configura 2 Preguntas de Seguridad para recuperar tu clave si la olvidas:{RST}\n")
    q1 = input("  ❓ Pregunta de Seguridad 1 (ej. ¿Nombre de tu primera mascota?): ").strip() or "¿Cual es tu palabra clave favorita?"
    a1 = input("  🔑 Respuesta 1: ").strip() or "vincel"
    q2 = input("  ❓ Pregunta de Seguridad 2 (ej. ¿Ciudad donde naciste?): ").strip() or "¿Cual es tu pais?"
    a2 = input("  🔑 Respuesta 2: ").strip() or "rd"

    vault = {
        "pw_hash": sha_exact(pw1),
        "q1": q1,
        "a1_hash": sha_norm(a1),
        "q2": q2,
        "a2_hash": sha_norm(a2),
        "updated": time.strftime("%Y-%m-%d %H:%M")
    }
    save_rescue_vault(vault)
    print(f"\n  {G}[✅ SEGURIDAD CONFIGURADA]{RST} Clave privada y preguntas guardadas con SHA-256.\n")
    time.sleep(1.2)
    return True

def recover_rescue_password(vault):
    banner("RECUPERACION DE CLAVE PRIVADA — PREGUNTAS DE SEGURIDAD")
    if not vault.get("q1") or not vault.get("a1_hash"):
        print(f"  {R}[⛔] No hay preguntas de seguridad configuradas.{RST}\n")
        time.sleep(1.5)
        return False

    print(f"  {C}Pregunta 1:{RST} {W}{vault['q1']}{RST}")
    r1 = input("  Respuesta 1: ").strip()
    print(f"\n  {C}Pregunta 2:{RST} {W}{vault['q2']}{RST}")
    r2 = input("  Respuesta 2: ").strip()

    if sha_norm(r1) != vault.get("a1_hash") or sha_norm(r2) != vault.get("a2_hash"):
        print(f"\n  {R}[⛔ RESPUESTAS INCORRECTAS] Identidad no verificada.{RST}\n")
        time.sleep(1.5)
        return False

    print(f"\n  {G}[✅ IDENTIDAD VERIFICADA]{RST} Crea tu nueva Clave Privada de Rescate:\n")
    npw = getpass.getpass("  🔐 Nueva Clave Privada (min. 4 caracteres): ").strip()
    if len(npw) < 4:
        print(f"  {R}[ERROR] Clave demasiado corta.{RST}\n")
        time.sleep(1.2)
        return False
    vault["pw_hash"] = sha_exact(npw)
    vault["updated"] = time.strftime("%Y-%m-%d %H:%M")
    save_rescue_vault(vault)
    print(f"\n  {G}[✅ CLAVE RESTABLECIDA]{RST} Ya puedes iniciar sesion con tu nueva clave.\n")
    time.sleep(1.2)
    return True

def change_rescue_password():
    vault = load_rescue_vault()
    banner("CAMBIAR CLAVE PRIVADA DE RESCATE")
    cur = getpass.getpass("  🔑 Ingresa tu Clave Privada ACTUAL (0 para cancelar): ").strip()
    if cur == "0" or not cur:
        return
    if sha_exact(cur) != vault.get("pw_hash"):
        print(f"\n  {R}[⛔ CLAVE ACTUAL INCORRECTA]{RST}\n")
        time.sleep(1.3)
        return
    npw = getpass.getpass("  🔐 Nueva Clave Privada (min. 4 caracteres): ").strip()
    if len(npw) < 4:
        print(f"\n  {R}[ERROR] Minimo 4 caracteres.{RST}\n")
        time.sleep(1.2)
        return
    npw2 = getpass.getpass("  🔐 Confirma tu Nueva Clave Privada: ").strip()
    if npw != npw2:
        print(f"\n  {R}[ERROR] Las claves no coinciden.{RST}\n")
        time.sleep(1.2)
        return
    vault["pw_hash"] = sha_exact(npw)
    vault["updated"] = time.strftime("%Y-%m-%d %H:%M")
    save_rescue_vault(vault)
    print(f"\n  {G}[✅ CLAVE ACTUALIZADA]{RST} Tu nueva clave privada ya esta activa.\n")
    time.sleep(1.3)

def verify_rescue_password():
    vault = load_rescue_vault()
    if not vault.get("pw_hash"):
        setup_rescue_security(is_first=True)
        return True

    for attempt in range(1, 4):
        banner("AUTENTICACION PRIVADA — VINCEL RESCUE ENGINE")
        print(f"  {D}Intento {attempt}/3  |  Escribe 'R' para recuperar con preguntas  |  '0' para salir{RST}\n")
        pw = getpass.getpass("  🔐 Clave Privada de Rescate: ").strip()
        if pw == "0":
            sys.exit(0)
        if pw.lower() == "r":
            if recover_rescue_password(vault):
                vault = load_rescue_vault()
                continue
            sys.exit(1)
        if sha_exact(pw) == vault.get("pw_hash"):
            print(f"\n  {G}[✅ ACCESO AUTORIZADO]{RST} Bienvenido a Vincel Rescue Engine.\n")
            time.sleep(0.8)
            return True
        print(f"\n  {R}[⛔ CLAVE INCORRECTA]{RST}\n")
        time.sleep(1.1)

    sys.exit(1)

verify_rescue_password()


while True:
    c56 = len([f for f in os.listdir(SNAP_56_DIR) if f.endswith(".tar.gz")])
    c22 = len(find_hub22_backups())
    banner("HERRAMIENTA INDEPENDIENTE DE RESCATE — THE VINCEL PRO")
    print(f"  Puntos Boton 56: {G}{c56} disponibles{RST}   |   Respaldos Boton 22: {C}{c22} disponibles{RST}\n")

    print(f"  {C}[ 1 ]{RST} {W}Restaurar Punto de la Maquina del Tiempo (Opciones del Boton 56){RST}")
    print(f"  {G}[ 2 ]{RST} {W}Restaurar / Crear Respaldo del Hub Local (Opciones del Boton 22){RST}")
    print(f"  {Y}[ 3 ]{RST} {W}Reparacion Instantanea del Escudo Universal + Permisos + SSH{RST}")
    print(f"  {M}[ 4 ]{RST} {W}Iniciar Panel Principal 'vincel' Ahora Mismo{RST}")
    print(f"  {C}[ 5 ]{RST} {W}Cambiar Clave Privada de Rescate{RST}")
    print(f"  {G}[ 6 ]{RST} {W}Configurar / Recuperar Clave con Preguntas de Seguridad{RST}")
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
    elif op == "5":
        change_rescue_password()
    elif op == "6":
        v_now = load_rescue_vault()
        print("\n  [1] Recuperar clave respondiendo preguntas   |   [2] Reconfigurar preguntas y clave")
        sub_o = input("  Elige (1 o 2): ").strip()
        if sub_o == "1":
            recover_rescue_password(v_now)
        elif sub_o == "2":
            setup_rescue_security(is_first=False)
