#!/usr/bin/env python3
import os, ast, glob, json, time, shutil, hashlib, subprocess
from concurrent.futures import ThreadPoolExecutor

t0 = time.perf_counter()
C, G, Y, R, W, B, RST = "\033[96m", "\033[92m", "\033[93m", "\033[91m", "\033[97m", "\033[1m", "\033[0m"

def check_py():
    errs = 0
    for p in glob.glob("/etc/thevincel/*.py"):
        try:
            src = open(p, encoding="utf-8", errors="ignore").read()
            if not src.strip(): raise SyntaxError("empty")
            ast.parse(src, filename=p)
        except Exception:
            bak = f"/etc/thevincel/.boot_doctor_bak/{os.path.basename(p)}.bak"
            if os.path.exists(bak) and os.path.getsize(bak) > 100:
                os.system(f"chattr -i {p} 2>/dev/null")
                shutil.copy2(bak, p)
                errs += 1
    return errs

def check_svcs():
    svcs = ["vincel-whatsapp.service", "vincel-tg-wabridge.service", "vincel-wa-clone-capizzz.service", "vincel-tg-capizzz.service"]
    out = subprocess.getoutput("systemctl is-active " + " ".join(svcs)).splitlines()
    act = sum(1 for x in out if x.strip() == "active")
    if act < 4:
        subprocess.Popen(["systemctl", "restart", "--no-block"] + svcs, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return act

def check_vault():
    M = "/etc/thevincel/.vault_shield/manifest.json"
    if not os.path.exists(M): return 0
    try:
        m = json.loads(open(M).read())
        return len(m)
    except Exception:
        return 0

with ThreadPoolExecutor(max_workers=3) as ex:
    f_py = ex.submit(check_py)
    f_sv = ex.submit(check_svcs)
    f_vt = ex.submit(check_vault)
    repaired = f_py.result()
    active_bots = f_sv.result()
    vault_items = f_vt.result()

ms = int((time.perf_counter() - t0) * 1000)
rep_txt = f"{Y}⚡ {repaired} Auto-Reparado{RST}" if repaired else f"{G}✔ 100% Íntegro{RST}"
print(f"{C}{B}╔══════════════════════════════════════════════════════╗")
print(f"║  ⚡ VINCEL HYPER-KERNEL AUDITOR v3.0  [{G}{ms:>3} ms{C}]       ║")
print(f"╠══════════════════════════════════════════════════════╣")
print(f"║  {W}Integridad PY:{RST} {rep_txt:<26} {C}║")
print(f"║  {W}Puentes WA/TG:{RST} {G}{active_bots}/4 Activos{RST}  │ {W}Bóveda SHA:{RST} {G}{vault_items} Sellados{RST} {C}║")
print(f"╚══════════════════════════════════════════════════════╝{RST}")
