#!/bin/bash
iptables -C INPUT -p tcp --dport 22 -j ACCEPT 2>/dev/null || iptables -I INPUT 1 -p tcp --dport 22 -j ACCEPT
command -v fail2ban-client >/dev/null 2>&1 && fail2ban-client set sshd unbanip --all >/dev/null 2>&1 || true
systemctl is-active --quiet ssh || systemctl is-active --quiet sshd || systemctl restart ssh sshd 2>/dev/null
