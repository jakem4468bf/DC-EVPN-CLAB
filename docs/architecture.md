# Architecture

Same design as the GNS3 version. This page lists what is specific to the container build.

## Layers

1. WAN: R-DC, R-A and R-B run eBGP and advertise only their edge /30 networks. They hold no overlay routes.
2. VPN: dc-vpn sits between border1 and R-DC. Each clinic builds one WireGuard tunnel to it.
3. Routing in the tunnels: dc-vpn peers eBGP with border1 and both clinics. A prefix list on each side
   accepts only 10.0.0.0/8 from the tunnel. This stops recursive routing of the tunnel endpoints.
4. Overlay: BGP EVPN and VXLAN VNI 10010. Clinics peer with border1 loopback 10.0.0.3 and with each other loopback to loopback over multihop eBGP.
5. Direct clinic tunnel: eBGP over wg-direct carries only the peer clinic loopback. Prefix lists block transit routes in both directions.

## Traffic

- Clinic to data center: VXLAN inside WireGuard to dc-vpn, then plain VXLAN through border1 and a spine.
- Clinic to clinic: direct WireGuard tunnel (wg-direct, 10.99.3.0/30, UDP 51830). dc-vpn is skipped.
  If the direct tunnel fails, traffic falls back to the path through dc-vpn.
- A capture on the R-DC to R-A link shows WireGuard only. A capture on the border1 to dc-vpn link shows VXLAN.

## Tenant routing

Subnets: 192.168.10.0/24 on VNI 10010 (stretched to the clinics) and 192.168.20.0/24 on VNI 10020 (data center, database).
Both belong to VRF TENANT1, which uses L3VNI 50001 and route target 65000:50001.

- Symmetric IRB: the ingress VTEP routes into the L3VNI. The egress VTEP routes out of it. Each VTEP needs the VRF and the L3VNI, not every L2VNI.
- Anycast gateway: every VTEP holds the same gateway IP and MAC on its bridge (br10, br20), so hosts keep one gateway everywhere.
- Host routes: EVPN type-2 routes install /32 routes in the VRF. Type-5 routes advertise the subnets so silent hosts stay reachable.
- Clinics join the VRF and L3VNI but not VNI 10020. They route to the database through the L3VNI.

## Container notes

- Containers share the host kernel. The host needs VXLAN, bridge, WireGuard and IPv6.
- common/base.sh enables IPv6, forwarding and loose reverse path filtering, and removes the management default route.
- Interface mapping: eth0 is management. Data links start at eth1, so Cumulus swpN maps to ethN.
- WireGuard keys generate inside each node at start. scripts/wg-up.sh exchanges public keys and builds the tunnels.
- The bridge br10 is a plain Linux bridge. It carries the host port and vxlan10010.

## MTU

WireGuard adds 60 bytes and VXLAN adds 50. Tunnel MTU is 1440, so client packets above about 1390 bytes fragment.

## Limits

border1 and dc-vpn are single points of failure for the data center. Clinic to clinic traffic survives their loss. WireGuard allowed IPs are open. BGP has no authentication. One VNI and no inter-subnet routing.
