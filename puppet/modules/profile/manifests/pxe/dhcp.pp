# Sökväg på Puppet Master: /etc/puppetlabs/code/environments/production/modules/profile/manifests/pxe/dhcp.pp
class profile::pxe::dhcp {

  package { 'isc-dhcp-server':
    ensure => installed,
  }

  # Vilket interface DHCP ska lyssna på
  file { '/etc/default/isc-dhcp-server':
    ensure  => file,
    content => template('profile/pxe/isc-dhcp-server.erb'),
    notify  => Service['isc-dhcp-server'],
  }

  # Själva DHCP-konfigurationen (inkl. PXE options)
  file { '/etc/dhcp/dhcpd.conf':
    ensure  => file,
    content => template('profile/pxe/dhcpd.conf.erb'),
    notify  => Service['isc-dhcp-server'],
  }

  service { 'isc-dhcp-server':
    ensure => running,
    enable => true,
    require => Package['isc-dhcp-server'],
  }
}
