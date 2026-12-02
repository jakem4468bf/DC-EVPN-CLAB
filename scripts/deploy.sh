#!/bin/bash
set -e
cd "$(dirname "$0")/.."
docker build -q -t dc-evpn-clab/frr:10.6.1 -f Dockerfile.frr .
docker build -q -t dc-evpn-clab/host:1 -f Dockerfile.host .
sudo containerlab deploy -t topo.clab.yml --reconfigure
bash scripts/wg-up.sh
echo "Waiting 60s for convergence"
sleep 60
echo "Run: bash scripts/verify.sh"
