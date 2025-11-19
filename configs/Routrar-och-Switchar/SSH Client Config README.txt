# SSH Client Config
Placera följande i ~/.ssh/config för att enkelt ansluta till routrar/switchar i labben.

Sedan kan du köra:
   ssh pe-dc1
   ssh ce-dc1
   ssh l3-sw

# Lägg detta i ~/.ssh/config på er laptop
Host pe-dc1
  HostName 192.168.122.58
  User netadmin
  KexAlgorithms +diffie-hellman-group14-sha1
  HostKeyAlgorithms +ssh-rsa

Host ce-dc1
  HostName 10.0.20.1
  User netadmin

Host l3-sw
  HostName 10.0.30.1
  User netadmin

# Anslut först från din host till PE-DC1. Därifrån kan du sedan anluta var du vill internt så länge routing finns
# T ex 
ssh -l netadmin 10.254.1.1     # till CE-DC1
ssh -l netadmin 10.0.20.254    # till L3-SW (exempel-IP)
ssh -l >användarnamn< 10.0.30.10        # till puppet-srv (Linux-användare)
# osv... 
