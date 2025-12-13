# Multi-site-automation

Projekt inom kursen *Routing och Switching Avancerad*.

Syftet är att designa, implementera och automatisera en multi-site-topologi (Enterprise AS 65000) med redundans, VRF-segmentering och centraliserad serverhantering via Puppet. Topologin körs i GNS3 och består av routrar (Cisco/Arista), switchar och Linux-servrar.

## 👥 Gruppmedlemmar
Elin, Martin, Jacke, Rafael

---

## 📂 Struktur på Repot

Här är en guide till var ni hittar specifik information i repot:

* **`docs/`** – Projektets huvudarkiv för dokumentation.
    * [`architecture.md`](docs/architecture.md): Detaljerad design, IP-plan, BGP-policy och tjänstebeskrivning.
    * [`manual_install_notes.md`](docs/manual_install_notes.md): **Viktig!** Innehåller exakta steg-för-steg-kommandon för att sätta upp servrarna (DNS, HAProxy, Puppet Master, PXE).
    * `verification-*.txt`: output-loggar som bevisar fungerande routing och BGP-sessioner.
* **`configs/`** – "Golden Configuration" för nätverksenheter.
    * `dc/`, `branch-a/`, `branch-b/`: Konfigurationsfiler för routrar och switchar.
    * Här finns även backup-konfigurationer för HAProxy och SNMP-inställningar.
* **`puppet/`** – Infrastruktur-kod.
    * Innehåller Puppet-moduler (`profile` & `role`) för automatiskt utrullning av webbservrar och klienter.
* **`runbooks/`** – Driftinstruktioner.
    * Guider för incidenthantering och deployment-flöden.
* **`diagrams/`** – Topologikartor och ritningar.

---

## 🚀 Deployment Guide (Reproducera miljön)

Följ denna ordning för att sätta upp miljön från scratch i GNS3.

### 1. Nätverksinfrastruktur (Layer 1-3)
Ladda in konfigurationerna från mappen `configs/` på respektive enhet.

![Topologi](diagrams/topology.png)

1.  **Topologi:** Koppla upp enligt diagram i `diagrams/` (se bild ovan).
2.  **Branch A & B:**
    * Applicera config på `CE-A` och `CE-B`.
    * Verifiera att eBGP etableras mot internetleverantören (PE).
3.  **Datacenter (DC):**
    * Applicera config på `CE-DC1`, `CE-DC2` och `L3-SW`.
    * Verifiera redundans (VRRP på VLAN 20 mot L3-SW).

**Verifiering:** Se förväntat resultat i `docs/verification-CE-A.txt`.

### 2. Infrastrukturtjänster (Bas)
Innan automationen kan köras måste kärntjänsterna i DC installeras manuellt.
👉 **Se [`docs/manual_install_notes.md`](docs/manual_install_notes.md) för exakta kommandon.**

1.  **DNS & DHCP (`nameserver-dhcp`):** Krävs för nätverkskommunikation och PXE.
2.  **Puppet Master (`puppet1`):** Sätt upp CA och autosignering.
3.  **PXE-Server (`pxe-srv`):** Konfigurera TFTP och iPXE-miljön.
4.  **Terminalserver & NFS:** Sätt upp delad lagring och SSH-bastion.

### 3. Automation & Provisionering (Puppet)
När Puppet Mastern är aktiv:

1.  Pusha koden från mappen `puppet/` till masterns produktions-miljö.
2.  Starta de tomma noderna (`web1`, `web2`, `web3` samt klienter i Branch A/B).
3.  **Resultat:** Noderna bootar via nätverket (PXE), installerar OS automatiskt (Preseed) och hämtar sin konfiguration (Apache, användare, etc.) från Puppet.

---

## 🔐 Inloggningsuppgifter (Lab-miljö)

| Enhet/Tjänst | Användare | Lösenord |
| :--- | :--- | :--- |
| **Nätverksenheter** | `netadmin` | `LabL0sen!` |
| **Linux (Root)** | `root` | *(Se lab-instruktion)* |
| **HAProxy Stats** | `admin` | `password123` |
| **Vanlig Användare** | `user1` | *(Inget lösenord)* |

---

## ✅ Status vid inlämning
* **Routing:** Full BGP-reachability mellan alla sajter.
* **Redundans:** DC klarar bortfall av en router (CE) utan avbrott.
* **Tjänster:** Lastbalanserad webb och centraliserad inloggning fungerar.
