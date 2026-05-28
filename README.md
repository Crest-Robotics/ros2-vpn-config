# ROS2 VPN Config

Fast DDS configuration for ROS2 Humble across a WireGuard VPN, without affecting local multicast-based discovery.

## How it works

Fast DDS uses UDP multicast for peer discovery by default. Multicast does not traverse WireGuard tunnels, so remote peers are never discovered. This config adds remote peers as explicit unicast targets via `initialPeersList` while leaving multicast intact — local nodes on the same machine or LAN continue working as normal.

## Prerequisites

- ROS2 Humble installed on both machines
- WireGuard VPN connected and both machines able to ping each other's VPN IP
- UDP reachable in both directions between the two VPN IPs (see [Verify UDP](#verify-udp))

## Setup

### 1. Clone this repo on both machines

```bash
git clone <repo_url> ~/repos/ros2-vpn-config
```

### 2. Set `ROS_VPN_PEERS` and source the setup script

```bash
export ROS_VPN_PEERS="10.0.0.2"             # single peer
export ROS_VPN_PEERS="10.0.0.2 10.0.0.3"   # multiple peers
source ~/repos/ros2-vpn-config/setup.sh
```

Each machine lists the VPN IPs of its remote peers (not itself).

To activate automatically, add both lines to `~/.bashrc`. `ROS_DOMAIN_ID` must match on all machines.

The script generates a config file at `/tmp/fastdds_unicast_<user>.xml` and exports `FASTRTPS_DEFAULT_PROFILES_FILE` pointing to it.

### 3. Verify

On the Jetson:

```bash
ros2 topic pub /test std_msgs/msg/String "data: hello"
```

On your local machine:

```bash
ros2 topic echo /test
```

## Verify UDP

Before configuring Fast DDS, confirm UDP is flowing in both directions.

**On the receiver:**

```bash
nc -u -l 7401
```

**On the sender:**

```bash
echo "hello" | nc -u -w1 <receiver_vpn_ip> 7401
```

The text should appear in the receiver's terminal. Test in both directions.

## Notes

- This config does **not** disable multicast, so local ROS workflows are unaffected.
- Default Fast DDS ports for domain 0 are in the UDP 7400–7650 range. If your firewall needs explicit rules, allow UDP on the WireGuard interface (`wg0`): `sudo ufw allow in on wg0`
