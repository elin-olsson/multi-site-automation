# Manuella Installationsanteckningar

Här samlar vi kommandon och steg för att manuellt sätta upp noderna.

## DNS & DHCP (nameserver-dhcp)

1. Konfigurera nätverk:
   `sudo nano /etc/network/interfaces`

2. Installera tjänster:
   `sudo apt install isc-dhcp-server bind9 dnsutils -y`

3. Konfigurera Bind9:
   - Redigera `/etc/bind/named.conf.options` (Forwarders, listen-on)
   - Redigera `/etc/bind/named.conf.local` (Lägg till zon "lab.local")
   - Skapa zonfil `/etc/bind/zones/db.lab.local`

4. Konfigurera DHCP:
   - Redigera `/etc/dhcp/dhcpd.conf` (Subnet, routers, dns)
   - Ange interface i `/etc/default/isc-dhcp-server`

5. Starta om:
   `sudo systemctl restart bind9 isc-dhcp-server`

## HAProxy (Load Balancer)

1. Konfigurera nätverk (Statisk IP 10.0.10.10)

2. Installera:
   `sudo apt install haproxy -y`

3. Konfigurera:
   `sudo nano /etc/haproxy/haproxy.cfg`
   - Lägg till frontend (bind *:80)
   - Lägg till backend (web1, web2, web3)

4. Starta om:
   `sudo systemctl restart haproxy`

## Web Servers (Apache)

1. Sätt hostname:
   `sudo hostnamectl set-hostname WEB1` (byt siffra för web2/web3)

2. Konfigurera nätverk (Statisk IP 10.0.10.21 / .22 / .23)

3. Uppdatera & Installera:
   - `sudo apt update`
   - `sudo apt install apache2 -y`

4. Skapa startsida:
   `sudo nano /var/www/html/index.html`

5. Aktivera:
   `sudo systemctl enable apache2 && sudo systemctl start apache2`

## LibreNMS (Övervakning & SNMP Traps)

1. Konfigurera nätverk:
   - IP: `10.0.20.60`
   - Gateway: `10.0.20.254`
   - Hostname: `LibreNMS`

2. Installation:
   Följ officiell dokumentation för Ubuntu/Debian (Nginx, PHP, MariaDB).

3. Konfigurera SNMP Trap Daemon (på LibreNMS-servern):
   `sudo apt install snmptrapd`

   Redigera `/etc/snmp/snmptrapd.conf` och lägg in:
   `disableAuthorization yes`
   `authCommunity log public`
   `authCommunity execute public`
   `authCommunity net public`
   `createUser -e 8000000903000C5BEE5B0000 authPrivUser SHA authPassword AES privPassword`
   `traphandle default /opt/librenms/snmptrap.php`

   Starta tjänsten:
   `sudo systemctl enable --now snmptrapd`

4. Konfigurera Cisco-enheter (SNMPv3 & Traps):
   `conf t`
   `snmp-server group V3GROUP v3 priv`
   `snmp-server user authPrivUser V3GROUP v3 auth sha authPassword priv aes 128 privPassword`
   `snmp-server group V3GROUP v3 auth authPrivUser`
   `snmp-server group V3GROUP v3 priv read ALL write ALL`
   `snmp-server view ALL iso included`
   `snmp-server enable traps snmp authentication linkdown linkup coldstart warmstart`
   `snmp-server host 10.0.20.60 version 3 priv authPrivUser`

5. Konfigurera Arista-enheter (CE-DC):
   `conf t`
   `snmp-server view ALL iso included`
   `snmp-server group V3GROUP v3 priv read ALL`
   `snmp-server user authPrivUser V3GROUP v3 auth sha authPassword priv aes privPassword`
   `snmp-server host 10.0.20.60 vrf default version 3 priv authPrivUser`
   `snmp-server enable traps bgp`
   `snmp-server enable traps ospf`
   `snmp-server enable traps snmp`

