#!/bin/sh
. /base.sh
ip addr add 10.0.0.4/32 dev lo
ip addr add 172.16.0.1/30 dev eth1
ip addr add 10.255.0.2/30 dev eth2
ip link set eth1 up
ip link set eth2 up
ip route add default via 172.16.0.2
mkdir -p /etc/wireguard
( umask 077; wg genkey > /etc/wireguard/private.key )
wg pubkey < /etc/wireguard/private.key > /etc/wireguard/public.key
