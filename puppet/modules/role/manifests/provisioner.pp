##Sökväg på servern: /etc/puppetlabs/code/environments/production/modules/role/manifests/

##Innehåll:
class role::provisioner {
  include profile::pxe::dhcp
  include profile::pxe::tftp
  include profile::pxe::http
}