6. Lägg till enheter i Web-GUI:
   - Gå till http://10.0.20.60
   - Add Device -> Hostname: (IP till router)
   - SNMP Version: v3
   - Auth Level: authPriv
   - Crypto: SHA / AES

## Terminalserver

1. Konfigurera nätverk (Statisk IP 10.0.20.30)

2. Installera SSH:
   `sudo apt install openssh-server`

3. Konfigurera UFW (Brandvägg - Endast MGMT):
   - `sudo apt install ufw -y`
   - `sudo ufw default deny incoming`
   - `sudo ufw allow from 10.0.20.0/24 to any port 22`
   - `sudo ufw enable`

4. Skapa användare (script):
   `for i in $(seq -w 1 20); do sudo adduser user$i --disabled-password --gecos ""; done`

5. Sätt sessionsgräns (Max 20 inloggade):
   `echo "* hard maxlogins 20" | sudo tee -a /etc/security/limits.conf`

6. Konfigurera NFS-klient (Gemensam lagring):
   - `sudo apt install nfs-common -y`
   - `sudo mkdir -p /mnt/shared`
   - `echo "10.0.20.42:/srv/shared /mnt/shared nfs defaults 0 0" | sudo tee -a /etc/fstab`
   - `sudo mount -a`

## Puppet2 (Secondary Puppet Server)

1. Sätt hostname:
   `sudo hostnamectl set-hostname puppet2.lab.local`

2. Uppdatera hosts-filen:
   Lägg till `10.0.20.41 puppet2.lab.local puppet2` i `/etc/hosts`

3. Konfigurera nätverk (Statisk IP 10.0.20.41)

4. Installera Puppet Server:
   - `wget https://apt.puppetlabs.com/puppet8-release-bookworm.deb`
   - `sudo dpkg -i puppet8-release-bookworm.deb`
   - `sudo apt update`
   - `sudo apt install puppetserver puppetdb-termini -y`

5. Konfigurera:
   Lägg till `server = puppet2.lab.local` under `[main]` i `/etc/puppetlabs/puppet/puppet.conf`

6. Aktivera:
   `sudo systemctl enable --now puppetserver`

## PuppetDB (Databas & NFS & Agent)

1. Konfigurera nätverk (Statisk IP 10.0.20.42)

2. Installera NFS Server (Gemensam lagring):
   - `sudo apt install nfs-kernel-server -y`
   - `sudo mkdir -p /srv/shared`
   - `sudo chown -R nobody:nogroup /srv/shared`

3. Konfigurera NFS-export:
   - Lägg till `/srv/shared 10.0.20.0/24(rw,sync,no_subtree_check)` i `/etc/exports`
   - `sudo exportfs -a && sudo systemctl restart nfs-kernel-server`

4. Installera Puppet Agent:
   - `wget https://apt.puppetlabs.com/puppet8-release-bookworm.deb`
   - `sudo dpkg -i puppet8-release-bookworm.deb`
   - `sudo apt update && sudo apt install puppet -y`

5. Konfigurera Agent:
   Ändra server till `server = puppet1.lab.local` i `/etc/puppetlabs/puppet/puppet.conf`

6. Starta:
   `sudo systemctl enable --now puppet`

## Puppet1 (Primary Master & PXE)

1. Konfigurera nätverk (Statisk IP 10.0.20.40)
   - `sudo hostnamectl set-hostname puppet1.lab.local`
   - Redigera `/etc/hosts`: Lägg till `10.0.20.40 puppet1.lab.local puppet1`

2. Installera Puppet Server:
   - `wget https://apt.puppetlabs.com/puppet7-release-bullseye.deb`
   - `sudo dpkg -i puppet7-release-bullseye.deb`
   - `sudo apt update`
   - `sudo apt install puppetserver -y`

