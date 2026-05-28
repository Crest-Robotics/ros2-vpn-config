#!/bin/bash
# Source this script to configure ROS2 Fast DDS for VPN use:
#   source ~/repos/ros2-vpn-config/setup.sh

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "This script must be sourced, not executed:"
    echo "  source ${BASH_SOURCE[0]}"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XML_FILE="$SCRIPT_DIR/fastdds_unicast.xml"

if grep -q "PEER_VPN_IP" "$XML_FILE"; then
    echo "Warning: fastdds_unicast.xml still contains placeholder PEER_VPN_IP — edit it before use."
    return 1
fi

export FASTRTPS_DEFAULT_PROFILES_FILE="$XML_FILE"
export ROS_DOMAIN_ID=0

echo "ROS2 VPN config active:"
echo "  FASTRTPS_DEFAULT_PROFILES_FILE=$FASTRTPS_DEFAULT_PROFILES_FILE"
echo "  ROS_DOMAIN_ID=$ROS_DOMAIN_ID"
