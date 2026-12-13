#!/bin/bash
cd "$(dirname "$0")/.."
L=clab-dc-evpn
D=evidence/run-$(date +%Y%m%d-%H%M)
mkdir -p $D/captures $D/nodes
sv() { docker exec $L-$1 vtysh -c "$2"; }

docker exec -d $L-R-DC sh -c "timeout 25 tcpdump -i eth2 -nn -w /tmp/wan-rdc-ra.pcap"
docker exec -d $L-R-A sh -c "timeout 25 tcpdump -i eth2 -nn -w /tmp/wan-ra-rb.pcap"
docker exec -d $L-border1 sh -c "timeout 25 tcpdump -i eth3 -nn -w /tmp/inside-border1-dcvpn.pcap"
sleep 2
docker exec $L-client-a ping -c 8 192.168.10.11 > $D/ping-client-a-to-dc-host1.txt
docker exec $L-client-a ping -c 8 192.168.10.31 > $D/ping-client-a-to-client-b.txt
docker exec $L-client-a ping -c 8 192.168.20.10 > $D/ping-client-a-to-db.txt
docker exec -e PGPASSWORD=lab $L-client-a psql -h 192.168.20.10 -U postgres -c "select * from appointments" > $D/db-query-from-client-a.txt 2>&1
sleep 20
docker cp $L-R-DC:/tmp/wan-rdc-ra.pcap $D/captures/
docker cp $L-R-A:/tmp/wan-ra-rb.pcap $D/captures/
docker cp $L-border1:/tmp/inside-border1-dcvpn.pcap $D/captures/

for n in spine1 spine2 leaf1 leaf2 border1 dc-vpn clinicA clinicB R-DC R-A R-B; do
  {
    echo "### show bgp summary";        sv $n "show bgp summary"
    echo "### show ip route";           sv $n "show ip route"
    echo "### show running-config";     sv $n "show running-config"
  } > $D/nodes/$n.txt 2>&1
done
for n in spine1 spine2 leaf1 leaf2 border1 clinicA clinicB; do
  { echo "### show bgp l2vpn evpn summary"; sv $n "show bgp l2vpn evpn summary"; } >> $D/nodes/$n.txt 2>&1
done
for n in leaf1 leaf2 clinicA clinicB; do
  {
    echo "### show evpn vni";                          sv $n "show evpn vni"
    echo "### show evpn mac vni 10010";                sv $n "show evpn mac vni 10010"
    echo "### show bgp l2vpn evpn route type macip";   sv $n "show bgp l2vpn evpn route type macip"
    echo "### show ip route vrf TENANT1";                sv $n "show ip route vrf TENANT1"
    echo "### show bgp l2vpn evpn route type prefix";     sv $n "show bgp l2vpn evpn route type prefix"
    echo "### bridge fdb (vxlan10010)";                docker exec $L-$n sh -c "bridge fdb show | grep vxlan10010"
  } >> $D/nodes/$n.txt 2>&1
done
for n in dc-vpn clinicA clinicB; do
  { echo "### wg show"; docker exec $L-$n wg show; } >> $D/nodes/$n.txt 2>&1
done
echo "Saved to $D"
