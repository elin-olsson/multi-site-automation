# Manuella Installationsanteckningar

Här samlar vi kommandon och steg för att manuellt sätta upp noderna.

## 1. DNS & DHCP (nameserver-dhcp)

### Konfiguration
1. Konfigurera nätverk:
   ```bash
   sudo nano /etc/network/interfaces
   ```

2. Installera tjänster:
   ```bash
   sudo apt install isc-dhcp-server bind9 dnsutils -y
   ```

### Bind9 (DNS)
3. Konfigurera Bind9:
   ```bash
   # Redigera huvudkonfiguration
   sudo nano /etc/bind/named.conf.options
   sudo nano /etc/bind/named.conf.local
   
   # Skapa zonfil
   sudo mkdir -p /etc/bind/zones
   sudo nano /etc/bind/zones/db.lab.local
   ```

### DHCP Server
4. Konfigurera DHCP:
   ```bash
   sudo nano /etc/dhcp/dhcpd.conf
   sudo nano /etc/default/isc-dhcp-server
   ```

### Starta tjänster
5. Starta om:
   ```bash
   sudo systemctl restart bind9 isc-dhcp-server
   sudo systemctl enable bind9 isc-dhcp-server
   ```

---

## 2. HAProxy (Load Balancer)

### Installation
1. Konfigurera nätverk (Statisk IP `10.0.10.10`)
2. Installera:
   ```bash
   sudo apt install haproxy -y
   ```

### Konfiguration
3. Redigera konfiguration:
   ```bash
   sudo nano /etc/haproxy/haproxy.cfg
   ```
   
   Lägg till i konfigurationen:
   ```haproxy
   frontend web_frontend
       bind *:80
       default_backend web_servers
   
   backend web_servers
       server web1 10.0.10.21:80 check
       server web2 10.0.10.22:80 check
       server web3 10.0.10.23:80 check
   ```

4. Starta om:
   ```bash
   sudo systemctl restart haproxy
   sudo systemctl enable haproxy
   ```

---

## 3. Web Servers (Apache)

### Grundinstallation
För varje server (WEB1, WEB2, WEB3):

1. Sätt hostname:
   ```bash
   sudo hostnamectl set-hostname WEB1  # ändra siffra för varje server
   ```

2. Konfigurera nätverk:
   - WEB1: `10.0.10.21`
   - WEB2: `10.0.10.22`
   - WEB3: `10.0.10.23`

3. Installera Apache:
   ```bash
   sudo apt update
   sudo apt install apache2 -y
   ```

4. Skapa index-fil:
   ```bash
   sudo nano /var/www/html/index.html
   ```
   Lägg till unik innehåll för varje server.

5. Aktivera:
   ```bash
   sudo systemctl enable apache2
   sudo systemctl start apache2
   ```

---

## 4. LibreNMS (Övervakning & SNMP Traps)

### Nätverkskonfiguration
- IP: `10.0.20.60`
- Gateway: `10.0.20.254`
- Hostname: `LibreNMS`

### Installation
Följ officiell dokumentation för Ubuntu/Debian (Nginx, PHP, MariaDB).

### SNMP Trap Daemon
1. Installera:
   ```bash
   sudo apt install snmptrapd
   ```

2. Konfigurera `/etc/snmp/snmptrapd.conf`:
   ```conf
   disableAuthorization yes
   authCommunity log public
   authCommunity execute public
   authCommunity net public
   # lägg en rad till varje cisco enhet och med egen EngineID
   createUser -e 8000000903000C5BEE5B0000 authPrivUser SHA authPassword AES privPassword
   traphandle default /opt/librenms/snmptrap.php
   ```

3. Konfigurera /etc/systemd/system/snmptrapd.service.d/mibs.conf för Ciscokompatibilitet:
   ```bash
   [Service]
    Environment=MIBDIRS=+/opt/librenms/mibs:/opt/librenms/mibs/cisco
    Environment=MIBS=+IF-MIB
   ```

4. Starta:
   ```bash
   sudo systemctl enable --now snmptrapd
   ```
