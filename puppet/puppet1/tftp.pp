root@puppet1:/etc/puppetlabs/code/environments/production/modules/profile/manifests/pxe# cat tftp.pp 
class profile::pxe::tftp {

  package { 'tftpd-hpa':
    ensure => installed,
  }

  package { ['pxelinux', 'syslinux-common', 'syslinux']:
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

  file { '/srv/tftp/pxelinux.cfg':
    ensure  => directory,
    require => File['/srv/tftp'],
  }

  file { '/srv/tftp/pxelinux.cfg/default':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/pxelinux-default',
    require => File['/srv/tftp/pxelinux.cfg'],
  }

  # Viktigt: se till att pxelinux.0 är en riktig fil i TFTP-root
  file { '/srv/tftp/pxelinux.0':
    ensure  => file,
    source  => '/usr/lib/PXELINUX/pxelinux.0',
    require => [Package['pxelinux'], File['/srv/tftp']],
  }

  service { 'tftpd-hpa':
    ensure  => running,
    enable  => true,
    require => [ Package['tftpd-hpa'], File['/srv/tftp'] ],
  }
}
