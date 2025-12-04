root@puppet1:/etc/puppetlabs/code/environments/production/modules/profile/manifests/pxe# cat tftp.pp 
class profile::pxe::tftp {

  package { 'tftpd-hpa':
    ensure => installed,
  }

  file { '/etc/default/tftpd-hpa':
    ensure  => file,
    content => template('profile/pxe/tftpd-hpa.erb'),
    notify  => Service['tftpd-hpa'],
  }

  file { '/srv/tftp':
    ensure => directory,
  }

  service { 'tftpd-hpa':
    ensure => running,
    enable => true,
  }
}
