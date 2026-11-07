#!/bin/bash
# Prints JSON for waybar custom/vpn module
if nmcli -t -f TYPE connection show --active 2>/dev/null | grep -qE '^(vpn|wireguard)$' || ip link show type tun 2>/dev/null | grep -q tun; then
    name=$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | grep -E ':(vpn|wireguard)$' | head -1 | cut -d: -f1)
    [ -z "$name" ] && name="tunnel interface"
    printf '{"text": "󰖂", "tooltip": "VPN: %s", "class": "connected"}\n' "$name"
else
    printf '{"text": "", "tooltip": "VPN: disconnected", "class": "disconnected"}\n'
fi
