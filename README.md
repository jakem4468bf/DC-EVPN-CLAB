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
output, ping results and packet captures under run-dumps/.

## Images

| Nodes | Image |
| --- | --- |
| spines, leaves, border1, dc-vpn, clinics, WAN routers | Custom image from quay.io/frrouting/frr:10.6.1 (Dockerfile.frr) |
| hosts | Alpine 3.22 (Dockerfile.host) |

## Design

| Layer | Choice |
| --- | --- |
| Fabric underlay | eBGP unnumbered. Spines share ASN 65100. One ASN per leaf |
| WAN | R-DC, R-A, R-B run eBGP and carry only edge /30 networks |
| VPN | WireGuard from each clinic to dc-vpn, plus a direct clinic to clinic tunnel. Keys generate at deploy and never enter the repo |
| Overlay | BGP EVPN, VXLAN VNI 10010, VLAN-less bridge br10, route target 65000:10010 |
| EVPN peering | Clinics peer with border1 and with each other over multihop eBGP between loopbacks |

Addressing and ASNs match the GNS3 repo. See docs/architecture.md.

## Layout

    topo.clab.yml   topology
    nodes/          per-node frr.conf and setup.sh
    common/         shared daemons file and base setup
    scripts/        deploy, verify, evidence, destroy
    docs/           architecture, failure tests, troubleshooting, roadmap
    evidence/       output from real runs

## Related

GNS3 version with Cumulus VX and Cisco 7200: GNS3 version with Cumulus VX and Cisco 7200: [link to the dc-evpn-lab repo](https://github.com/jakem4468bf/DC-EVPN).
