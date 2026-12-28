import os, sys, time, json, shutil, subprocess

CFG_PATH = "/etc/thevincel/hud_config.json"
CACHE_PATH = "/tmp/vincel_telemetry.json"

THEMES = {
    "cyberpunk": {"name": "Cyberpunk Neon", "p": "\033[38;5;51m", "s": "\033[38;5;205m", "ok": "\033[38;5;115m", "w": "\033[38;5;220m"},
    "matrix":    {"name": "Matrix Hacker",  "p": "\033[38;5;46m", "s": "\033[38;5;82m",  "ok": "\033[38;5;118m", "w": "\033[38;5;154m"},
    "gold":      {"name": "Gold Imperial",  "p": "\033[38;5;220m","s": "\033[38;5;214m", "ok": "\033[38;5;115m", "w": "\033[38;5;226m"},
    "crimson":   {"name": "Crimson Red",    "p": "\033[38;5;196m","s": "\033[38;5;208m", "ok": "\033[38;5;51m",  "w": "\033[38;5;220m"},
    "arctic":    {"name": "Ice Arctic",     "p": "\033[38;5;117m","s": "\033[38;5;159m", "ok": "\033[38;5;123m", "w": "\033[38;5;255m"}
}


CRYSTAL_THEMES_10 = {
    "crystal_1":  {"name": "💎 Crystal Cyber Neon",     "p": "\033[38;5;51m",  "s": "\033[38;5;201m", "ok": "\033[38;5;46m",  "w": "\033[38;5;226m"},
    "crystal_2":  {"name": "👑 Royal Gold & Obsidian",  "p": "\033[38;5;220m", "s": "\033[38;5;214m", "ok": "\033[38;5;118m", "w": "\033[38;5;208m"},
    "crystal_3":  {"name": "🌌 Aurora Boreal Glass",    "p": "\033[38;5;48m",  "s": "\033[38;5;141m", "ok": "\033[38;5;84m",  "w": "\033[38;5;228m"},
    "crystal_4":  {"name": "🔥 Inferno Crimson PRO",    "p": "\033[38;5;196m", "s": "\033[38;5;208m", "ok": "\033[38;5;220m", "w": "\033[38;5;214m"},
    "crystal_5":  {"name": "📟 Matrix Emerald Hacker",   "p": "\033[38;5;46m",  "s": "\033[38;5;118m", "ok": "\033[38;5;82m",  "w": "\033[38;5;190m"},
    "crystal_6":  {"name": "🌊 Deep Ocean Sapphire",    "p": "\033[38;5;39m",  "s": "\033[38;5;87m",  "ok": "\033[38;5;50m",  "w": "\033[38;5;221m"},
    "crystal_7":  {"name": "🔮 Ultraviolet Synthwave",  "p": "\033[38;5;171m", "s": "\033[38;5;51m",  "ok": "\033[38;5;87m",  "w": "\033[38;5;213m"},
    "crystal_8":  {"name": "❄️ Arctic Frost Minimal",   "p": "\033[38;5;159m", "s": "\033[38;5;117m", "ok": "\033[38;5;121m", "w": "\033[38;5;229m"},
    "crystal_9":  {"name": "⚡ Volt Thunder Electric",  "p": "\033[38;5;226m", "s": "\033[38;5;51m",  "ok": "\033[38;5;46m",  "w": "\033[38;5;214m"},
    "crystal_10": {"name": "🌸 Sakura Rose Quartz",     "p": "\033[38;5;218m", "s": "\033[38;5;211m", "ok": "\033[38;5;120m", "w": "\033[38;5;223m"},
}
THEMES.update(CRYSTAL_THEMES_10)

DEFAULT_CFG = {
    "theme": "cyberpunk",
    "speed": 0.04,
    "show_hud": True,
    "metrics": {"cpu": True, "ram": True, "disk": True, "bots": True, "uptime": True}
}

def load_cfg():
    try:
        if os.path.exists(CFG_PATH):
            d = json.load(open(CFG_PATH))
            cfg = DEFAULT_CFG.copy()
            cfg.update(d)
            return cfg
    except Exception:
        pass
    return DEFAULT_CFG.copy()

def play_cyber_intro(force=False):
    if not force and os.environ.get("VINCEL_ANIM_DONE") == "1":
        return
    cfg = load_cfg()
    spd = float(cfg.get("speed", 0.04))
    if spd <= 0:
        return
    th = THEMES.get(cfg.get("theme", "cyberpunk"), THEMES["cyberpunk"])
    p, s, ok = th["p"], th["s"], th["ok"]
    rst = "\033[0m"
    frames = [
        f"  {p}⚡ [████░░░░░░░░░░░░░░░░]  20% {s}Iniciando Núcleo {th['name']}...{rst}",
        f"  {p}⚡ [██████████░░░░░░░░░░]  50% {s}Sincronizando Telemetría Turbo...{rst}",
        f"  {p}⚡ [████████████████░░░░]  80% {s}Cargando 65 Módulos & Bóveda...{rst}",
        f"  {p}⚡ [████████████████████] 100% {ok}¡Interfaz Ultra-Fluida Lista!{rst}"
    ]
    for f in frames:
        sys.stdout.write(f"\r{f}\033[K")
        sys.stdout.flush()
        time.sleep(spd)
    print("")

