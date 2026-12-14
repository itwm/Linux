#!/bin/bash
# Hardening sysctl dla RHEL 9
# Plik trafia do /etc/sysctl.d/99-hardening.conf. Prefiks 99- jest wazny:
# pliki sa ladowane alfabetycznie, wiec ten musi byc ostatni, inaczej
# domyslne pliki RHEL (10-default-yama-scope.conf, 50-default.conf)
# nadpisza ustawienia.

set -euo pipefail

CONF="/etc/sysctl.d/99-hardening.conf"

# Skrypt zapisuje do /etc, wiec wymaga uprawnien roota
if [[ $EUID -ne 0 ]]; then
    echo "Uruchom jako root (lub przez sudo)." >&2
    exit 1
fi

# Heredoc z cudzyslowem ('EOF') zapisuje tresc doslownie, bez rozwijania zmiennych.
# Kazdy parametr wystepuje tylko raz, zeby uniknac sprzecznych wartosci.
cat > "$CONF" <<'EOF'
# ===================== KERNEL =====================

# Ukrywa adresy wskaznikow jadra (np. w /proc/kallsyms) takze przed rootem.
# Utrudnia exploitom ustalenie lokalizacji struktur w pamieci jadra.
kernel.kptr_restrict = 2

# Tylko uzytkownik z CAP_SYSLOG (root) moze czytac bufor dmesg.
# Zapobiega wyciekowi informacji o jadrze i sprzecie do zwyklych uzytkownikow.
kernel.dmesg_restrict = 1

# Wylacza Magic SysRq (skroty klawiszowe do operacji awaryjnych jadra).
# Domyslnie RHEL ma 16 (tylko sync). 0 = calkowicie wylaczone.
kernel.sysrq = 0

# Yama ptrace: 2 = ptrace tylko dla procesow z CAP_SYS_PTRACE (admin-only).
# Blokuje strace/gdb dla zwyklych uzytkownikow. Jesli to przeszkadza
# w debugowaniu, zmien na 1 (tylko proces potomny/rodzic).
kernel.yama.ptrace_scope = 2

# Pelna losowosc ukladu przestrzeni adresowej (ASLR: stos, mmap, heap).
# 2 to domyslna wartosc w RHEL 9, wpis zostawiony dla jawnosci.
kernel.randomize_va_space = 2

# ===================== IPv4 =====================

# Wylacza przekazywanie pakietow miedzy interfejsami (maszyna nie jest routerem).
# UWAGA: ustaw 1, jesli host to router, VPN, host Podman/Docker lub libvirt/KVM.
net.ipv4.ip_forward = 0

# Nie wysyla komunikatow ICMP redirect (host nie podpowiada innym tras).
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0

# Odrzuca pakiety z source routing (nadawca narzuca trase), uzywane do spoofingu.
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0

# Ignoruje przychodzace ICMP redirect (ochrona przed manipulacja tablica routingu).
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0

# Ignoruje takze redirecty "bezpieczne" (od bramy z listy domyslnych bram).
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0

# Loguje pakiety z niemozliwymi adresami zrodlowymi (martians) do dziennika jadra.
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1

# Reverse Path Filter w trybie strict: odrzuca pakiet, jesli odpowiedz do jego
# nadawcy nie wyszlaby tym samym interfejsem (ochrona przed IP spoofingiem).
# UWAGA: RHEL domyslnie uzywa 2 (loose). Strict moze zepsuc routing asymetryczny
# i konfiguracje z wieloma interfejsami. W razie problemow ustaw 2.
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1

# Nie odpowiada na ping wyslany na adres broadcast (ochrona przed atakiem Smurf).
net.ipv4.icmp_echo_ignore_broadcasts = 1

# Ignoruje bledne odpowiedzi ICMP (zalewanie logow falszywymi komunikatami).
net.ipv4.icmp_ignore_bogus_error_responses = 1

# SYN cookies: ochrona przed SYN flood, gdy kolejka polaczen sie przepelni.
net.ipv4.tcp_syncookies = 1

# ===================== IPv6 =====================

# Ignoruje ICMPv6 redirect.
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0

# Odrzuca pakiety IPv6 z routing header (source routing).
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0

# Celowo POMINIETE (patrz uwagi):
#  - net.ipv4.tcp_max_syn_backlog = 128 : obnizalby wartosc domyslna i oslabial
#    odpornosc na SYN flood.
#  - net.ipv4.tcp_timestamps = 0 : wylacza PAWS, moze pogarszac wydajnosc na
#    szybkich laczach, a zysk bezpieczenstwa jest niewielki.
EOF

# Standardowe uprawnienia pliku konfiguracyjnego: odczyt dla wszystkich, zapis tylko root
chmod 644 "$CONF"

# Przywraca kontekst SELinux zgodny z polityka (dobra praktyka na RHEL)
restorecon "$CONF" 2>/dev/null || true

# Laduje WSZYSTKIE pliki sysctl (/etc/sysctl.d, /usr/lib/sysctl.d, /etc/sysctl.conf)
# we wlasciwej kolejnosci. Samo `sysctl -p` czytaloby tylko /etc/sysctl.conf.
sysctl --system

# Weryfikacja: wartosci, ktore najczesciej byly nadpisywane przez domyslne pliki RHEL
echo
echo "== Weryfikacja kluczowych parametrow =="
sysctl kernel.yama.ptrace_scope kernel.sysrq \
       net.ipv4.conf.all.rp_filter net.ipv4.conf.default.rp_filter \
       net.ipv4.ip_forward
