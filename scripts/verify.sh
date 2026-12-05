#!/bin/bash
L=clab-dc-evpn
PASS=0; FAIL=0
x() { docker exec $L-$1 "${@:2}" 2>&1; }
v() { x "$1" vtysh -c "$2"; }
ok()  { echo "PASS  $1"; PASS=$((PASS+1)); }
bad() { echo "FAIL  $1"; FAIL=$((FAIL+1)); }
has() { if echo "$2" | grep -Eq "$3"; then ok "$1"; else bad "$1"; fi; }
not() { if echo "$2" | grep -Eq "$3"; then bad "$1"; else ok "$1"; fi; }
bgp() {
  out=$(v "$1" "$2")
  has "$1: $2 has $3 neighbors" "$out" "Total number of neighbors $3"
  not "$1: $2 all established" "$out" "Active|Connect|Idle|OpenSent|OpenConfirm"
}
V4="show bgp ipv4 unicast summary"
EV="show bgp l2vpn evpn summary"

echo "== BGP =="
bgp spine1 "$V4" 3; bgp spine1 "$EV" 3
bgp spine2 "$V4" 3; bgp spine2 "$EV" 3
bgp leaf1 "$V4" 2;  bgp leaf1 "$EV" 2
bgp leaf2 "$V4" 2;  bgp leaf2 "$EV" 2
bgp border1 "$V4" 3; bgp border1 "$EV" 4
bgp dc-vpn "$V4" 3
bgp clinicA "$V4" 2; bgp clinicA "$EV" 2
bgp clinicB "$V4" 2; bgp clinicB "$EV" 2
bgp R-DC "$V4" 2; bgp R-A "$V4" 2; bgp R-B "$V4" 2

echo "== VPN =="
n=$(x dc-vpn wg show | grep -c "latest handshake")
[ "$n" = "2" ] && ok "dc-vpn: 2 WireGuard handshakes" || bad "dc-vpn: 2 WireGuard handshakes (found $n)"
for p in "clinicA 10.2.0.1" "clinicB 10.1.0.1"; do
  set -- $p
  c=$(x $1 wg show | grep -c "latest handshake")
  [ "$c" = "2" ] && ok "$1: 2 WireGuard handshakes" || bad "$1: 2 WireGuard handshakes (found $c)"
  has "$1: route to peer clinic uses direct tunnel" "$(x $1 ip route get $2)" "dev wg-direct"
done
not "R-DC: WAN holds no overlay routes" "$(x R-DC ip route)" "^10\."

echo "== EVPN =="
for n in leaf1 leaf2; do
  has "$n: VNI 10010 with 3 remote VTEPs" "$(v $n 'show evpn vni')" "10010 +L2 +vxlan10010 +[0-9]+ +[0-9]+ +3"
done
for n in clinicA clinicB; do
  has "$n: VNI 10010 with 3 remote VTEPs" "$(v $n 'show evpn vni')" "10010 +L2 +vxlan10010 +[0-9]+ +[0-9]+ +3"
done

echo "== Data plane =="
for p in "dc-host1 192.168.10.12" "dc-host1 192.168.10.21" "dc-host1 192.168.10.31" "client-a 192.168.10.31"; do
  set -- $p
  x $1 ping -c 2 -W 3 $2 >/dev/null
  has "$1 -> $2" "$(x $1 ping -c 3 -W 3 $2)" " 0% packet loss"
done

echo
echo "PASS=$PASS FAIL=$FAIL"
[ "$FAIL" = "0" ]
