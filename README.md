# Data Center EVPN-VXLAN Lab with Encrypted Remote Sites (containerlab)

Portable version of the GNS3 lab. One command deploys a leaf-spine fabric, a VPN gateway, two remote
clinics and a routed WAN. EVPN-VXLAN stretches one Layer 2 segment across WireGuard tunnels.

All nodes run open images. No vendor image downloads are needed.

## Topology

```mermaid
graph TB
  spine1 --- leaf1
  spine1 --- leaf2
  spine1 --- border1
  spine2 --- leaf1
  spine2 --- leaf2
  spine2 --- border1
  leaf1 --- dchost1[dc-host1]
  leaf2 --- dchost2[dc-host2]
  leaf2 --- db[db]
  border1 --- dcvpn[dc-vpn]
  dcvpn --- RDC[R-DC]
  RDC --- RA[R-A]
  RDC --- RB[R-B]
  RA --- RB
  RA --- clinicA
  RB --- clinicB
  clinicA --- clienta[client-a]
  clinicB --- clientb[client-b]
  clinicA -. WireGuard .- dcvpn
  clinicB -. WireGuard .- dcvpn
  clinicA -. WireGuard direct .- clinicB
```

## Run it

Requirements: Linux or WSL2 with Docker Engine and containerlab. See docs/wsl-setup.md.

    bash scripts/deploy.sh
    bash scripts/verify.sh
    bash scripts/evidence.sh
    bash scripts/destroy.sh

verify.sh prints PASS or FAIL per check and exits non-zero on any failure. evidence.sh saves show
output, ping results and packet captures under evidence/.

## Images

| Nodes | Image |
| --- | --- |
| spines, leaves, border1, dc-vpn, clinics, WAN routers | Custom image from quay.io/frrouting/frr:10.6.1 (Dockerfile.frr) |
| hosts | Alpine 3.22 with the PostgreSQL client (Dockerfile.host) |
| db | postgres:16-alpine |

## Design

| Layer | Choice |
| --- | --- |
| Fabric underlay | eBGP unnumbered. Spines share ASN 65100. One ASN per leaf |
| WAN | R-DC, R-A, R-B run eBGP and carry only edge /30 networks |
| VPN | WireGuard from each clinic to dc-vpn, plus a direct clinic to clinic tunnel. Keys generate at deploy and never enter the repo |
| Overlay | BGP EVPN, VXLAN VNI 10010 (clinic and data center hosts) and 10020 (database), route targets 65000:VNI |
| Tenant routing | VRF TENANT1, L3VNI 50001, symmetric IRB and an anycast gateway on every VTEP. Gateways 192.168.10.1 and 192.168.20.1 |
| EVPN peering | Clinics peer with border1 and with each other over multihop eBGP between loopbacks |

Addressing and ASNs match the GNS3 repo. See docs/architecture.md.

## Database demo

A PostgreSQL server (db, 192.168.20.10) sits behind leaf2 in the data center subnet. Clinic hosts sit in
192.168.10.0/24 and reach it by routing through VRF TENANT1:

    docker exec -e PGPASSWORD=lab clab-dc-evpn-client-a psql -h 192.168.20.10 -U postgres -c "select * from appointments"

The query travels clinicA, WireGuard, dc-vpn, border1, a spine and leaf2, inside VXLAN L3VNI 50001.

## Layout

    topo.clab.yml   topology
    nodes/          per-node frr.conf and setup.sh
    common/         shared daemons file and base setup
    scripts/        deploy, verify, evidence, destroy
    docs/           architecture, failure tests, troubleshooting, roadmap
    evidence/       output from real runs

## Related

GNS3 version with Cumulus VX and Cisco 7200: link to the dc-evpn-lab repo.
