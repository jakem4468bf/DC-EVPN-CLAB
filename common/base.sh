#!/bin/sh
sysctl -w net.ipv6.conf.all.disable_ipv6=0 >/dev/null
sysctl -w net.ipv6.conf.default.disable_ipv6=0 >/dev/null
for f in /proc/sys/net/ipv6/conf/*/disable_ipv6; do echo 0 > "$f"; done
sysctl -w net.ipv4.ip_forward=1 >/dev/null
for f in /proc/sys/net/ipv4/conf/*/rp_filter; do echo 0 > "$f"; done
ip route del default 2>/dev/null
true
