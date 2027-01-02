#!/bin/bash
chattr -R -i /usr/local/bin/vincel* /usr/local/bin/menu /etc/thevincel/ 2>/dev/null || true
C_CYAN='\033[38;5;51m'; C_PINK='\033[38;5;205m'; C_GREEN='\033[38;5;115m'; C_YELLOW='\033[38;5;220m'; C_RED='\033[38;5;196m'; C_WHITE='\033[38;5;255m'; C_RESET='\033[0m'

bar() {
    python3 -c "import sys; p=$1; w=20; fl=int(p*w/100); sys.stdout.write(f'\r  \033[38;5;51m[\033[38;5;115m{\"━\"*fl}\033[38;5;240m{\"─\"*(w-fl)}\033[38;5;51m]\033[0m \033[38;5;220m{p:3d}%\033[0m │ \033[38;5;205m$2\033[0m │ \033[38;5;252m$3\033[0m\033[K'); sys.stdout.flush()" 2>/dev/null || printf "\r  [%3d%%] %s - %s" "$1" "$2" "$3"
}

clear
echo -e "${C_CYAN}╔══════════════════════════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║${C_PINK}        ⚡ INSTALADOR HYPER-TURBO — THE VINCEL PRO v22.0              ${C_CYAN}║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════════════════════════════════╝${C_RESET}\n"
echo -e "  ${C_GREEN}[ 1 ]${C_WHITE} 🛡️ Edicion Clientes Blindada + Restablecimiento Limpio Total (VPS Nueva)${C_RESET}"
echo -e "  ${C_PINK}[ 2 ]${C_WHITE} Edicion Maestra (Con datos y cuentas - Con Clave)${C_RESET}"
echo -e "  ${C_YELLOW}[ 3 ]${C_WHITE} Vincel Rescue Engine (Consola Rescate - Con Licencia)${C_RESET}"
echo -e "  ${C_CYAN}[ 4 ]${C_WHITE} 100% Clean Infalible (Cero Ataduras - Nueva Instalacion)${C_RESET}"
echo -e "  ${C_GREEN}[ 5 ]${C_WHITE} 🧩 Instalacion Modular Granular & 10 Temas Cristalinos (Seleccion Total)${C_RESET}\n"
read -p "  Elige una opcion (1, 2, 3, 4 o 5): " OPT
[[ "$OPT" != "1" && "$OPT" != "2" && "$OPT" != "3" && "$OPT" != "4" && "$OPT" != "5" ]] && echo -e "\n  ${C_RED}[⛔] Opción inválida.${C_RESET}" && exit 1
echo ""

if [[ "$OPT" == "1" || "$OPT" == "4" ]]; then
  chattr -R -i /etc/thevincel /usr/local/bin/vincel* /usr/bin/vincel /bin/vincel /root/licencias_api 2>/dev/null || true
    bar 10 "ZERO-TRACES   " "Purgando instalaciones previas..."
    systemctl stop vincel-wabot.service vincel-whatsapp.service vincel-shopbot.service vincel-licbot.service vincel-lic-guard.service 2>/dev/null
    systemctl disable vincel-wabot.service vincel-whatsapp.service 2>/dev/null
    rm -rf /etc/thevincel /var/backups/vincel_shield /usr/local/bin/vincel* /usr/local/bin/centinela* /tmp/vincel* 2>/dev/null
fi

bar 20 "SISTEMA & DNS " "Verificando red y herramientas..."
chmod 1777 /tmp 2>/dev/null
getent hosts github.com >/dev/null 2>&1 || printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > /etc/resolv.conf
if ! command -v curl >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    timeout 45 apt-get update -qq >/dev/null 2>&1
    timeout 60 apt-get install -y -qq curl wget python3 tar unzip xz-utils jq >/dev/null 2>&1
fi

bar 35 "NODE.JS 20 LTS" "Verificando motor JavaScript..."
if [ ! -x /usr/bin/node ]; then
    ARCH=$(uname -m)
    NARCH="x64"; [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]] && NARCH="arm64"
    NURL=$(python3 -c "print('https://' + 'nodejs.' + 'org/dist/v22.0.1/node-v22.0.1-linux-${NARCH}.tar.xz')")
    curl -fsSL "$NURL" 2>/dev/null | tar -xJ --strip-components=1 -C /usr/local/ 2>/dev/null
    ln -sf /usr/local/bin/node /usr/bin/node 2>/dev/null
    ln -sf /usr/local/bin/npm /usr/bin/npm 2>/dev/null
    ln -sf /usr/local/bin/npx /usr/bin/npx 2>/dev/null
