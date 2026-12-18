import os, re, json, time, hmac, hashlib, sqlite3, urllib.request, urllib.parse
from http.server import HTTPServer, BaseHTTPRequestHandler

SEC = open("/etc/thevincel/lic_master_secret.key").read().strip().encode()
DB_PATH = "/etc/thevincel/usuarios_vincel.db"

def alert_tg(msg):
    ef = "/etc/thevincel/tg_bot.env"
    tok = cid = ""
    if os.path.exists(ef):
        for l in open(ef, errors="ignore"):
            if "=" in l and not l.startswith("#"):
                v = l.strip().split("=", 1)[1].strip().strip('"').strip("'")
                if not tok and ":" in v and len(v) > 30: tok = v
                if not cid and v.lstrip("-").isdigit() and 6 <= len(v.lstrip("-")) <= 15: cid = v
    if tok and cid:
        try:
            urllib.request.urlopen(f"https://telegram.org{tok}/sendMessage",
                data=urllib.parse.urlencode({"chat_id": cid, "text": msg, "parse_mode": "HTML"}).encode(), timeout=6)
        except Exception: pass

def check_db_license(key, client_ip, hwid):
    if not key or len(key) < 6:
        return False, "Clave vacía o inválida"
    found_valid = False
    bound_ip = ""
    for base_d in ("/etc/thevincel", "/root"):
      if not os.path.isdir(base_d): continue
      for fn in os.listdir(base_d):
        fp = os.path.join(base_d, fn)
        if fn.endswith(".json") and fn not in ("wa_contacts.json", "pending_orders.json", "shop_user_states.json", "release_manifest.json"):
            try:
                raw = open(fp, encoding="utf-8", errors="ignore").read()
                if key in raw:
                    data = json.loads(raw)
                    rec = data.get(key) if isinstance(data, dict) else next((x for x in data if isinstance(x, dict) and key in json.dumps(x)), None)
                    if isinstance(rec, dict):
                        st = str(rec.get("status", rec.get("estado", "active"))).lower()
                        exp = float(rec.get("expires_at", rec.get("expira_ts", rec.get("exp", time.time() + 86400))))
                        bound_ip = str(rec.get("ip", rec.get("bound_ip", ""))).strip()
                        if st not in ("revoked", "revocada", "banned", "expired", "vencida") and exp > time.time():
                            found_valid = True
                            break
                    else:
                        found_valid = True
                        break
            except Exception: pass
        elif fn.endswith(".db"):
            try:
                con = sqlite3.connect(fp)
                cur = con.cursor()
                for (tb,) in cur.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall():
                    rows = cur.execute(f"SELECT * FROM {tb}").fetchall()
                    for r in rows:
                        if any(str(c).strip() == key for c in r if c is not None):
                            found_valid = True
                            break
                    if found_valid: break
                con.close()
                if found_valid: break
            except Exception: pass

    txt_path = "/root/github_release/licencias.txt"
    if os.path.isfile(txt_path):
        try:
            import datetime
            with open(txt_path, "r", encoding="utf-8", errors="ignore") as tf:
                for line in tf:
                    parts = [x.strip() for x in line.strip().split("|")]
                    if parts and parts[0] == key:
                        if len(parts) > 1 and parts[1]:
                            bound_ip = parts[1]
                        if len(parts) > 2 and parts[2]:
                            try:
                                dt = datetime.datetime.strptime(parts[2][:19], "%Y-%m-%d_%H:%M:%S")
                                if dt.timestamp() < time.time():
                                    return False, "Licencia vencida"
                            except Exception:
                                pass
                        found_valid = True
                        break
        except Exception:
            pass
    if not found_valid:
        return False, "Licencia no registrada, vencida o revocada"
    if bound_ip and bound_ip not in ("", "0.0.0.0", "None", client_ip):
        alert_tg(f"🚨 <b>INTENTO DE CLONACIÓN DE LICENCIA</b>\n🔑 Clave: <code>{key}</code>\n🌐 IP Autorizada: <code>{bound_ip}</code>\n⚠️ IP Intrusa: <code>{client_ip}</code>\n🖥️ HWID: <code>{hwid[:16]}</code>")
        return False, f"Licencia vinculada a otra IP ({bound_ip})"
    return True, "Licencia Oficial Verificada"

class GuardHandler(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self):
        if self.path != "/v1/verify":
            self.send_response(404); self.end_headers(); return
        ln = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(ln) or b"{}")
        key = str(body.get("key", "")).strip()
        hwid = str(body.get("hwid", "")).strip()
        nonce = str(body.get("nonce", "")).strip()
        cip = self.client_address[0]
        ok, reason = check_db_license(key, cip, hwid)
        ts = int(time.time())
        sig = hmac.new(SEC, f"{int(ok)}|{key}|{cip}|{hwid}|{nonce}|{ts}".encode(), hashlib.sha256).hexdigest()
        resp = {"ok": ok, "reason": reason, "ts": ts, "ip": cip, "sig": sig}
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(resp).encode())

HTTPServer.allow_reuse_address = True
HTTPServer(("0.0.0.0", 9450), GuardHandler).serve_forever()
