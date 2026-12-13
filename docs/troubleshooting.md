# Troubleshooting

| Symptom | Check |
| --- | --- |
| Deploy fails with a bind error | Run from the repo root. Bind paths are relative to topo.clab.yml |
| Topology file errors | YAML needs its indentation. Copy files from the zip instead of pasting |
| BGP unnumbered stays down | `docker exec <node> ip -6 addr show dev eth1` must show an fe80 address |
| No WireGuard handshake | `docker exec clab-dc-evpn-dc-vpn wg show`. Rerun `bash scripts/wg-up.sh` |
| EVPN session down while IPv4 is up | Check the tunnel, then `show bgp l2vpn evpn summary` on border1 |
| VNI missing on a leaf | `docker exec <leaf> ip -d link show vxlan10010` |
| First ping fails | Normal. ARP and EVPN learning. Ping again |
| Verify fails right after deploy | Wait 60 seconds and rerun |
| L3VNI missing in show evpn vni | `docker exec <node> ip -d link show vxlan50001` and `ip link show TENANT1`. Redeploy if FRR started before the VRF existed |
| Cross-subnet ping fails | `docker exec <node> ip route show vrf TENANT1`. Look for the /24 and /32 routes with proto bgp |
| VRF creation fails | The kernel lacks VRF support. Run the VRF check in docs/wsl-setup.md |
