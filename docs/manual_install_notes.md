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

## Terminalserver
1. Konfigurera nätverk (Statisk IP 10.0.20.30)
2. Installera SSH: `sudo apt install openssh-server`
3. Konfigurera UFW (Brandvägg):
   ```bash
   sudo apt install ufw -y
   sudo ufw default deny incoming
   sudo ufw allow from 10.0.20.0/24 to any port 22
   sudo ufw enable

# Loopa 1 till 20 och skapa användare utan lösenordsprompt
for i in $(seq -w 1 20); do
   sudo adduser user$i --disabled-password --gecos ""
done

# Installera NFS-klient och skapa mapp
sudo apt install nfs-common -y
sudo mkdir -p /mnt/shared

# Montera utdelning från PuppetDB (10.0.20.42) persistent
echo "10.0.20.42:/srv/shared /mnt/shared nfs defaults 0 0" | sudo tee -a /etc/fstab
sudo mount -a
