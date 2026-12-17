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

def ensure_multi_ssh_ports(extra_ports=(22, 586, 2222), open_oci=True):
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
    banner("PUERTOS SSH DE RESPALDO SIMULTANEOS (22, 586 Y 2222)")
    print(f"  {C}[ 1 ]{RST} Activar y Abrir Puertos {G}22, 586 y 2222{RST} (Local + Oracle Cloud OCI)")
    print(f"  {Y}[ 2 ]{RST} Agregar Otro Puerto SSH Personalizado + 22, 586, 2222")
    print(f"  {D}[ 0 ]{RST} Volver al Menu de Rescate\n")
    op = input("  Seleccion: ").strip()
    if op == "1":
        print(f"\n  {C}[⏳]{RST} Configurando SSH multi-puerto y reglas de entrada...")
        res_txt = ensure_multi_ssh_ports((22, 586, 2222), open_oci=True)
        print(f"  {G}[✅ LISTO]{RST} {res_txt}\n")
        input("  Presiona ENTER para continuar...")
    elif op == "2":
        custom = input("\n  Ingresa el numero de puerto extra (ej. 4422): ").strip()
        if custom.isdigit() and 1 <= int(custom) <= 65535:
            ports = tuple(sorted(set([22, 586, 2222, int(custom)])))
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
    ensure_multi_ssh_ports((22, 586, 2222), open_oci=True)
    print(f"  {G}[✅ REPARACION FINALIZADA]{RST} Binario 'vincel', permisos y puertos SSH (22, 586, 2222) verificados.\n")
    input("  Presiona ENTER para continuar...")

while True:
    c56 = len([f for f in os.listdir(SNAP_56_DIR) if f.endswith(".tar.gz")])
    c22 = len(find_hub22_backups())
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
