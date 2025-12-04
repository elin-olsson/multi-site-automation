root@puppet1:/etc/puppetlabs/code/environments/production/manifests# cat site.pp 
node 'pxe-srv.lab.local' {
  include role::provisioner
}
