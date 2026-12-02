#!/bin/sh
. /base.sh
ip addr add 10.0.0.3/32 dev lo
ip addr add 10.255.0.1/30 dev eth3
ip link set eth3 up
