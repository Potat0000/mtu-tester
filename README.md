# MTU Testing Tool

A lightweight, robust Bash script to discover the **Maximum Transmission Unit (MTU)** to a target host.

## ✨ Features

* **⚡️ Fast Discovery**: Uses binary search (O(log n)) to find the MTU quickly, minimizing the number of packets sent.
* **📊 Visual Feedback**: Displays a dynamic, resizing ASCII progress bar showing the current search range and test point.
* **🌐 Protocol Aware**: Automatically detects IPv4 vs IPv6 targets and adjusts packet header overhead calculations accordingly.
* **🛠 Customizable**: Supports custom maximum MTU limits (e.g., for testing Jumbo Frames).

## 📋 Prerequisites

* **OS**: Linux (Requires `ping` from `iputils` which supports `-M do`).
    * *Note: This will likely not work on macOS or BSD out of the box due to different `ping` flags.*
* **Shell**: Bash (4.0+ recommended).
* **Utilities**: `tput` (usually part of `ncurses-bin` for terminal control).

## 🚀 Installation & Usage

### 1. Setup

Save the script as `mtutest.sh` and make it executable:

```bash
chmod +x mtutest.sh
```

### 2. Basic Usage

Run the script providing a destination (only supports IPv4 or IPv6 addresses, not hostnames):

```bash
./mtutest.sh <destination>
```

**Examples:**

```bash
./mtutest.sh 10.0.0.1
./mtutest.sh fd00::1
```

### 3. Advanced Usage (Jumbo Frames)

By default, the script scans up to an MTU of **1500**. You can specify a second argument to increase this limit (e.g., for LANs supporting Jumbo Frames):

```bash
# Scan with a max MTU of 9000
./mtutest.sh 192.168.1.5 9000
```

## 📝 License

Apache License 2.0
