LB-Ingress 
sudo nano /etc/hostname
LB-Ingress

sudo nano /etc/network/interfaces
auto lo
iface lo inet loopback

auto ens4
iface ens4 inet static
    address 10.0.20.10
    netmask 255.255.255.0
    gateway 10.0.20.254
    dns-nameservers 1.1.1.1 8.8.8.8
sudo systemctl restart networking
