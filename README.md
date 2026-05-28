# ROS2 VPN Config

Fast DDS configuration for ROS2 Humble across a WireGuard VPN, without affecting local multicast-based discovery.

## How it works

Fast DDS uses UDP multicast for peer discovery by default. Multicast does not traverse WireGuard tunnels, so remote peers are never discovered. This config adds the remote peer as an explicit unicast target via `initialPeersList` while leaving multicast intact — local nodes on the same machine or LAN continue working as normal.

## Prerequisites

- ROS2 Humble installed on both machines
- WireGuard VPN connected and both machines able to ping each other's VPN IP
- UDP reachable in both directions between the two VPN IPs (see [Verify UDP](#verify-udp))

## Setup

### 1. Copy `fastdds_unicast.xml` to both machines

```bash
cp fastdds_unicast.xml ~/fastdds_unicast.xml
```

Edit the file and replace `PEER_VPN_IP` with the WireGuard IP of the **other** machine:

- On your local machine: use the Jetson's VPN IP
- On the Jetson: use the local machine's VPN IP

### 2. Activate the config

Source the setup script in any terminal where you want VPN discovery active:

```bash
source ~/repos/ros2-vpn-config/setup.sh
```

To activate it automatically, add that line to `~/.bashrc`. `ROS_DOMAIN_ID` must match on both machines.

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
- If you have more than one remote peer, add additional `<locator>` entries inside `<initialPeersList>`.
- Default Fast DDS ports for domain 0 are in the UDP 7400–7650 range. If your firewall needs explicit rules, allow UDP on the WireGuard interface (`wg0`): `sudo ufw allow in on wg0`
