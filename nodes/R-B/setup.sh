#!/bin/sh
. /base.sh
ip addr add 172.16.2.2/30 dev eth1
ip addr add 172.16.3.2/30 dev eth2
ip addr add 172.16.20.1/30 dev eth3
ip link set eth1 up
ip link set eth2 up
ip link set eth3 up
