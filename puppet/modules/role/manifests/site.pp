# Sökväg på Puppet Master: /etc/puppetlabs/code/environments/production/manifests/site.pp

# Noddefinition för Puppet Master/PXE-servern
# Denna nod tilldelas rollen som installerar DHCP, TFTP och HTTP för PXE-boot.
node 'pxe-srv.lab.local' {
  include role::provisioner
}
