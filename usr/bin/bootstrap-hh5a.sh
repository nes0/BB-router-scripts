#!/bin/sh

#
# ============================================================
# BT Home Hub 5A
# OpenWrt 24.10.4
# Router Bootstrap Script
# ============================================================

set -e

echo
echo "=================================================="
echo "Updating package lists..."
echo "=================================================="
opkg update

echo
echo "=================================================="
echo "Installing full wpad package..."
echo "=================================================="

if opkg list-installed | grep -q '^wpad-basic-mbedtls '; then
    opkg remove wpad-basic-mbedtls
fi

if ! opkg list-installed | grep -q '^wpad-openssl '; then
    opkg install wpad-openssl
fi

echo
echo "=================================================="
echo "Installing required packages..."
echo "=================================================="

opkg install \
    wireguard-tools \
    kmod-wireguard \
    luci-proto-wireguard \
    qrencode \
    ddns-scripts \
    luci-app-ddns \
    dawn \
    luci-app-dawn \
    luci-app-attendedsysupgrade \
    irqbalance \
    tcpdump-mini \
    ip-full \
    iperf3 \
    ethtool \
    rsync \
    avahi-daemon-service-ssh \
    avahi-daemon-service-http

#
# Optional mDNS reflection between VLANs.
#
opkg install umdns

# LuCI compatibility check, as it has changed recently
if [ -e /www/cgi-bin/luci ] && [ ! -d /usr/lib/lua ]; then
    uci -q del uhttpd.main.lua_prefix
    uci set uhttpd.main.ubus_prefix='/ubus'
    uci commit uhttpd
    /etc/init.d/uhttpd restart
fi

echo
echo "=================================================="
echo "Generating WireGuard server keys..."
echo "=================================================="

mkdir -p /etc/wireguard
chmod 700 /etc/wireguard

if [ ! -f /etc/wireguard/server.key ] || [ ! -f /etc/wireguard/server.pub ]; then
    echo "Creating new WireGuard server key pair..."
    umask 077
    wg genkey | tee /etc/wireguard/server.key \
        | wg pubkey > /etc/wireguard/server.pub

    chmod 600 /etc/wireguard/server.key
    chmod 644 /etc/wireguard/server.pub

    echo "WireGuard keys generated."
else
    echo "Existing WireGuard keys found; leaving unchanged."
fi


echo
echo "=================================================="
echo "Enabling services..."
echo "=================================================="

/etc/init.d/irqbalance enable
/etc/init.d/irqbalance start

/etc/init.d/ddns enable
/etc/init.d/umdns enable
/etc/init.d/umdns start

#
# DAWN is automatically enabled during install,
# but make sure.
#

/etc/init.d/dawn enable
/etc/init.d/dawn restart || true

echo
echo "=================================================="
echo "Setting timezone..."
echo "=================================================="

uci set system.@system[0].timezone='GMT0BST,M3.5.0/1,M10.5.0'
uci set system.@system[0].zonename='Europe/London'

echo
echo "=================================================="
echo "Configuring NTP..."
echo "=================================================="

uci -q delete system.ntp
uci set system.ntp=timeserver
uci set system.ntp.enabled='1'
uci set system.ntp.enable_server='0'
uci add_list system.ntp.server='0.uk.pool.ntp.org'
uci add_list system.ntp.server='1.uk.pool.ntp.org'
uci add_list system.ntp.server='2.uk.pool.ntp.org'
uci add_list system.ntp.server='3.uk.pool.ntp.org'

uci commit system

echo
echo "=================================================="
echo "Recommended optional removals"
echo "=================================================="
echo
echo "If you will NEVER use DSL/PPPoE:"
echo
echo "    opkg remove ppp ppp-mod-pppoe"
echo
echo "These are left installed by default."

echo
echo "=================================================="
echo "Installed packages:"
echo "=================================================="

opkg list-installed | grep -E \
    '^(wpad|wireguard|luci-app-wireguard|dawn|luci-app-dawn|ddns|luci-app-ddns|irqbalance|tcpdump|iperf3|ethtool|qrencode|attended)'

echo
echo "=================================================="
echo "Bootstrap complete."
echo "A reboot is recommended."
echo "=================================================="

reboot