3. Konfigurera Puppet Server:
   - Redigera `/etc/puppetlabs/puppet/puppet.conf`:
     `[main]`
     `server = puppet1.lab.local`
     `certname = puppet1.lab.local`
   - Redigera `/etc/default/puppetserver`: `JAVA_ARGS="-Xms512m -Xmx512m"`

4. Starta tjänster:
   `sudo systemctl enable --now puppetserver puppet`

## PXE Server (pxe-srv)

1. Konfigurera nätverk (Statisk IP 10.0.20.50):
   `sudo hostnamectl set-hostname pxe-srv.lab.local`
   Redigera `/etc/hosts`: Lägg till både `10.0.20.50 pxe-srv.lab.local` och `10.0.20.40 puppet1.lab.local puppet1`

2. Installera Puppet Agent:
   `sudo apt install puppet-agent -y`

3. Lägg till Puppet i PATH:
   `echo 'export PATH=$PATH:/opt/puppetlabs/bin' >> ~/.bashrc && source ~/.bashrc`

4. Konfigurera Puppet Agent:
   Redigera `/etc/puppetlabs/puppet/puppet.conf`:
   `[main]`
   `server = puppet1.lab.local`
   `certname = pxe-srv.lab.local`

5. Starta agenten:
   `sudo systemctl enable --now puppet`

6. Signera certifikat (på Puppet1):
   `sudo /opt/puppetlabs/bin/puppetserver ca sign --certname pxe-srv.lab.local`

7. Hämta Windows 10 ISO (för WinPE):
   `curl -L -A "Mozilla/5.0" -o /root/Win10.iso "https://software.download.prss.microsoft.com/dbazure/Win10_22H2_Swedish_x64v1.iso?t=85673b2a-741e-4e35-84d0-b9f30be06140&P1=1764942742&P2=601&P3=2&P4=0mt4VP5in12SUxN5JcrOCPZp%2BOlqG0F1zkfHuhFNpdMuP0mVMi%2Bo7%2FmdT2cqSAVYuUjaBS9yz2QEnWQ%2B%2FBC%2FPGvKVFjMUa%2BskvWzrKQeN5f4cnxVwaIqziWBVfNrp4wNHyXYT%2BrF9OENbVS9r%2FC51GnK4yrGN5kmHTyKBKSrA9QnuF%2BxhAUdaYKd8kdjGKeHS2ROy0VrA7QbO1xzxO2RjX1kEkU4xkfhiG1GR8%2BwITMGZskP9f4z9K84QOMpJDmSL5BwPBueYErdQEoByZsGhHmA5NX3IPesahPunRmOvhxHYkdNVA94XrR8aoarfE4BbzreoiZKqHUBE%2BzYpFmnlw%3D%3D"`

## Felsökning
1. **SSH mot äldre Cisco-enheter:**
   Om du får problem med "key-exchange method" när du ansluter till
   Cisco-routrar/switchar från moderna servrar (t.ex. Puppet), använd
   följande flaggor för att tillåta äldre algoritmer:
   `ssh -oKexAlgorithms=+diffie-hellman-group14-sha1 -oHostKeyAlgorithms=+ssh-rsa <användare>@<ip-adress>`

2. **PXE-Boot & Nätverksanalys (Branch A/B):**
   Dessa steg körs på PXE/DHCP-servern (`pxe-srv.lab.local`) för att se vad som händer när en klient i filialen försöker boota. Detta verifierar att DHCP Relay fungerar korrekt.

   **Trafikanalys (Kolla om trafik når servern):**
   Kör: `sudo tcpdump -ni ens4 port 67 or port 68`
   *Vad du ska se:* Klientens begäran (`DISCOVER/REQUEST`) och serverns svar (`OFFER/ACK`). Om du **inte** ser trafik, har DHCP Relay på Branch-routern misslyckats.

   **DHCP-loggar (Kolla serversvaret):**
   Kör: `sudo journalctl -u isc-dhcp-server -f`
   *Vad du ska se:* Att servern tilldelar IP och skickar ut `next-server` (PXE-serverns IP) och `filename`.
