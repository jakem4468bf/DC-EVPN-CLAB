#!/bin/sh
. /base.sh
ip addr add 10.0.0.2/32 dev lo
ip link add TENANT1 type vrf table 1001
ip link set TENANT1 up
ip link add br10 type bridge
ip link set br10 address 02:00:5e:00:01:10
ip link set br10 master TENANT1
ip link add vxlan10010 type vxlan id 10010 dstport 4789 local 10.0.0.2 nolearning
ip link set vxlan10010 master br10
ip link set eth3 master br10
ip addr add 192.168.10.1/24 dev br10
ip link add br20 type bridge
ip link set br20 address 02:00:5e:00:01:20
ip link set br20 master TENANT1
ip link add vxlan10020 type vxlan id 10020 dstport 4789 local 10.0.0.2 nolearning
ip link set vxlan10020 master br20
ip addr add 192.168.20.1/24 dev br20
ip link add br50001 type bridge
ip link set br50001 master TENANT1
ip link add vxlan50001 type vxlan id 50001 dstport 4789 local 10.0.0.2 nolearning
ip link set vxlan50001 master br50001
ip link set eth4 master br20
ip link set eth4 up
ip link set eth3 up
ip link set br10 up
ip link set br20 up
ip link set br50001 up
ip link set vxlan10010 up
ip link set vxlan10020 up
ip link set vxlan50001 up
