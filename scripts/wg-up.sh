#!/bin/bash
set -e
L=clab-dc-evpn
PV=$(docker exec $L-dc-vpn cat /etc/wireguard/public.key)
PA=$(docker exec $L-clinicA cat /etc/wireguard/public.key)
PB=$(docker exec $L-clinicB cat /etc/wireguard/public.key)

docker exec $L-dc-vpn sh -c "
ip link del wg-clinicA 2>/dev/null; ip link del wg-clinicB 2>/dev/null
ip link add wg-clinicA type wireguard
wg set wg-clinicA private-key /etc/wireguard/private.key listen-port 51821 peer $PA allowed-ips 0.0.0.0/0 endpoint 172.16.10.2:51820 persistent-keepalive 25
ip addr add 10.99.1.1/30 dev wg-clinicA
ip link set wg-clinicA mtu 1440 up
ip link add wg-clinicB type wireguard
wg set wg-clinicB private-key /etc/wireguard/private.key listen-port 51822 peer $PB allowed-ips 0.0.0.0/0 endpoint 172.16.20.2:51820 persistent-keepalive 25
ip addr add 10.99.2.1/30 dev wg-clinicB
ip link set wg-clinicB mtu 1440 up"

docker exec $L-clinicA sh -c "
ip link del wg-dc 2>/dev/null
ip link add wg-dc type wireguard
wg set wg-dc private-key /etc/wireguard/private.key listen-port 51820 peer $PV allowed-ips 0.0.0.0/0 endpoint 172.16.0.1:51821 persistent-keepalive 25
ip addr add 10.99.1.2/30 dev wg-dc
ip link set wg-dc mtu 1440 up"

docker exec $L-clinicB sh -c "
ip link del wg-dc 2>/dev/null
ip link add wg-dc type wireguard
wg set wg-dc private-key /etc/wireguard/private.key listen-port 51820 peer $PV allowed-ips 0.0.0.0/0 endpoint 172.16.0.1:51822 persistent-keepalive 25
ip addr add 10.99.2.2/30 dev wg-dc
ip link set wg-dc mtu 1440 up"

docker exec $L-clinicA sh -c "
ip link del wg-direct 2>/dev/null
ip link add wg-direct type wireguard
wg set wg-direct private-key /etc/wireguard/private.key listen-port 51830 peer $PB allowed-ips 0.0.0.0/0 endpoint 172.16.20.2:51830 persistent-keepalive 25
ip addr add 10.99.3.1/30 dev wg-direct
ip link set wg-direct mtu 1440 up"

docker exec $L-clinicB sh -c "
ip link del wg-direct 2>/dev/null
ip link add wg-direct type wireguard
wg set wg-direct private-key /etc/wireguard/private.key listen-port 51830 peer $PA allowed-ips 0.0.0.0/0 endpoint 172.16.10.2:51830 persistent-keepalive 25
ip addr add 10.99.3.2/30 dev wg-direct
ip link set wg-direct mtu 1440 up"
echo "WireGuard tunnels up"
