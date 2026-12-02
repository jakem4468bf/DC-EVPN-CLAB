#!/bin/sh
. /base.sh
ip addr add 10.0.0.1/32 dev lo
ip link add br10 type bridge
ip link add vxlan10010 type vxlan id 10010 dstport 4789 local 10.0.0.1 nolearning
ip link set vxlan10010 master br10
ip link set eth3 master br10
ip link set br10 up
ip link set vxlan10010 up
ip link set eth3 up
