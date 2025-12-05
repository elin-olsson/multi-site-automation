# Sökväg på Puppet Master: /etc/puppetlabs/code/environments/production/modules/profile/manifests/pxe/tftp.pp
class profile::pxe::tftp {

  # PACKAGES
  # TFTP-server
  package { 'tftpd-hpa':
    ensure => installed,
  }

  # PXELINUX + SYSlinux (för Linux-installation)
  package { ['pxelinux', 'syslinux-common', 'syslinux']:
    ensure => installed,
  }

  # iPXE (för Windows-installation)
  package { 'ipxe':
    ensure => installed,
  }


  # CONFIGURATION FILES
  # /etc/default/tftpd-hpa (TFTP-server config)
  file { '/etc/default/tftpd-hpa':
    ensure  => file,
    content => template('profile/pxe/tftpd-hpa.erb'),
    notify  => Service['tftpd-hpa'],
  }


  # TFTP ROOT DIRECTORY STRUCTURE
  # Ensure TFTP root exists
  file { '/srv/tftp':
    ensure => directory,
  }

  # Directory for pxelinux configuration
  file { '/srv/tftp/pxelinux.cfg':
    ensure  => directory,
    require => File['/srv/tftp'],
  }

  # Default PXELINUX menu (Debian installer)
  file { '/srv/tftp/pxelinux.cfg/default':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/pxelinux-default',
    require => File['/srv/tftp/pxelinux.cfg'],
  }


  # BOOTLOADERS
  # pxelinux.0 (Linux / Debian boot loader)
  file { '/srv/tftp/pxelinux.0':
    ensure  => file,
    source  => '/usr/lib/PXELINUX/pxelinux.0',
    require => [Package['pxelinux'], File['/srv/tftp']],
  }

  # ipxe.lkrn (iPXE kernel for Windows boot chain)
  #
  # NOTE: verify path with:
  #   dpkg -L ipxe | grep lkrn
  #
  file { '/srv/tftp/ipxe.lkrn':
    ensure  => file,
    source  => '/usr/lib/ipxe/ipxe.lkrn',
    require => [Package['ipxe'], File['/srv/tftp']],
  }


  # SERVICE
  service { 'tftpd-hpa':
    ensure  => running,
    enable  => true,
    require => [
      Package['tftpd-hpa'],
      File['/srv/tftp'],
    ],
  }

}
