# WSL2 setup

Tested with Ubuntu on WSL2 (kernel 6.18), Docker Engine 27 inside Ubuntu and containerlab 0.83.0.

- Install Docker Engine inside Ubuntu. Do not use Docker Desktop for this lab.
- Keep the repo in the Linux home folder, not under /mnt/c.
- Cap WSL memory in C:\Users\<name>\.wslconfig:

      [wsl2]
      memory=8GB

Kernel checks (all must succeed):

    sudo ip link add vx-test type vxlan id 10010 dstport 4789 nolearning && sudo ip link del vx-test
    sudo ip link add br-test type bridge vlan_filtering 1 && sudo ip link del br-test
    sudo ip link add wg-test type wireguard && sudo ip link del wg-test
    sudo ip link add vrf-test type vrf table 1001 && sudo ip link del vrf-test
