# För att ansluta till respektive router/switch från t ex puppet-server (med debian)
# kan man stöta på problem med key-exchange method.
# Använd då följande kommando för att tillåta äldre nycklar som stöds av Cisco.

ssh -oKexAlgorithms=+diffie-hellman-group14-sha1 -oHostKeyAlgorithms=+ssh-rsa >användarnamn<@>ip-adress<

# lägg till i /etc/ssh/ssh_config som en permanent lösning till alla enheter
Host *
    KexAlgorithms +diffie-hellman-group14-sha1,diffie-hellman-group-exchange-sha1
    HostKeyAlgorithms +ssh-rsa
    PubkeyAcceptedAlgorithms +ssh-rsa

