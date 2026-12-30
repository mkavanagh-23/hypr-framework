#!/usr/bin/env bash
# Controls the bedroom lights through Home Assistant. Used by the lights widget in the bar.
#
#   lights.sh status        Print the state of each lamp as JSON
#   lights.sh on|off        Turn both lamps on or off, then print their state
#   lights.sh toggle        Turn both off if either one is on, otherwise turn both on
#   lights.sh trust-network Remember the current network as home. Run it once at home
#
# Exits with 2 when Home Assistant can't be reached safely from this network, and 1 on other errors.
#
# The addresses and token are private, so they're in this file and not in the repo:
config="$HOME/.secrets/homeassistant-local"
#   HA_API_KEY='...'            Long-lived access token
#   HA_IP='address:port'        On the home network
#   HA_TAILSCALE_IP='address:port'
#   HA_GATEWAYS='...'           Hardware addresses of the home router, added by trust-network

lamps=(light.left_lamp_outlet light.right_lamp_outlet)

die() {
    echo "$2" >&2
    exit "$1"
}

# The network device that traffic to an address leaves through
device_to() {
    ip -4 route get "$1" 2>/dev/null | grep -oP '\bdev \K\S+' | head -n 1
}

# The hardware address of the router on a network device
gateway_of() {
    local router
    router=$(ip -4 route show default dev "$1" 2>/dev/null | grep -oP '\bvia \K\S+' | head -n 1)
    [[ $router ]] && ip -4 neigh show "$router" dev "$1" 2>/dev/null | grep -oP '\blladdr \K\S+'
}

# Prints the addresses that are safe to use. The token is sent unencrypted, and other networks can have
# a different device at the same address, so check where the traffic goes before sending anything
addresses() {
    local device gateway

    # Tailscale encrypts it. When it's off, its addresses would go to the local network instead
    if [[ $HA_TAILSCALE_IP && $(device_to "${HA_TAILSCALE_IP%:*}") == tailscale0 ]]; then
        echo "$HA_TAILSCALE_IP"
    fi

    if [[ $HA_IP && $HA_GATEWAYS ]]; then
        device=$(device_to "${HA_IP%:*}")
        gateway=$([[ $device ]] && gateway_of "$device")
        [[ $gateway && " $HA_GATEWAYS " == *" $gateway "* ]] && echo "$HA_IP"
    fi
}

# request <curl arguments>. The header is passed through a file descriptor,
# as every user can see the arguments of a running program
request() {
    curl --silent --fail --connect-timeout 2 --max-time 8 \
        -H @<(printf 'Authorization: Bearer %s\n' "$HA_API_KEY") \
        -H "Content-Type: application/json" "$@"
}

# Prints for example {"left":"on","right":"off"}
status() {
    local states
    states=$(request "http://$host/api/states/${lamps[0]}" "http://$host/api/states/${lamps[1]}") || return
    jq -sce 'if length == 2 then {left: .[0].state, right: .[1].state} else empty end' <<<"$states"
}

# Finds the first address that answers, and sets `host` and `state`
connect() {
    local candidates
    mapfile -t candidates < <(addresses)
    ((${#candidates[@]})) || die 2 "Home Assistant can't be reached safely from this network"

    for host in "${candidates[@]}"; do
        state=$(status) && return
    done
    die 1 "Home Assistant didn't answer, or refused the token"
}

trust_network() {
    local gateway
    gateway=$(gateway_of "$(device_to "${HA_IP%:*}")")
    [[ $gateway ]] || die 1 "Could not find the router of this network. Is a VPN on?"
    [[ " $HA_GATEWAYS " == *" $gateway "* ]] && die 0 "This network is already trusted"

    printf 'HA_GATEWAYS="$HA_GATEWAYS %s"\n' "$gateway" >>"$config"
    echo "Added the router of this network to $config"
}

[[ -r $config ]] || die 2 "$config doesn't exist"
HA_API_KEY="" HA_IP="" HA_TAILSCALE_IP="" HA_GATEWAYS=""
source "$config"

action=${1:-toggle}
case $action in
    status | on | off | toggle) [[ $HA_API_KEY ]] || die 2 "HA_API_KEY isn't set in $config" ;;
    trust-network)
        [[ $HA_IP ]] || die 2 "HA_IP isn't set in $config"
        trust_network
        exit
        ;;
    *) die 1 "Usage: ${0##*/} [status|on|off|toggle|trust-network]" ;;
esac

connect
if [[ $action != status ]]; then
    if [[ $action == toggle ]]; then
        action=on
        [[ $state == *'"on"'* ]] && action=off
    fi

    entities=$(jq -nc '{entity_id: $ARGS.positional}' --args "${lamps[@]}")
    request --output /dev/null -d "$entities" "http://$host/api/services/light/turn_$action" ||
        die 1 "Home Assistant could not turn the lights $action"
    state=$(status) || die 1 "Home Assistant stopped answering"
fi
echo "$state"
