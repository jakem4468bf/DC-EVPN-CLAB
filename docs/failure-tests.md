# Failure tests

Run `bash scripts/verify.sh` before each test and again after restoring.

| Test | Trigger | Restore |
| --- | --- | --- |
| WAN link loss | `docker exec clab-dc-evpn-R-A ip link set eth1 down` | `... ip link set eth1 up` |
| Spine loss | `docker stop clab-dc-evpn-spine1` | `docker start clab-dc-evpn-spine1` |
| Tunnel loss | `docker exec clab-dc-evpn-dc-vpn ip link set wg-clinicA down` | `... ip link set wg-clinicA up` |
| Border loss | `docker exec clab-dc-evpn-border1 ip link set eth3 down` | `... ip link set eth3 up` |
| Direct tunnel loss | `docker exec clab-dc-evpn-clinicA ip link set wg-direct down` | `... ip link set wg-direct up` |
| Gateway loss | `docker stop clab-dc-evpn-dc-vpn` | `bash scripts/deploy.sh` |

Record the result of each test below.

## Results

(paste output)

## Phase 2b checks

- Direct tunnel loss: client-a still reaches client-b after reconvergence, now through dc-vpn.
- Gateway loss: client-a still reaches client-b through the direct tunnel and the direct EVPN session.
  The data center hosts become unreachable.
