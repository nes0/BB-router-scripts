# HH5a OpenWrt Home Network

## Overview

This repository contains a complete configuration framework for deploying three **BT Home Hub 5A** routers running **OpenWrt 24.10.4** as:

* 1 × Router
* 2 × Access Points

The design provides:

* Central router with DHCP, firewall, IPv4/IPv6 and WireGuard
* Two wired Access Points
* Fast roaming between APs (802.11k/v with DAWN)
* Five Wi-Fi SSIDs
* VLAN separation
* Infrastructure management VLAN
* Common configuration templates
* Simple promotion of an AP to become the router

The configuration is generated from templates, making it easy to maintain multiple identical devices.

---

# Network Topology

```
Internet
    │
Cable/DSL Modem (Bridge Mode)
    │
    ▼
Router WAN
    │
LAN1 or LAN2 (802.1Q trunk)
    │
    ▼
AP2 LAN1 or LAN2
    │
LAN2 or LAN1 (802.1Q trunk)
    │
    ▼
AP3 LAN1
```

LAN1 and LAN2 carry VLANs:

* 10
* 20
* 30
* 40
* 99

LAN3 and LAN4 may be used for wired devices or administration.

The WAN port is used **only on the Router**.

---

# VLANs

| VLAN | Purpose        | SSID     | Network         |
| ---: | -------------- | -------- | --------------- |
|   10 | Home           | bb-home  | 192.168.10.0/24 |
|   20 | IoT            | bb-iot   | 192.168.20.0/24 |
|   30 | Guest          | bb-guest | 192.168.30.0/24 |
|   40 | Lab            | bb-lab   | 192.168.40.0/24 |
|   99 | Infrastructure | bb-admin | 192.168.99.0/24 |

Infrastructure addresses:

| Device | Address      |
| ------ | ------------ |
| Router | 192.168.99.1 |
| AP2    | 192.168.99.2 |
| AP3    | 192.168.99.3 |

---

# Repository Layout

```
etc/
    config-templates/
        network.router
        network.ap
        wireless.common
        firewall.router
        firewall.ap
        dhcp.router
        dhcp.ap
        system.common
        uhttpd.common

    site/
        router.conf
        ap2.conf
        ap3.conf
        thisbox.conf -> router.conf

    site.conf

usr/bin/
    bootstrap
    build-configs
    select-device
    check-health
```

---

# Preparing a Fresh OpenWrt Installation

Flash OpenWrt 24.10.4.

Connect a PC to a LAN port.

Login:

```
ssh root@192.168.1.1
```

---

# Copying the Repository

The standard OpenWrt image does not include `scp` or `rsync`.

Copy the repository using:

```bash
tar cv etc usr | ssh root@192.168.1.1 tar x -C /
```

This copies the local `etc` and `usr` directories directly onto the router.

---

# Bootstrap

Run:

```bash
/usr/bin/bootstrap
```

The bootstrap script will:

* update package lists
* install required packages
* remove incompatible packages
* install DAWN
* install WireGuard
* generate WireGuard server keys (if absent)
* create required directories

Existing WireGuard keys are preserved.

---

# Site Configuration

Edit:

```
/etc/site.conf
```

Typical settings include:

* SSIDs
* Wi-Fi passwords
* Wi-Fi channels
* Mobility domain
* country code

Device-specific settings are stored in:

```
/etc/site/router.conf
/etc/site/ap2.conf
/etc/site/ap3.conf
```

Each contains values such as:

* hostname
* management IP
* role

---

# Selecting a Device

Each device uses:

```
/etc/site/thisbox.conf
```

which is a symbolic link.

Router:

```bash
select-device router
```

AP2:

```bash
select-device ap2
```

AP3:

```bash
select-device ap3
```

---

# Building Configuration

Generate router configuration:

```bash
build-configs router
```

Generate AP configuration:

```bash
build-configs ap
```

(or `build-configs ap2` / `build-configs ap3` if your version combines selection and generation).

This renders all files in `/etc/config`.

Reboot afterwards.

---

# Physical Installation

Router:

* WAN → Cable/DSL modem
* LAN2 → AP2 LAN1

AP2:

* LAN1 ← Router LAN2
* LAN2 → AP3 LAN1

AP3:

* LAN1 ← AP2 LAN2

LAN1 and LAN2 are trunk ports carrying VLANs:

* 10
* 20
* 30
* 40
* 99

LAN3 and LAN4 may be used for:

* wired clients
* temporary administration

Do not use the WAN ports on AP2 or AP3.

---

# Testing Before Wiring

The router can be tested without the modem by temporarily using a Wi-Fi client connection as the WAN.

Install:

```
luci-proto-relay
wpad
```

Create a temporary Wi-Fi client interface associated with your existing home Wi-Fi.

Assign the client interface to the WAN firewall zone.

The router will obtain:

* IPv4 via DHCP
* IPv6 (if available)

Once testing is complete:

* remove the temporary Wi-Fi client interface
* reconnect the physical WAN port to the modem

---

# Verifying Operation

Confirm addresses:

```
ip addr
```

Confirm VLANs:

```
bridge vlan
```

Confirm interfaces:

```
ifstatus wan
ifstatus infra
```

Verify DHCP:

```
logread | grep dnsmasq
```

Verify Wi-Fi:

```
wifi status
```

Verify roaming:

```
ubus call dawn get_network
```

Verify WireGuard:

```
wg show
```

---

# LEDs

Power LED

* Green = Router
* Blue = AP
* Red = Fault

Broadband LED

* Green = uplink present

Wireless LEDs

* indicate Wi-Fi activity

The `check-health` script automatically changes the power LED to red if connectivity is lost and restores the normal colour once connectivity returns.

---

# WireGuard

Server keys are stored in:

```
/etc/wireguard/server.key
/etc/wireguard/server.pub
```

Keys are generated automatically by `bootstrap` if absent.

To replace the router with an AP:

1. Copy the WireGuard key files to the replacement unit.
2. Select the router profile.
3. Rebuild the configuration.
4. Reboot.

Existing VPN clients will continue to connect without reconfiguration.

---

# Updating Configuration

After editing templates or configuration:

```bash
build-configs router
reboot
```

or

```bash
build-configs ap
reboot
```

No manual editing of `/etc/config` files should normally be required.

---

# Troubleshooting

## No DHCP on bb-admin

Check:

```
ifstatus infra
```

Verify:

```
192.168.99.1
```

is configured on the router.

---

## Cannot access LuCI

Check:

```
/etc/init.d/uhttpd status
```

Ensure `/etc/config/uhttpd` is a complete valid UCI file.

---

## No Wi-Fi

Check:

```
wifi status
logread | grep hostapd
```

Verify that `wpad` (not `wpad-basic`) is installed if using 802.11k/v roaming features.

---

## No roaming

Verify:

```
dawn
```

is running and that all APs share the same:

* SSIDs
* security settings
* mobility domain

---

## WireGuard not connecting

Check:

```
wg show
```

Verify:

* server public key
* client public key
* endpoint
* firewall UDP port
* NAT

---

# Design Philosophy

The configuration is intended to be:

* reproducible
* template driven
* easy to understand
* easy to recover
* simple to promote an AP into the router role

All permanent configuration should originate from the templates in this repository rather than being edited directly under `/etc/config`.
