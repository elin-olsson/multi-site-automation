class profile::pxe::http {

  package { 'apache2':
    ensure => installed,
  }

  service { 'apache2':
    ensure => running,
    enable => true,
  }

  file { '/var/www/html/preseed':
    ensure => directory,
  }

  # Exempel: lägg in preseedfil
  file { '/var/www/html/preseed/debian-12.cfg':
    ensure  => file,
    source  => 'puppet:///modules/profile/pxe/debian-12.cfg',
  }
}