### Cisco-enheter (SNMPv3 & Traps)
```cisco
conf t
snmp-server group V3GROUP v3 priv
snmp-server user authPrivUser V3GROUP v3 auth sha authPassword priv aes 128 privPassword
snmp-server group V3GROUP v3 auth authPrivUser
snmp-server group V3GROUP v3 priv read ALL write ALL
snmp-server view ALL iso included
snmp-server enable traps snmp authentication linkdown linkup coldstart warmstart
snmp-server host 10.0.20.60 version 3 priv authPrivUser
```

### Arista-enheter (CE-DC)
```arista
conf t
snmp-server view ALL iso included
snmp-server group V3GROUP v3 priv read ALL
snmp-server user authPrivUser V3GROUP v3 auth sha authPassword priv aes privPassword
snmp-server host 10.0.20.60 vrf default version 3 priv authPrivUser
snmp-server enable traps bgp
snmp-server enable traps ospf
snmp-server enable traps snmp
```

### Lägg till i Web-GUI
1. Gå till `http://10.0.20.60`
2. Add Device → Hostname: (IP till router)
3. SNMP Version: v3
4. Auth Level: authPriv
5. Crypto: SHA / AES

---

## 5. Terminalserver

### Grundinstallation
1. Statisk IP: `10.0.20.30`
2. Installera SSH:
   ```bash
   sudo apt install openssh-server
   ```

### Brandvägg (UFW)
3. Konfigurera:
   ```bash
   sudo apt install ufw -y
   sudo ufw default deny incoming
   sudo ufw allow from 10.0.20.0/24 to any port 22
   sudo ufw enable
   ```

### Skapa användare
4. Skript för 20 användare:
   ```bash
   for i in $(seq -w 1 20); do
     sudo adduser user$i --disabled-password --gecos ""
   done
   ```

### Sessionsgräns
5. Max 20 inloggade:
   ```bash
   echo "* hard maxlogins 20" | sudo tee -a /etc/security/limits.conf
   ```

### NFS-klient
6. Gemensam lagring:
   ```bash
   sudo apt install nfs-common -y
   sudo mkdir -p /mnt/shared
   echo "10.0.20.42:/srv/shared /mnt/shared nfs defaults 0 0" | sudo tee -a /etc/fstab
   sudo mount -a
   ```

---

## 6. Puppet2 (Secondary Puppet Server)

### Grundkonfiguration
1. Hostname:
   ```bash
   sudo hostnamectl set-hostname puppet2.lab.local
   ```

2. Hosts-fil:
   ```bash
   echo "10.0.20.41 puppet2.lab.local puppet2" | sudo tee -a /etc/hosts
   ```

3. Statisk IP: `10.0.20.41`

### Puppet Server Installation
4. Installera:
   ```bash
   wget https://apt.puppetlabs.com/puppet8-release-bookworm.deb
   sudo dpkg -i puppet8-release-bookworm.deb
   sudo apt update
   sudo apt install puppetserver puppetdb-termini -y
   ```

5. Konfigurera `/etc/puppetlabs/puppet/puppet.conf`:
   ```ini
   [main]
   server = puppet2.lab.local
   ```

6. Starta:
   ```bash
   sudo systemctl enable --now puppetserver
   ```

---

## 7. PuppetDB (Databas & NFS & Agent)

### Grundkonfiguration
1. Statisk IP: `10.0.20.42`

### NFS Server
2. Installera:
   ```bash
   sudo apt install nfs-kernel-server -y
   sudo mkdir -p /srv/shared
   sudo chown -R nobody:nogroup /srv/shared
   ```

3. Export:
   ```bash
   echo "/srv/shared 10.0.20.0/24(rw,sync,no_subtree_check)" | sudo tee -a /etc/exports
   sudo exportfs -a
   sudo systemctl restart nfs-kernel-server
   ```

### Puppet Agent
4. Installera:
   ```bash
   wget https://apt.puppetlabs.com/puppet8-release-bookworm.deb
   sudo dpkg -i puppet8-release-bookworm.deb
   sudo apt update
   sudo apt install puppet -y
   ```

5. Konfigurera `/etc/puppetlabs/puppet/puppet.conf`:
   ```ini
   [main]
   server = puppet1.lab.local
   ```

6. Starta:
   ```bash
   sudo systemctl enable --now puppet
   ```

---

## 8. Puppet1 (Primary Master & PXE)

