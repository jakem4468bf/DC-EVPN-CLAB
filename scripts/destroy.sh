#!/bin/bash
cd "$(dirname "$0")/.."
sudo containerlab destroy -t topo.clab.yml --cleanup
