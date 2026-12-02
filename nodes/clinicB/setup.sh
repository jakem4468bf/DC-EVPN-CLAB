#!/bin/sh
. /base.sh
ip addr add 10.2.0.1/32 dev lo
ip addr add 172.16.20.2/30 dev eth1
ip link set eth1 up
ip route add default via 172.16.20.1
mkdir -p /etc/wireguard
( umask 077; wg genkey > /etc/wireguard/private.key )
wg pubkey < /etc/wireguard/private.key > /etc/wireguard/public.key
ip link add br10 type bridge
ip link add vxlan10010 type vxlan id 10010 dstport 4789 local 10.2.0.1 nolearning
ip link set vxlan10010 master br10
ip link set eth2 master br10
ip link set br10 up
ip link set vxlan10010 up
ip link set eth2 up
