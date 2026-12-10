#!/usr/bin/env bash
set -u
failed=0
check() {
    local label=$1 expected=$2 actual=$3
    if [[ "$expected" == "$actual" ]]; then
        printf 'OK   %s: %s\n' "$label" "$actual"
    else
        printf 'FAIL %s: expected %s, got %s\n' "$label" "$expected" "$actual"
        failed=1
    fi
}
settings=$(sshd -T)
ssh_value() { awk -v key="$1" '$1 == key { print $2; exit }' <<<"$settings"; }
check 'SSH port' 2222 "$(ssh_value port)"
check 'SSH root' no "$(ssh_value permitrootlogin)"
check 'SSH password' no "$(ssh_value passwordauthentication)"
check 'SSH authentication attempts' 3 "$(ssh_value maxauthtries)"
check 'SSH allowed users' devops "$(ssh_value allowusers)"
check 'Key permissions' 600 "$(stat -c %a /home/devops/.ssh/authorized_keys)"
ufw_state=$(LC_ALL=C ufw status verbose)
check 'UFW state' active "$(awk '/^Status:/{print $2}' <<<"$ufw_state")"
check 'UFW incoming policy' yes "$(grep -q 'deny (incoming)' <<<"$ufw_state" && echo yes || echo no)"
if [[ ${AUDIT_STAGE:-all} != 5 && -f /etc/nginx/sites-enabled/devops-site ]]; then
    check 'Nginx' active "$(systemctl is-active nginx)"
    check 'Static HTTPS' 200 "$(curl -sS -o /dev/null -w '%{http_code}' --resolve devops.local:443:127.0.0.1 --cacert /etc/ssl/certs/devops.crt https://devops.local/)"
    check 'TLS key permissions' 600 "$(stat -c %a /etc/ssl/private/devops.key)"
    check 'Certificate valid for 30 days' yes "$(openssl x509 -in /etc/ssl/certs/devops.crt -noout -checkend 2592000 >/dev/null && echo yes || echo no)"
fi
if [[ ${AUDIT_STAGE:-all} != 5 && -f /home/devops/app/docker-compose.yml ]]; then
    check 'Docker' active "$(systemctl is-active docker)"
    check 'App port' '127.0.0.1:5000' "$(docker compose --project-directory /home/devops/app port app 5000 2>/dev/null)"
    check 'App HTTPS' 200 "$(curl -sS -o /dev/null -w '%{http_code}' --resolve devops.local:443:127.0.0.1 --cacert /etc/ssl/certs/devops.crt https://devops.local/app/health)"
    check 'Database environment permissions' 600 "$(stat -c %a /home/devops/app/.env)"
fi
exit "$failed"
