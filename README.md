# RustDesk Self-Hosted Server (LAN)

Self-hosted RustDesk server with automatic public key generation and a web-based onboarding page for easy client configuration.

## Features

- **RustDesk Server**: Full hbbr (relay) and hbbs (ID) server setup
- **Auto Key Generation**: Automatically generates and displays the server's public key
- **Web Interface**: Beautiful onboarding page with QR code for quick client setup
- **LAN Optimized**: Automatically detects server IP for local network deployment

## Quick Start

```bash
docker compose up -d
```

Access the onboarding page at `http://<server-ip>`

## Services

- **hbbs** (port 21116): ID/Rendezvous server
- **hbbr** (port 21117): Relay server  
- **pubkey_gen**: Generates config.txt and QR code with server details
- **pubkey_web** (port 80): Nginx serving the onboarding page

## Client Setup

1. Open the web interface at `http://<server-ip>`
2. Copy the ID Server, Relay Server, and Key values
3. In RustDesk client: **Settings → Network → ID/Relay server**
4. Paste the values and save

Or scan the QR code to get all configuration details at once.

## Configuration

Set the network interface in `compose.yml` if not using `eth0`:

```yaml
pubkey_gen:
  environment:
    - IFACE=eth0  # Change to your interface
```

## Data Persistence

Server keys and data are stored in `./data/` directory.

## Security Note

This setup is intended for LAN/VPN use only. Never expose the private key (`id_ed25519`) publicly.
