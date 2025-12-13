# Multi-site-automation

Projekt inom kursen *Routing och Switching Avancerad*.

Syftet är att designa, implementera och automatisera en multi-site-topologi med redundans, VRF-segmentering och centraliserad serverhantering via Puppet. Topologin körs i GNS3 och består av routrar (Cisco/Arista), switchar och Linux-servrar.

## 👥 Gruppmedlemmar
Elin, Martin, Jacke, Rafael

---

## 📂 Struktur på Repot

Här är en guide till var ni hittar specifik information i repot:

* **`docs/`** – Projektets huvudarkiv för dokumentation.
    * [`architecture.md`](docs/architecture.md): Detaljerad design, IP-plan, BGP-policy och tjänstebeskrivning.
    * [`manual_install_notes.md`](docs/manual_install_notes.md): Innehåller exakta steg-för-steg-kommandon för att sätta upp servrarna.
    * `verification-*.txt`: Output-loggar som bevisar fungerande routing.
* **`configs/`** – Konfigurationsfiler för nätverksenheter.
    * `dc/`, `branch-a/`, `branch-b/`: Konfigurationsfiler för routrar och switchar.
    * `dc/librenms-traps.txt`: Konfiguration för SNMPv3 och Traps.
* **`puppet/`** – Infrastruktur-kod.
    * Innehåller Puppet-moduler (`profile` & `role`) för automatisk utrullning av klienter.
* **`runbooks/`** – Driftinstruktioner.
    * Guider för incidenthantering och deployment-flöden.
* **`diagrams/`** – Topologi.

---

## 🚀 Deployment Guide  

Följ denna ordning för att sätta upp miljön i GNS3.

### 1. Nätverksinfrastruktur  
Ladda in konfigurationerna från mappen `configs/` på respektive enhet.

![Topologi](diagrams/topology.png)

1.  **Topologi:** Koppla upp enligt diagram i `diagrams/` (se bild ovan).
2.  **Branch A & B:**
    * Applicera config på `CE-A` och `CE-B`.
3.  **Datacenter (DC):**
    * Applicera config på `CE-DC1`, `CE-DC2` och `L3-SW`.

**Verifiering:** Se förväntat resultat i `docs/verification-CE-A.txt`.

### 2. Infrastrukturtjänster  
Innan automationen kan köras måste kärntjänsterna i DC installeras manuellt.
**Se [`docs/manual_install_notes.md`](docs/manual_install_notes.md) för exakta kommandon.**

1.  **DNS & DHCP (`nameserver-dhcp`):** Krävs för nätverkskommunikation och PXE.
2.  **Puppet Master (`puppet1`):** Sätt upp CA och autosignering.
3.  **PXE-Server (`pxe-srv`):** Konfigurera TFTP och iPXE-miljön.
4.  **Terminalserver & NFS:** Sätt upp delad lagring och SSH-bastion.
5.  **Övervakning (`LibreNMS`):** Sätt upp NMS (`10.0.20.60`) och importera SNMP-traps.

### 3. Automation & Provisionering (Puppet)
När Puppet Mastern är aktiv:

1.  Pusha koden från mappen `puppet/` till masterns produktions-miljö.
2.  **Resultat:** Noderna bootar via nätverket (PXE), installerar OS automatiskt (Preseed) och hämtar sin konfiguration från Puppet.

---

## 🔐 Inloggningsuppgifter  

| Enhet/Tjänst | Användare | Lösenord |
| :--- | :--- | :--- |
| **Nätverksenheter** | `netadmin` | `LabL0sen!` |
| **Linux (Root)** | `root` | *(Se lab-instruktion)* |
| **HAProxy Stats** | `admin` | `password123` |
| **SNMPv3 User** | `authPrivUser` | `authPassword` / `privPassword` |
| **LibreNMS GUI** | `librenms` | `password` |

---

## ✅ Status vid inlämning

* **Routing:** Full BGP-reachability mellan alla sajter (DC, Branch A, Branch B).
* **Redundans:** DC hanterar bortfall av en CE-router utan avbrott för klienterna.
* **Tjänster:** Lastbalanserad webb (HAProxy), DNS/DHCP och Terminalserver är i drift.
* **Automation:** PXE-boot och Puppet-provisionering fungerar för nya noder.
* **Mätbarhet:** Central övervakning via LibreNMS med SNMPv3 och Traps.
