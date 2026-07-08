# BT Home Hub 5A OpenWrt Deployment Guide

Version 1.0
OpenWrt 24.10.4

## OVERVIEW

This deployment uses three identical BT Home Hub 5A devices.

Devices:

```
hh5a-router
hh5a-ap2
hh5a-ap3
```

Any device can be repurposed as the router or an AP by restoring the appropriate configuration files.

Network design:

```
VLAN10  Home
VLAN20  IoT
VLAN30  Guest
VLAN40  Lab
VLAN99  Infrastructure/Admin
```

Management access is only available from:

```
VLAN99 (Infrastructure)
WireGuard VPN
```

All other management access is blocked.

The network is dual stack:

```
IPv4
IPv6 via DHCPv6 Prefix Delegation
```


## PHYSICAL CONNECTIONS

ROUTER

```
WAN   -> Cable modem
LAN1  -> Tagged trunk
LAN2  -> Tagged trunk
LAN3  -> Home access port (VLAN10)
LAN4  -> IoT access port (VLAN20)
```

APS

```
WAN   -> Unused
LAN1  -> Tagged trunk
LAN2  -> Tagged trunk
LAN3  -> Infrastructure access port (VLAN99)
LAN4  -> Infrastructure access port (VLAN99)
```

LAN1 and LAN2 trunks are interchangeable.

RSTP is enabled on all bridges to protect against accidental Ethernet loops. The
intended topology is a daisy chain, but if an additional trunk cable is
connected by mistake, the bridge will automatically block one path rather than
allowing a broadcast storm to form.


## IP ADDRESSING

Router

```
Infrastructure:
    192.168.99.1
```

AP2

```
Infrastructure:
    192.168.99.2
```

AP3

```
Infrastructure:
    192.168.99.3
```

DHCP pools:

```
    Home: 192.168.10.100-149
    IoT: 192.168.20.100-149
    Guest: 192.168.30.100-149
    Lab: 192.168.40.100-149
    Admin: 192.168.99.100-149
```

## VLAN ADDRESSING

VLAN10 Home

```
IPv4:
    192.168.10.0/24
    Gateway 192.168.10.1
```

VLAN20 IoT

```
IPv4:
    192.168.20.0/24
    Gateway 192.168.20.1
```

VLAN30 Guest

```
IPv4:
    192.168.30.0/24
    Gateway 192.168.30.1
```

VLAN40 Lab

```
IPv4:
    192.168.40.0/24
    Gateway 192.168.40.1
```

VLAN99 Infrastructure

```
IPv4:
    192.168.99.0/24
    Gateway 192.168.99.1
```

IPv6 prefixes are automatically delegated by the ISP.


## WIRELESS NETWORKS

SSID: home
VLAN: 10
Security: WPA2/WPA3 mixed

SSID: iot
VLAN: 20
Security: WPA2/WPA3 mixed

SSID: guest
VLAN: 30
Security: WPA2/WPA3 mixed

SSID: lab
VLAN: 40
Security: WPA3 only

SSID: admin
VLAN: 99
Security: WPA3 only


## ROAMING

Enabled:

```
802.11r
802.11k
802.11v
```

On:

```
home
guest
lab
admin
```

Disabled:

```
iot
```

Recommended packages:

```
dawn
luci-app-dawn
```

## RADIO PLAN

Router

```
2.4 GHz channel 1
5 GHz channel 36
```

AP2

```
2.4 GHz channel 6
5 GHz channel 52
```

AP3

```
2.4 GHz channel 11
5 GHz channel 100
```

2.4 GHz:

```
HT20
```

5 GHz:

```
VHT80
```

Country:

```
GB
```

## WIREGUARD

Server:

```
UDP port 51820
```

VPN networks:

```
10.6.0.0/24
fd10:6::/64
```

Allowed access:

```
Home VLAN
Infrastructure VLAN
```

Blocked access:

```
IoT VLAN
Guest VLAN
Lab VLAN
```

## BACKUP PROCEDURE

After every configuration change:

```
System
Backup / Flash Firmware
Generate archive
```

Save:

```
router-backup.tar.gz
ap2-backup.tar.gz
ap3-backup.tar.gz
```

Store copies:

```
NAS
Cloud storage
USB drive
```

## REPLACING A FAILED AP

1. Flash OpenWrt.

2. Connect to LAN3 or LAN4.

3. Upload the AP backup.

4. Reboot.

5. Verify:

   ```
   ping 192.168.99.1
   ping 192.168.99.2
   ping 192.168.99.3
   ```

6. Verify wireless clients can roam.


## REPLACING A FAILED ROUTER

1. Select any spare HH5a.

2. Flash OpenWrt.

3. Restore router backup.

4. Connect:

   ```
   WAN -> Cable modem
   LAN1 -> trunk
   LAN2 -> trunk
   ```

5. Reboot.

6. Verify:

   ```
   Internet access
   DHCP
   IPv6 delegation
   WireGuard
   DNS
   Wi-Fi roaming
   ```

## FACTORY RECOVERY

Connect a laptop to:

```
Router:
    LAN3 or LAN4

AP:
    LAN3 or LAN4
```

Static address:

```
192.168.99.250/24
```

SSH:

```
ssh root@192.168.99.1
ssh root@192.168.99.2
ssh root@192.168.99.3
```

LuCI:

```
https://192.168.99.1
https://192.168.99.2
https://192.168.99.3
```

## RECOMMENDED PACKAGES

luci-app-wireguard
qrencode
dawn
luci-app-dawn
irqbalance
tcpdump-mini
luci-app-attendedsysupgrade

  opkg update
  opkg install luci-app-wireguard
  opkg install qrencode
  opkg install luci-app-attendedsysupgrade
  opkg install dawn
  opkg install luci-app-dawn
  opkg install irqbalance
  opkg install tcpdump-mini

## POST-INSTALL CHECKLIST

[ ] Change all Wi-Fi passwords.
[ ] Generate WireGuard keys.
[ ] Configure VPN peers.
[ ] Verify IPv6 prefix delegation.
[ ] Test roaming.
[ ] Verify inter-VLAN isolation.
[ ] Create backups.
[ ] Save copies of backups off-device.
[ ] Document static leases.
[ ] Record device serial numbers and MAC addresses.