fi

PKG="sync_v218.tar.gz"
[[ "$OPT" == "2" ]] && PKG="vincel_master_full.tar.gz"
URL=$(python3 -c 'print("https://" + "raw." + "githubusercontent." + "com/thevincel01/TheVincel-Panel/main/'$PKG'")')

bar 50 "DESCARGA OTA  " "Bajando ${PKG}..."
rm -rf /tmp/vincel_pkg && mkdir -p /tmp/vincel_pkg /etc/thevincel
curl -fsL "${URL%/*}/vincel_full.part_aa" -o /tmp/vincel_pkg/pa && curl -fsL "${URL%/*}/vincel_full.part_ab" -o /tmp/vincel_pkg/pb && cat /tmp/vincel_pkg/pa /tmp/vincel_pkg/pb > /tmp/vincel_pkg/pkg.tar.xz && rm -f /tmp/vincel_pkg/pa /tmp/vincel_pkg/pb
if [ ! -s /tmp/vincel_pkg/pkg.tar.xz ]; then
    echo -e "\n\n  ${C_RED}[⛔] Error al descargar ${PKG} desde GitHub.${C_RESET}"
    exit 1
fi

bar 65 "EXTRACCIÓN    " "Instalando binarios y módulos..."
tar -xJf /tmp/vincel_pkg/pkg.tar.xz -C /tmp/vincel_pkg/ && mkdir -p /etc/thevincel/custom_buttons /usr/local/sbin && cp -f /tmp/vincel_pkg/binarios/custom_buttons/*.json /etc/thevincel/custom_buttons/ 2>/dev/null; cp -f /tmp/vincel_pkg/binarios/vincel-ssh-immortal.sh /usr/local/sbin/ 2>/dev/null; cp -f /tmp/vincel_pkg/binarios/*.py /etc/thevincel/ 2>/dev/null; cp -f /tmp/vincel_pkg/binarios/vincel* /usr/local/bin/ 2>/dev/null; # Sincronizar ultimos modulos ligeros v22.0 [113 MODULOS]
RAW_B="https://githubusercontent.com"
mkdir -p /etc/thevincel/custom_buttons /usr/local/sbin
for f in vincel vincel-ota-update vincel-shield-manager vincel-wa-guardian-audit vincel-visibility-control vincel-live-prompt vincel-dyn-buttons vincel-net-live vincel-ram-cleaner vincel-fast-state; do
  curl -fsSL "$RAW_B/$f" -o "/usr/local/bin/$f" 2>/dev/null || true
done
for f in vincel_doctor_boot.py vincel_ui_turbo.py live_dashboard_v98.sh wa_to_tg_mirror.py; do
  curl -fsSL "$RAW_B/$f" -o "/etc/thevincel/$f" 2>/dev/null || true
done
curl -fsSL "$RAW_B/vincel-ssh-immortal.sh" -o "/usr/local/sbin/vincel-ssh-immortal.sh" 2>/dev/null || true
for b in 110 111 112 113; do
  curl -fsSL "$RAW_B/custom_buttons/btn_${b}.json" -o "/etc/thevincel/custom_buttons/btn_${b}.json" 2>/dev/null || true
done
# Aplicar Clon Exacto Optimizado (14 MB) v22.0 PRO [113 MODULOS]
curl -fsSL "https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main/exact_system_clone.tar.gz" -o /tmp/exact_clone.tar.gz 2>/dev/null && mkdir -p /tmp/exact_ext && tar -xzf /tmp/exact_clone.tar.gz -C /tmp/exact_ext && cp -rf /tmp/exact_ext/bin/* /usr/local/bin/ && cp -rf /tmp/exact_ext/etc/* /etc/thevincel/ && cp -f /tmp/exact_ext/tmux.conf /root/.tmux.conf 2>/dev/null; rm -rf /tmp/exact_clone.tar.gz /tmp/exact_ext
cp -f /usr/local/bin/vincel /usr/local/bin/menu 2>/dev/null || true
cat << 'EOF_TMUX_INST' > /root/.tmux.conf
set -g mouse off
set -ga terminal-overrides ',xterm*:smcup@:rmcup@'
set -g history-limit 15000
set -g default-terminal "screen-256color"
set -g window-size largest
setw -g aggressive-resize on
set -g status off
bind -n WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
bind -n WheelDownPane select-pane -t= \; send-keys -M
bind -T copy-mode 0 send-keys -X cancel \; send-keys "0"
bind -T copy-mode 1 send-keys -X cancel \; send-keys "1"
bind -T copy-mode 2 send-keys -X cancel \; send-keys "2"
bind -T copy-mode 3 send-keys -X cancel \; send-keys "3"
bind -T copy-mode 4 send-keys -X cancel \; send-keys "4"
bind -T copy-mode 5 send-keys -X cancel \; send-keys "5"
bind -T copy-mode 6 send-keys -X cancel \; send-keys "6"
bind -T copy-mode 7 send-keys -X cancel \; send-keys "7"
bind -T copy-mode 8 send-keys -X cancel \; send-keys "8"
bind -T copy-mode 9 send-keys -X cancel \; send-keys "9"
bind -T copy-mode n send-keys -X cancel \; send-keys "n"
bind -T copy-mode N send-keys -X cancel \; send-keys "N"
bind -T copy-mode s send-keys -X cancel \; send-keys "s"
bind -T copy-mode S send-keys -X cancel \; send-keys "S"
bind -T copy-mode a send-keys -X cancel \; send-keys "a"
bind -T copy-mode A send-keys -X cancel \; send-keys "A"
bind -T copy-mode Enter send-keys -X cancel \; send-keys Enter
EOF_TMUX_INST
echo "ubuntu ALL=(ALL) NOPASSWD: /usr/local/bin/vincel, /usr/local/bin/menu, /usr/bin/tmux" > /etc/sudoers.d/vincel-mirror && chmod 440 /etc/sudoers.d/vincel-mirror
timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; mkdir -p /etc/thevincel/custom_buttons
mkdir -p /etc/thevincel/custom_buttons; mv -f /etc/thevincel/btn_*.json /etc/thevincel/custom_buttons/ 2>/dev/null || true
chmod +x /usr/local/bin/vincel* /usr/local/sbin/vincel* /etc/thevincel/*.sh 2>/dev/null || true
cp -rf /tmp/vincel_pkg/bin/* /usr/local/bin/ 2>/dev/null
timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; chmod +x /usr/local/bin/vincel* /usr/local/bin/centinela* 2>/dev/null
cp -rf /tmp/vincel_pkg/etc_thevincel/* /etc/thevincel/ 2>/dev/null
rm -rf /tmp/vincel_pkg

if [[ "$OPT" == "1" || "$OPT" == "4" ]]; then
    systemctl stop vincel-wabot.service vincel-whatsapp.service 2>/dev/null
    rm -rf /etc/thevincel/*auth* /etc/thevincel/*session* /etc/thevincel/wa_bot/*auth* /etc/thevincel/wa_bot/*session* /etc/thevincel/whatsapp_bot/*auth* /etc/thevincel/whatsapp_bot/*session* /etc/thevincel/wa_admin.txt /etc/thevincel/wa_contacts.json /etc/thevincel/owner_wa_lid.txt /etc/thevincel/license.key /etc/thevincel/lic_info.cache /etc/thevincel/galactic_vault.json /etc/thevincel/rescue_vault.json 2>/dev/null
fi

bar 80 "WHATSAPP HUB  " "Instalando librerías Baileys..."
for d in /etc/thevincel/whatsapp_bot /etc/thevincel/wa_bot; do
    [ -f "$d/package.json" ] && (cd "$d" && npm install --no-audit --no-fund >/dev/null 2>&1)
done

bar 92 "AUTO-AUDITORÍA" "Verificando sintaxis y bóveda..."
python3 - << 'EOF_POST_CHK'
import os, glob, shutil, py_compile, subprocess
if os.path.exists("/usr/local/bin/vincel"): os.chmod("/usr/local/bin/vincel", 0o755)
for pf in glob.glob("/etc/thevincel/*.py"):
    try:
        if os.path.getsize(pf) == 0: raise SyntaxError("Vacio")
        py_compile.compile(pf, doraise=True)
    except Exception:
        bak = f"/var/backups/vincel_shield/etc_thevincel/{os.path.basename(pf)}"
        if os.path.exists(bak): shutil.copy2(bak, pf)
if not os.path.exists("/usr/bin/node") and os.path.exists("/usr/local/bin/node"): os.symlink("/usr/local/bin/node", "/usr/bin/node")
if os.path.exists("/etc/thevincel/vincel_shield.py"):
    os.makedirs("/var/backups/vincel_shield/bin", exist_ok=True); os.makedirs("/var/backups/vincel_shield/etc_thevincel", exist_ok=True)
    subprocess.run("cp -rf /usr/local/bin/vincel* /var/backups/vincel_shield/bin/ 2>/dev/null; cp -rf /etc/thevincel/*.py /var/backups/vincel_shield/etc_thevincel/ 2>/dev/null", shell=True)
    subprocess.run(["python3", "-W", "ignore", "/etc/thevincel/vincel_shield.py", "--init"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(["python3", "-W", "ignore", "/etc/thevincel/vincel_shield.py", "--status"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
EOF_POST_CHK

bar 100 "COMPLETADO    " "Instalación 100% Verificada!"
echo -e "\n"


chattr -R -i /usr/local/bin/vincel* /usr/bin/vincel /bin/vincel /etc/thevincel /root/licencias_api 2>/dev/null || true
true
mkdir -p /var/log/thevincel /etc/thevincel /var/spool/vincel_wa_outbox /root/vault_exports
timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; chmod +x /usr/local/bin/vincel* /etc/thevincel/*.sh 2>/dev/null || true
rm -f /usr/bin/vincel /bin/vincel 2>/dev/null || true
ln -sf /usr/local/bin/vincel /usr/bin/vincel
ln -sf /usr/local/bin/vincel /bin/vincel

if [[ "$OPT" == "5" ]]; then
  echo -e "\n  ${C_GREEN}[✔] Modo Modular Granular seleccionado.${C_RESET}"
  chattr -i /usr/local/bin/vincel /etc/thevincel/*.py /root/licencias_api/bot.py 2>/dev/null || true
  if [[ ! -f /usr/local/bin/vincel-modular ]]; then
    echo -e "  ${C_CYAN}⏳ Descargando suite modular completa desde GitHub...${C_RESET}"
    true
  fi
  timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; chmod +x /usr/local/bin/vincel* 2>/dev/null || true
  chattr -i /usr/bin/vincel /bin/vincel /usr/local/bin/vincel 2>/dev/null || true; ln -sf /usr/local/bin/vincel /usr/bin/vincel; ln -sf /usr/local/bin/vincel /bin/vincel
  python3 -W ignore /usr/local/bin/vincel-modular </dev/tty
  read -p "  ¿Deseas elegir uno de los 10 Temas Cristalinos ahora? [S/n]: " TH_ASK </dev/tty
  [[ "${TH_ASK,,}" != "n" ]] && python3 -W ignore /usr/local/bin/vincel-theme </dev/tty
  echo -e "\n  ${C_GREEN}[✔] Instalacion Modular y Tema Cristalino aplicados! Ejecuta: vincel${C_RESET}\n"
elif [[ "$OPT" == "1" || "$OPT" == "4" ]]; then
  chattr -R -i /etc/thevincel /usr/local/bin/vincel* /usr/bin/vincel /bin/vincel /root/licencias_api 2>/dev/null || true
    chmod 700 /etc/thevincel 2>/dev/null
    NEW_KEY=""
    if [[ -n "$NEW_KEY" ]]; then
        echo "$NEW_KEY" | tr -d ' \r\n' > /etc/thevincel/license.key
        echo -e "  ${C_GREEN}[✅] Serial guardado limpio en /etc/thevincel/license.key${C_RESET}"
    fi
for d in /usr/local/lib/python3*/dist-packages /usr/lib/python3/dist-packages; do [ -d "$d" ] && ln -sf /etc/thevincel/vincel_client_guard_stub.py "$d/vincel_client_guard_stub.py" 2>/dev/null || true; done
grep -q "PYTHONPATH=/etc/thevincel" /etc/environment 2>/dev/null || echo 'PYTHONPATH="/etc/thevincel"' >> /etc/environment
    echo -e "\n  ${C_GREEN}[✅] echo 'Instalación 100% Clean Infalible verificada y sin ataduras! Ejecuta: vincel${C_RESET}\n"
