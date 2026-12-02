# Evidence

scripts/evidence.sh writes one folder per run: show output per node, ping results and three captures.

| Capture | Shows |
| --- | --- |
| wan-rdc-ra.pcap | WireGuard only on the WAN. No UDP 4789 |
| wan-ra-rb.pcap | No clinic to clinic traffic on the direct link |
| inside-border1-dcvpn.pcap | Plain VXLAN inside the data center |
