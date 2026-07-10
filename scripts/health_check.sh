#!/bin/bash
# Self-healing health check for Nginx (VM1 load balancer, VM2/VM3 backend servers)
# Same script on all 3 VMs since all 3 run Nginx.
# Install: /usr/local/bin/health_check.sh
# Cron:    * * * * * /usr/local/bin/health_check.sh

SERVICE="nginx"
LOG="/var/log/health_check.log"
URL="http://localhost"

if ! curl -s -o /dev/null -w "%{http_code}" "$URL" | grep -q "200"; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $SERVICE DOWN - restarting" >> "$LOG"
    systemctl restart "$SERVICE"

    if systemctl is-active --quiet "$SERVICE"; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SERVICE RECOVERED" >> "$LOG"
    else
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SERVICE RESTART FAILED" >> "$LOG"
    fi
fi
