#!/usr/bin/env bash
# BikeLab self-check. Run: sudo bikelab-audit
ok(){ printf '[ OK ] %s\n' "$1"; }; bad(){ printf '[FAIL] %s\n' "$1"; FAIL=1; }; FAIL=0
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
ufw status | grep -q "Status: active" && ok "firewall active" || bad "firewall not active"
aa-status --enabled 2>/dev/null && ok "AppArmor enabled" || bad "AppArmor not enabled"
grep -q persistence /proc/mounts && ok "persistence mounted" || bad "persistence NOT mounted (files will be lost)"
passwd -S root | awk '{print $2}' | grep -q '^L' && ok "root login locked" || bad "root login not locked"
if sudo -l -U bike 2>/dev/null | grep -q NOPASSWD; then bad "passwordless sudo found"; else ok "sudo needs a password"; fi
[ "$(sysctl -n kernel.kptr_restrict)" = 2 ] && ok "kernel pointer hiding on" || bad "sysctl hardening missing"
test -f /etc/opt/chrome/policies/managed/bikelab.json && ok "Chrome policy present" || bad "Chrome policy missing"
echo; echo "Listening ports (should be almost empty):"; ss -tulpn | tail -n +2
echo; lynis audit system --quick --no-colors 2>/dev/null | tail -n 25
[ "$FAIL" = 0 ] && echo "ALL CHECKS PASSED" || echo "SOME CHECKS FAILED - read above"
exit "$FAIL"
