# Evidence

scripts/evidence.sh writes one folder per run: show output per node, ping results and three captures.

| Capture | Shows |
| --- | --- |
| wan-rdc-ra.pcap | WireGuard only on the WAN. No UDP 4789 |
| wan-ra-rb.pcap | WireGuard only (UDP 51830) between the clinics. No VXLAN |
| inside-border1-dcvpn.pcap | Plain VXLAN inside the data center |
