# WireGuard VPN User Administration

This guide explains how to add, view and remove WireGuard VPN users on the router.

The router has already been configured with WireGuard. All administration is carried out from the router using the supplied helper scripts and LuCI.

---

# Before you begin

You will need:

* A device connected to the **Admin** network (SSID **admin** or the Admin VLAN).
* SSH access to the router.
* Access to the LuCI web interface.

Open LuCI in your web browser:

```text
https://192.168.99.1
```

Log in using your administrator username and password.

---

# Creating a New VPN User

SSH to the router.

Run:

```sh
wg-new-client
```

or provide the client name on the command line:

```sh
wg-new-client "Alice iPhone"
```

The script will:

* Generate a WireGuard key pair.
* Allocate the next available VPN address.
* Create the client configuration.
* Create a helper script for adding the peer.
* Display a QR code in the terminal.
* Save all generated files under:

```text
/etc/wireguard/clients/
```

The script also displays the location of the generated files.

---

# Adding the Peer to the Router

The client configuration alone does not grant VPN access.

To authorise the new client, run the helper script created by `wg-new-client`.

For example:

```sh
sh /etc/wireguard/clients/alice-iphone.add-peer
```

Alternatively, you may add the peer manually in LuCI using the values displayed by `wg-new-client`.

Navigate to:

```text
Network
    Interfaces
        wg0
        Peers
```

Click **Add Peer**, enter the displayed values, then click **Save & Apply**.

---

# Installing the VPN on an iPhone or iPad

Install the official **WireGuard** app from the Apple App Store.

Open the app.

Tap the **+** button.

Choose:

```text
Create from QR Code
```

Point the camera at the QR code displayed by `wg-new-client` (or later by `wg-show-client`).

When prompted:

* Tap **Create Tunnel**.
* Allow WireGuard to add the VPN configuration.
* Authenticate using Face ID, Touch ID or your passcode.

To connect, open WireGuard and switch the tunnel **On**.

A VPN icon will appear in the status bar while connected.

---

# Installing the VPN on an Android Device

Install the official **WireGuard** app from Google Play.

Open the app.

Tap the **+** button.

Choose:

```text
Scan from QR Code
```

Scan the QR code displayed by `wg-new-client` or `wg-show-client`.

Allow WireGuard to create the VPN tunnel when prompted.

To connect, switch the tunnel **On**.

A key icon will appear in the notification bar while the VPN is active.

---

# Listing Existing VPN Users

To display all issued VPN clients:

```sh
wg-list-clients
```

Example:

```text
Client ID            VPN Address
-------------------- -----------
alice-iphone         10.8.0.2
bob-ipad             10.8.0.3
workshop-laptop      10.8.0.4
```

---

# Displaying an Existing Client

If a user replaces a phone or needs to reinstall WireGuard, the existing configuration and QR code can be displayed again.

Run:

```sh
wg-show-client alice-iphone
```

The script displays:

* The complete WireGuard configuration.
* A QR code that can be scanned directly by the WireGuard app.

No changes are made to the router.

---

# Revoking a VPN User

To revoke a client:

```sh
wg-revoke-client alice-iphone
```

The script will:

* Locate the matching WireGuard peer.
* Ask whether to remove the peer from the router.
* Ask whether to delete the client's generated files.
* Confirm each action before making changes.

This allows the administrator to revoke access without manually editing the WireGuard configuration.

---

# Checking Connected Users

To view active VPN connections, open LuCI:

```text
Status
    WireGuard
```

Each peer shows:

* Description
* Latest handshake
* Data received
* Data transmitted

A recent handshake indicates that the client is connected successfully.

---

# Networks Available Through the VPN

Authenticated VPN users can access:

| Network         | Purpose               |
| --------------- | --------------------- |
| 192.168.10.0/24 | Home network          |
| 192.168.99.0/24 | Router administration |

Access to the IoT, Guest and Lab VLANs is blocked by the firewall unless the firewall configuration is changed.

---

# Good Practice

* Create one VPN configuration per device.
* Use descriptive names such as **Alice iPhone** or **Workshop Laptop**.
* Remove VPN access for lost or retired devices.
* Treat the generated client configuration and private key as confidential.
* Do not share configuration files between users.
* Periodically review **Status → WireGuard** to remove unused peers.
