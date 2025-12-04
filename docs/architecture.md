# Arkitektur & Design - Multi-Site Enterprise

Denna dokumentation beskriver designen för vår automatiserade multi-site-miljö bestående av ett datacenter (DC) och två filialer (Branch A och Branch B).

## 1. Översikt
Lösningen knyter samman tre sajter via eBGP över ett WAN. Centrala tjänster levereras från DC och konsumeras av klienter på filialerna. All infrastruktur provisioneras och hanteras centralt via Puppet.

### Sajter
* **Data Center (DC):** Huvudsite med servrar, redundanta internetlänkar och tjänster.
* **Branch A:** Filial med Cisco-router och tunna klienter (Debian).
* **Branch B:** Filial med Cisco-router och tunna klienter (Windows).

## 2. Nätverksdesign

### Topologi & Routing
Vi använder **eBGP** för all routing mellan sajter och mot internetleverantörer (ISP).
* **Enterprise AS:** 65000
* **Routingprotokoll:** BGP (IPv4 unicast)

| Enhet | Roll | AS-nummer | Koppling |
| :--- | :--- | :--- | :--- |
| **PE-DC1/2** | Provider Edge (ISP) | 65010 / 65011 | Levererar WAN till DC |
| **CE-DC1/2** | Customer Edge (Arista) | 65000 | Redundant koppling mot WAN |
| **L3-SW** | Core Switch (Arista) | - | Gateway för server-nät |
| **PE-A/B** | Provider Edge (ISP) | 65001 / 65002 | Levererar WAN till Branch |
| **CE-A/B** | Customer Edge (Cisco) | 65000 | Router på filial |

### Adressplan & VLAN
* **DC Management (VLAN 20):** `10.0.20.0/24` (DNS, DHCP, Puppet, NMS)
* **DC Services / DMZ (VLAN 10):** `10.0.10.0/24` (Webb-frontend, VIP)
* **Branch A LAN:** `10.1.30.0/24`
* **Branch B LAN:** `10.2.30.0/24`
* **Loopbacks:** `10.255.x.x`

## 3. Tjänster i Data Center

### Lastbalansering & Webb
En **HAProxy** (`10.0.10.10`) agerar lastbalanserare framför tre Apache webbservrar (`web1`, `web2`, `web3`).
* Inkommande trafik träffar VIP.
* Trafik fördelas via Round Robin till backend-servrarna på VLAN 20.

### Infrastrukturtjänster
* **DNS/DHCP (`10.0.20.53`):** Hanterar namnuppslag (Bind9) och IP-utdelning (ISC-DHCP) för servernätet.
* **Terminalserver (`10.0.20.30`):** SSH-bastion och applikationsserver för upp till 20 samtidiga användare.
* **Gemensam Lagring:** NFS-share hostat på PuppetDB, monterat på Terminalservern.
* **Övervakning:** LibreNMS (`10.0.20.60`) övervakar SNMP-trafik från routrar och servrar.

## 4. Automation & Provisionering

### Puppet-miljö
Vi använder en Master/Agent-arkitektur för konfigurationshantering.
* **Puppet1 (`10.0.20.40`):** Primary Master & CA (Certificate Authority).
* **Puppet2 (`10.0.20.41`):** Secondary Master (Compile only).
* **PuppetDB (`10.0.20.42`):** Lagrar rapporter och fakta.

### Deployment-flöde
1.  **PXE Boot:** Nya servrar startar via nätverket (PXE) mot `pxe-srv` (`10.0.20.50`).
2.  **OS Install:** Debian installeras automatiskt via Preseed (`debian-12.cfg`).
3.  **Puppet Agent:** Installeras vid första boot och begär certifikat.
4.  **Konfiguration:** Puppet Mastern tilldelar roller och profiler (t.ex. webbserver, ssh-config) baserat på nodnamn.

## 5. Säkerhet
* **Segmentering:** Trafik mellan Management och User-nät är begränsad.
* **BGP-säkerhet:** Prefix-filter används för att endast annonsera våra egna nät (`10.0.0.0/8`).
* **Åtkomst:** SSH tillåts endast från Management-subnätet till känsliga servrar.
