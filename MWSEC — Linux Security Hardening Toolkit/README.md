# MWSEC — Linux Security Hardening Toolkit
Profil: RHEL 8/9/10, serwer, systemd. Wersja eksperymentalna.

Rozpakuj w katalogu dostępnym do zapisu wyłącznie dla zaufanego administratora. Przetestuj na VM ze snapshotem. Uruchom `sudo bash mwsec.sh` lub `sudo bash mwsec01.sh --audit`. Audyt tworzy katalog /var/lib/mwsec, ale nie zmienia konfiguracji usług. Moduł 01 może odświeżyć metadane DNF. Raport: `sudo bash mwsec12.sh --audit > raport.txt 2>&1` (chroń raport przed dostępem osób trzecich).

| Moduł | Działanie |
|---|---|
| 01 | Audyt systemu, SELinux, aktualizacji |
| 02 | Audyt usług; --apply NAZWA wyłącza jedną usługę, nie maskuje jej |
| 03 | SSH: blokada logowania root, MaxAuthTries, X11; zapewnij alternatywny dostęp i sprawdź konfigurację Match |
| 04 | sysctl: ASLR, dmesg, ochrona dowiązań |
| 05 | pwquality: długość 14, trzy klasy; wymaga aktywnego pam_pwquality, nie zmienia authselect |
| 06 | Audyt montowań i uprawnień |
| 07 | firewalld: --apply STREFA USŁUGA usuwa jawnie wybraną usługę; sprawdź dostęp administracyjny |
| 08 | Auditd: monitoring zmian plików tożsamości |
| 09 | Audyt SUID/SGID na głównym systemie plików; inne montowania sprawdź osobno |
| 10 | AIDE: sprawdzenie istniejącej bazy; inicjalizację wykonaj osobno na zaufanym systemie |
| 11 | Blokada ładowania modułów FireWire; nie obejmuje wbudowanych modułów, wymaga sprawdzenia initramfs |
| 12 | Raport zbiorczy na stdout; komunikaty o błędach modułów nie oznaczają pełnej oceny zgodności |

Moduły 03,04,05,08,11 obsługują --rollback konfiguracji plikowej (pierwsza kopia w /var/lib/mwsec). Rollback sysctl wymaga restartu i weryfikacji wartości. Moduły 02 i 07 wymagają ręcznego przywrócenia pierwotnego stanu. Zapisz go przed zmianami. Nie wyłączaj RPCBind przy zależnościach NFS/RPC ani Postfix przy wymaganych powiadomieniach. Nie uruchamiaj równolegle zmian. Pakiety wymagane zależnie od modułu: openssh-server, libpwquality, authselect, firewalld, audit, aide, iproute, kmod. Nie są instalowane automatycznie.

Nie jest to certyfikowany profil CIS/STIG. Testy ograniczone do bash -n; brak testów na RHEL i ShellCheck. Brak centralnego logowania — przekieruj stdout i stderr do chronionego pliku. Sprawdź efektywne ustawienia po każdej zmianie; lokalne polityki mogą je nadpisywać. Nie wdrażaj bez testów i kopii zapasowej.
