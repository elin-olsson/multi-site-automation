# Sökväg på Puppet Master: /etc/puppetlabs/code/environments/production/modules/profile/manifests/pxe/http.pp
class profile::pxe::http {

  # PACKAGES
  package { 'apache2':
    ensure => installed,
  }

  # BASE WEB ROOT
  # Se till att webroot finns (bra grund, även om Apache skapar den)
  file { '/var/www/html':
    ensure => directory,
  }

  # DEBIAN PRESEED (som ni hade innan)
  file { '/var/www/html/preseed':
    ensure  => directory,
    require => File['/var/www/html'],
  }

  file { '/var/www/html/preseed/debian-12.cfg':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/debian-12.cfg',
    require => File['/var/www/html/preseed'],
  }

  # WINPE / WINDOWS PXE-BOOT
  # Katalog för WinPE-filer
  file { '/var/www/html/winpe':
    ensure  => directory,
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0755',
    require => File['/var/www/html'],
  }

  # wimboot (hämtad från ipxe.org, lagras i modules/profile/files/pxe/winpe/)
  file { '/var/www/html/winpe/wimboot':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/winpe/wimboot',
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html/winpe'],
  }

  # WinPE/Windows bootfiler (från Windows-ISO)
  file { '/var/www/html/winpe/bootmgr':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/winpe/bootmgr',
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html/winpe'],
  }

  file { '/var/www/html/winpe/BCD':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/winpe/BCD',
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html/winpe'],
  }

  file { '/var/www/html/winpe/boot.sdi':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/winpe/boot.sdi',
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html/winpe'],
  }

  file { '/var/www/html/winpe/boot.wim':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/winpe/boot.wim',
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html/winpe'],
  }

  # iPXE-scriptet som iPXE (ipxe.lkrn) ska chain:a
  file { '/var/www/html/winpe.ipxe':
    ensure  => file,
    content => template('profile/pxe/winpe.ipxe.erb'),
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    require => File['/var/www/html'],
  }

  # SERVICE
  service { 'apache2':
    ensure  => running,
    enable  => true,
    require => Package['apache2'],
  }

}
