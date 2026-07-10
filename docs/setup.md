# Setup

## 1. VM1 — Nginx Load Balancer

```bash
sudo yum install nginx -y        # or apt install nginx
sudo cp nginx/vm1_loadbalancer.conf /etc/nginx/conf.d/loadbalancer.conf
# edit the file there is 2 options, replace <VM2_IP> and <VM3_IP> with real IPs
sudo nginx -t                    # test config syntax
sudo systemctl enable --now nginx
```

## 2. VM2 and VM3 — Nginx Web Servers

```bash
sudo yum install nginx -y        # or apt install nginx
sudo mkdir -p /var/www/myproject/html
echo "<h1>Served by $(hostname)</h1>" | sudo tee /var/www/myproject/html/index.html
sudo cp nginx/vm2_vm3_backend.conf /etc/nginx/conf.d/webserver.conf
sudo nginx -t
sudo systemctl enable --now nginx
```

## 3. Health checks (all 3 VMs — same script everywhere)

```bash
sudo cp scripts/health_check.sh /usr/local/bin/health_check.sh
sudo chmod +x /usr/local/bin/health_check.sh
sudo touch /var/log/health_check.log
```

Add to root's crontab on each VM (`sudo crontab -e`):

```
* * * * * /usr/local/bin/health_check.sh
```

Verify with `sudo crontab -l`.

## 4. Firewall (if enabled) in all 3 VMs

```bash
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload
```