### Grundkonfiguration
1. Hostname och IP:
   ```bash
   sudo hostnamectl set-hostname puppet1.lab.local
   echo "10.0.20.40 puppet1.lab.local puppet1" | sudo tee -a /etc/hosts
   ```

### Puppet Server
2. Installera:
   ```bash
   wget https://apt.puppetlabs.com/puppet7-release-bullseye.deb
   sudo dpkg -i puppet7-release-bullseye.deb
   sudo apt update
   sudo apt install puppetserver -y
   ```

3. Konfigurera `/etc/puppetlabs/puppet/puppet.conf`:
   ```ini
   [main]
   server = puppet1.lab.local
   certname = puppet1.lab.local
   ```

4. Java minne (`/etc/default/puppetserver`):
   ```bash
   JAVA_ARGS="-Xms512m -Xmx512m"
   ```

5. Starta:
   ```bash
   sudo systemctl enable --now puppetserver puppet
   ```

---

## 9. PXE Server (pxe-srv)

### Grundkonfiguration
1. Hostname och IP:
   ```bash
   sudo hostnamectl set-hostname pxe-srv.lab.local
   echo -e "10.0.20.50 pxe-srv.lab.local\n10.0.20.40 puppet1.lab.local puppet1" | sudo tee -a /etc/hosts
   ```

### Puppet Agent
2. Installera:
   ```bash
   sudo apt install puppet-agent -y
   ```

3. PATH:
   ```bash
   echo 'export PATH=$PATH:/opt/puppetlabs/bin' >> ~/.bashrc
   source ~/.bashrc
   ```

4. Konfigurera `/etc/puppetlabs/puppet/puppet.conf`:
   ```ini
   [main]
   server = puppet1.lab.local
   certname = pxe-srv.lab.local
   ```

5. Starta agent:
   ```bash
   sudo systemctl enable --now puppet
   ```

### Certifikatsignering
6. På Puppet1-mastern:
   ```bash
   sudo /opt/puppetlabs/bin/puppetserver ca sign --certname pxe-srv.lab.local
   ```

### Windows ISO
7. Hämta Windows 10 ISO:
   ```bash
   curl -L -A "Mozilla/5.0" -o /root/Win10.iso "https://software.download.prss.microsoft.com/dbazure/Win10_22H2_Swedish_x64v1.iso?t=85673b2a-741e-4e35-84d0-b9f30be06140&P1=1764942742&P2=601&P3=2&P4=0mt4VP5in12SUxN5JcrOCPZp%2BOlqG0F1zkfHuhFNpdMuP0mVMi%2Bo7%2FmdT2cqSAVYuUjaBS9yz2QEnWQ%2B%2FBC%2FPGvKVFjMUa%2BskvWzrKQeN5f4cnxVwaIqziWBVfNrp4wNHyXYT%2BrF9OENbVS9r%2FC51GnK4yrGN5kmHTyKBKSrA9QnuF%2BxhAUdaYKd8kdjGKeHS2ROy0VrA7QbO1xzxO2RjX1kEkU4xkfhiG1GR8%2BwITMGZskP9f4z9K84QOMpJDmSL5BwPBueYErdQEoByZsGhHmA5NX3IPesahPunRmOvhxHYkdNVA94XrR8aoarfE4BbzreoiZKqHUBE%2BzYpFmnlw%3D%3D"
   ```

---

## 10. Felsökning

### SSH mot äldre Cisco-enheter
Om problem med "key-exchange method":
```bash
ssh -oKexAlgorithms=+diffie-hellman-group14-sha1 -oHostKeyAlgorithms=+ssh-rsa <användare>@<ip-adress>
```

### PXE-Boot & Nätverksanalys (Branch A/B)
Körs på PXE/DHCP-servern (`pxe-srv.lab.local`)

**Trafikanalys** (verifiera DHCP Relay):
```bash
sudo tcpdump -ni ens4 port 67 or port 68
```
*Vad du ska se:* Klientens `DISCOVER/REQUEST` och serverns `OFFER/ACK`

**DHCP-loggar**:
```bash
sudo journalctl -u isc-dhcp-server -f
```
*Vad du ska se:* IP-tilldelning, `next-server` (PXE-serverns IP) och `filename`


