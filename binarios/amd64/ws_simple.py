import socket, threading, sys
PORT = int(sys.argv[1])
def handle(c):
    try:
        req = c.recv(4096)
        if b"Upgrade: websocket" in req or b"GET " in req or b"CONNECT " in req:
            c.sendall(b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n")
        s = socket.create_connection(("127.0.0.1", 22))
        def fwd(a, b):
            try:
                while True:
                    d = a.recv(8192)
                    if not d: break
                    b.sendall(d)
            except Exception: pass
            finally: a.close(); b.close()
        threading.Thread(target=fwd, args=(c, s), daemon=True).start()
        fwd(s, c)
    except Exception: c.close()
srv = socket.socket(); srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", PORT)); srv.listen(256)
while True:
    cl, _ = srv.accept()
    threading.Thread(target=handle, args=(cl,), daemon=True).start()
