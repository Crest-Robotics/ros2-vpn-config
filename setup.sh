#!/bin/bash
# Source this script to configure ROS2 Fast DDS for VPN use:
#
#   export ROS_VPN_PEERS="10.0.0.2"               # single peer
#   export ROS_VPN_PEERS="10.0.0.2 10.0.0.3"      # multiple peers
#   source ~/repos/ros2-vpn-config/setup.sh

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "This script must be sourced, not executed:"
    echo "  source ${BASH_SOURCE[0]}"
    exit 1
fi

if [[ -z "$ROS_VPN_PEERS" ]]; then
    echo "Error: ROS_VPN_PEERS is not set. Example:"
    echo "  export ROS_VPN_PEERS=\"10.0.0.2\""
    return 1
fi

GENERATED_XML="/tmp/fastdds_unicast_${USER}.xml"

{
    echo '<?xml version="1.0" encoding="UTF-8" ?>'
    echo '<profiles xmlns="http://www.eprosima.com/XMLSchemas/fastRTPS_Profiles">'
    echo '  <participant profile_name="unicast_connection" is_default_profile="true">'
    echo '    <rtps>'
    echo '      <builtin>'
    echo '        <initialPeersList>'
    for ip in $(echo "$ROS_VPN_PEERS" | tr ' ' '\n'); do
        echo "          <locator><udpv4><address>${ip}</address></udpv4></locator>"
    done
    echo '        </initialPeersList>'
    echo '      </builtin>'
    echo '    </rtps>'
    echo '  </participant>'
    echo '</profiles>'
} > "$GENERATED_XML"

export FASTRTPS_DEFAULT_PROFILES_FILE="$GENERATED_XML"
export ROS_DOMAIN_ID=0

echo "ROS2 VPN config active:"
echo "  FASTRTPS_DEFAULT_PROFILES_FILE=$FASTRTPS_DEFAULT_PROFILES_FILE"
echo "  ROS_DOMAIN_ID=$ROS_DOMAIN_ID"
echo "  Peers: $ROS_VPN_PEERS"
