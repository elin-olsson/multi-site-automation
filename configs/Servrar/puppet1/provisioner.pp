root@puppet1:/etc/puppetlabs/code/environments/production/modules/role/manifests# cat provisioner.pp 
class role::provisioner {
  include profile::pxe::dhcp
  include profile::pxe::tftp
  include profile::pxe::http
}