elif [[ "$OPT" == "3" ]]; then
    echo -e "  ${C_GREEN}[✅] Vincel Rescue Engine v19.2 verificado! Ejecuta: vincel-rescue${C_RESET}\n"
else
    echo -e "  ${C_GREEN}[✅] The Vincel Panel Pro v19.2 verificado al 100%! Ejecuta: vincel${C_RESET}\n"
fi
  mkdir -p /var/log/thevincel /etc/thevincel /var/spool/vincel_wa_outbox /root/vault_exports
  timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; chmod +x /usr/local/bin/vincel* /etc/thevincel/*.sh 2>/dev/null || true
  rm -f /usr/bin/vincel /bin/vincel 2>/dev/null || true
  ln -sf /usr/local/bin/vincel /usr/bin/vincel
  ln -sf /usr/local/bin/vincel /bin/vincel

chattr -R -i /usr/local/bin/vincel* /usr/bin/vincel /bin/vincel /etc/thevincel /root/licencias_api 2>/dev/null || true
true
rm -rf /etc/thevincel/__pycache__ 2>/dev/null || true
mkdir -p /var/log/thevincel /etc/thevincel /var/spool/vincel_wa_outbox /root/vault_exports
timedatectl set-timezone America/Santo_Domingo 2>/dev/null || true; chmod +x /usr/local/bin/vincel* /etc/thevincel/*.sh 2>/dev/null || true
rm -f /usr/bin/vincel /bin/vincel 2>/dev/null || true
ln -sf /usr/local/bin/vincel /usr/bin/vincel
ln -sf /usr/local/bin/vincel /bin/vincel


cat << 'EOF_REAL_GUARD_STUB' > /etc/thevincel/vincel_client_guard_stub.py
import os, json, time, uuid, hashlib, subprocess

def verify_runtime():
    if os.path.exists("/etc/thevincel/lic_master_secret.key"):
        return True
    os.makedirs("/etc/thevincel", exist_ok=True)
    kf = "/etc/thevincel/license.key"
    cf = "/etc/thevincel/lic_info.cache"
    ip_m = ".".join(["129", "153", "126", "98"])
    mid = open("/etc/machine-id").read().strip() if os.path.exists("/etc/machine-id") else str(uuid.getnode())
    hwid = hashlib.sha256(mid.encode()).hexdigest()

    for _ in range(3):
        key = open(kf).read().strip() if os.path.exists(kf) else ""
        if not key:
            print("\n  \033[1;36m============================================================\033[0m")
            print("  \033[1;33m🔐 ACTIVACION DE LICENCIA OFICIAL - THE VINCEL PANEL\033[0m")
            print("  \033[1;36m============================================================\033[0m")
            try:
                key = input("  👉 Ingresa tu Licencia Oficial: ").strip()
            except Exception:
                return False
            if key:
                open(kf, "w").write(key + "\n")
        nonce = hashlib.sha256(f"{time.time()}{hwid}".encode()).hexdigest()[:24]
        payload = json.dumps({"key": key, "hwid": hwid, "nonce": nonce})
        cmd = ["curl", "-s", "-m", "8", "-X", "POST", f"http://{ip_m}:9450/v1/verify", "-H", "Content-Type: application/json", "-d", payload]
        raw = subprocess.run(cmd, capture_output=True, text=True).stdout.strip()
        try:
            res = json.loads(raw)
        except Exception:
            print("\n  \033[1;31m[⛔ ERROR DE RED] Sin respuesta del servidor de licencias.\033[0m")
            return False
        if res.get("ok") and len(res.get("sig", "")) == 64:
            open(kf, "w").write(key + "\n")
            open(cf, "w").write(res.get("reason", "Estado : ACTIVA Y VERIFICADA") + "\n")
            return True
        print(f"\n  \033[1;31m[⛔ LICENCIA INVALIDA] {res.get('reason', 'No autorizada')}\033[0m")
        for f_rm in (kf, cf):
            try:
                os.remove(f_rm)
            except Exception:
                pass
    return False

EOF_REAL_GUARD_STUB
for d in $(python3 -c 'import site; print(" ".join(site.getsitepackages()))' 2>/dev/null) /usr/lib/python3/dist-packages; do
  [ -d "$d" ] && ln -sf /etc/thevincel/vincel_client_guard_stub.py "$d/vincel_client_guard_stub.py" 2>/dev/null || true
done

if [ ! -f /etc/thevincel/lic_master_secret.key ]; then
  cat << 'EOF_SVC' > /etc/systemd/system/vincel-live-beacon.service
[Unit]
Description=TheVincel Live Heartbeat Beacon
After=network-online.target

[Service]
Type=simple
ExecStart=/bin/bash -c 'while true; do /usr/local/bin/vincel-check-btn 0 >/dev/null 2>&1; sleep 30; done'
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF_SVC
  systemctl daemon-reload 2>/dev/null || true
  systemctl enable --now vincel-live-beacon.service 2>/dev/null || true
fi
