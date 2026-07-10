## Test 1 — Load balancing works

From a client machine:
```bash
for i in {1..10}; do curl -s http://myproject.com; echo; done
```
You should see the response alternate between VM2 and VM3 (make each
`index.html` say which host it is, e.g. `Served by VM2`).

## Test 2 — Nginx-level failover (kill a backend)

```bash
# On VM2
sudo systemctl stop nginx
```
Then from the client:
```bash
for i in {1..5}; do curl -s http://myproject.com; echo; done
```
All 5 responses should now come from VM3 only. Check VM1's Nginx error
log to confirm it marked VM2 as down:
```bash
sudo tail -f /var/log/nginx/error.log
```

## Test 3 — OS-level self-healing (cron auto-restart)

With VM2's nginx still stopped, wait up to 60 seconds, then check:
```bash
# On VM2
sudo systemctl status nginx     # should show "active (running)" again
cat /var/log/health_check.log   # should show DOWN + RECOVERED entries
```
Then re-run Test 1 — VM2 should be back in rotation.

