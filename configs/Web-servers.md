Web-servers
sudo nano /etc/hostname
Web-servers

sudo nano /etc/network/interfaces
auto lo
iface lo inet loopback

auto ens4
iface ens4 inet static
    address 10.0.20.21
    netmask 255.255.255.0
    gateway 10.0.20.254
sudo systemctl restart networking