def fast_telemetry():
    now = time.time()
    try:
        if os.path.exists(CACHE_PATH):
            data = json.load(open(CACHE_PATH))
            if now - data.get("ts", 0) < 12:
                return data
    except Exception:
        pass

    ram_pct = "0%"
    try:
        mem = {l.split(":")[0]: int(l.split()[1]) for l in open("/proc/meminfo") if ":" in l}
        tot = mem.get("MemTotal", 1)
        avail = mem.get("MemAvailable", mem.get("MemFree", 0))
        ram_pct = f"{int((tot - avail) * 100 / tot)}%"
    except Exception:
        pass

    cpu_load = "0.00"
    try:
        cpu_load = open("/proc/loadavg").read().split()[0]
    except Exception:
        pass

    uptime_str = "0h"
    try:
        secs = int(float(open("/proc/uptime").read().split()[0]))
        days, rem = divmod(secs, 86400)
        hrs, _ = divmod(rem, 3600)
        uptime_str = f"{days}d {hrs}h" if days > 0 else f"{hrs}h"
    except Exception:
        pass

    st = shutil.disk_usage("/")
    disk_pct = f"{int(st.used * 100 / st.total)}%"

    svcs_raw = subprocess.run(
        ["systemctl", "is-active", "vincel-lic-guard", "vincel-shopbot", "vincel-botsentinel", "vincel-whatsapp"],
        capture_output=True, text=True
    ).stdout.strip().splitlines()
    active_cnt = sum(1 for x in svcs_raw if x.strip() == "active")

    data = {"ts": now, "ram": ram_pct, "cpu": cpu_load, "disk": disk_pct, "svcs": f"{active_cnt}/{len(svcs_raw)} ON", "uptime": uptime_str}
    try:
        json.dump(data, open(CACHE_PATH, "w"))
    except Exception:
        pass
    return data


def _resolve_public_ip(cur_ip):
    cfile = "/etc/thevincel/public_ip.cache"
    if cur_ip.startswith(("10.", "172.", "192.168.", "127.")):
        try:
            if os.path.exists(cfile):
                v = open(cfile).read().strip()
                if v and not v.startswith(("10.", "172.", "192.168.")): return v
            import urllib.request
            v = urllib.request.urlopen("https://ipify.org", timeout=2).read().decode().strip()
            if v:
                open(cfile, "w").write(v)
                return v
        except Exception:
            pass
    return cur_ip

def render_hud():
    cfg = load_cfg()
    if not cfg.get("show_hud", True):
        return
    th = THEMES.get(cfg.get("theme", "cyberpunk"), THEMES["cyberpunk"])
    p, s, ok, w = th["p"], th["s"], th["ok"], th["w"]
    wh, rst = "\033[38;5;255m", "\033[0m"
    t = fast_telemetry()
    m = cfg.get("metrics", {})
    parts = []
    if m.get("cpu", True):    parts.append(f"{wh}CPU:{rst} {ok}{t['cpu']}{rst}")
    if m.get("ram", True):    parts.append(f"{wh}RAM:{rst} {w}{t['ram']}{rst}")
    if m.get("disk", True):   parts.append(f"{wh}DISCO:{rst} {p}{t['disk']}{rst}")
    if m.get("bots", True):   parts.append(f"{wh}BOTS:{rst} {s}{t['svcs']}{rst}")
    if m.get("uptime", True): parts.append(f"{wh}UP:{rst} {ok}{t['uptime']}{rst}")
    if parts:
        print(f"  {p}⚡ TURBO HUD:{rst} " + " │ ".join(parts))

def render_main_header():
    cfg = load_cfg()
    th_key = cfg.get("theme", "cyberpunk")
    th = THEMES.get(th_key, THEMES["cyberpunk"])
    p, s, ok, w = th["p"], th["s"], th["ok"], th["w"]
    wh, rst = "\033[38;5;255m", "\033[0m"
    spd = cfg.get("speed", 0.04)
    spd_lbl = "0.00s" if spd == 0 else f"{spd:.2f}s"

    print(f"{p}╔══════════════════════════════════════════════════════════════════════════════╗{rst}")
    print(f"{p}║{s}      ⚡ THE VINCEL PANEL PRO v28.7 — FAST & FURIOUS HYPER-TURBO [111 MÓDULOS]       {p}║{rst}")
    print(f"{p}╚══════════════════════════════════════════════════════════════════════════════╝{rst}")
    render_hud()
    print(f"  {p}•{rst} {wh}Tema:{rst} {w}{th['name']}{rst}  {p}│{rst}  {wh}Animación:{rst} {p}{spd_lbl}{rst}  {p}│{rst}  {wh}Shield:{rst} {ok}PROTEGIDO 24/7{rst}\n")

if __name__ == "__main__":
    if "--intro" in sys.argv:
        play_cyber_intro("--force" in sys.argv)
    elif "--bar" in sys.argv:
        render_hud()
    elif "--header" in sys.argv:
        render_main_header()
    elif "--header" in sys.argv:
        render_main_header()

