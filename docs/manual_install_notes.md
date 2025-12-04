# Manuella Installationsanteckningar
Här samlar vi kommandon och steg för att manuellt sätta upp noderna (innan Puppet tar över).

## DNS & DHCP (nameserver-dhcp)
1. Konfigurera nätverk: `sudo nano /etc/network/interfaces`
2. Installera tjänster: `sudo apt install isc-dhcp-server bind9 dnsutils -y`
3. Konfigurera Bind9:
   - Redigera `/etc/bind/named.conf.options` (Forwarders, listen-on)
   - Redigera `/etc/bind/named.conf.local` (Lägg till zon "lab.local")
   - Skapa zonfil `/etc/bind/zones/db.lab.local`
4. Konfigurera DHCP:
   - Redigera `/etc/dhcp/dhcpd.conf` (Subnet, routers, dns)
   - Ange interface i `/etc/default/isc-dhcp-server`
5. Starta om: `sudo systemctl restart bind9 isc-dhcp-server`

## HAProxy (Load Balancer)
1. Konfigurera nätverk (Statisk IP 10.0.10.10)
2. Installera: `sudo apt install haproxy -y`
3. Konfigurera: `sudo nano /etc/haproxy/haproxy.cfg`
   - Lägg till frontend (bind *:80)
   - Lägg till backend (web1, web2, web3)
4. Starta om: `sudo systemctl restart haproxy`

## Web Servers (Apache)
1. Sätt hostname: `sudo hostnamectl set-hostname WEB1`
2. Konfigurera nätverk (Statisk IP)
3. Uppdatera & Installera: 
   - `sudo apt update`
   - `sudo apt install apache2 -y`
4. Skapa startsida: `sudo nano /var/www/html/index.html`
5. Aktivera: `sudo systemctl enable apache2 && sudo systemctl start apache2`

## LibreNMS
1. Sätt hostname: `sudo hostnamectl set-hostname LibreNMS`
2. Konfigurera nätverk (Statisk IP 10.0.20.60)
