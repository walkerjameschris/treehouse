# `treehouse` 🌳🏘️

## Primary Setup

This repo contains configurations and services for my home server.
These steps define the primary requirements needed by the system
to get up and running.

- **OS:** Install recent Ubuntu LTS on the SSD
- **NVIDIA Driver:**
  - `sudo ubuntu-drivers devices`
  - `sudo apt update`
  - Install recommended NVIDIA driver (e.g., `sudo apt install nvidia-driver-570`)
  - `sudo reboot`
- **Tailscale:**
  - `sudo apt install curl` 
  - `curl -fsSL https://tailscale.com/install.sh | sh`
  - `sudo tailscale up`
  - `sudo tailscale set --ssh`
- **Git:**
  - `sudo apt install git`
  - `sudo apt install gh`
  - `gh auth login`
- **RAID:**
  - `sudo apt install mdadm`
  - *New RAID Drives:*
    - Ensure all 4 drives are **partition free** and named `sd[a-d]`
    - Create the array `sudo mdadm --create /dev/md0 --level=6 --raid-devices=4 /dev/sda /dev/sdb /dev/sdc /dev/sdd`
    - Determine the current location with `cat /proc/mdstat` (wait until complete, this can take a long time)
    - Format the array with `ext4`
  - *Existing RAID Drives:*# `treehouse` 🌳🏘️

## Primary Setup

This repo contains configurations and services for my home server.
These steps define the primary requirements needed by the system
to get up and running.

- **OS:** Install recent Ubuntu LTS on the SSD
- **NVIDIA Driver:**:
  - `sudo ubuntu-drivers devices`
  - `sudo apt update`
  - Install recommended NVIDIA driver (e.g., `sudo apt install nvidia-driver-570`)
  - `sudo reboot`
- **Tailscale:**
  - `sudo apt install curl` 
  - `curl -fsSL https://tailscale.com/install.sh | sh`
  - `sudo tailscale up`
  - `sudo tailscale set --ssh`
- **Git:**
  - `sudo apt install git`
  - `sudo apt install gh`
  - `gh auth login`
- **RAID:**
  - `sudo apt install mdadm`
  - *New RAID Drives:*
    - Ensure all 4 drives are **partition free** and named `sd[a-d]`
    - Create the array `sudo mdadm --create /dev/md0 --level=6 --raid-devices=4 /dev/sda /dev/sdb /dev/sdc /dev/sdd`
    - Determine the current location with `cat /proc/mdstat` (wait until complete, this can take a long time)
    - Format the array with `sudo fsck.ext4 /dev/md<location>`
  - *Existing RAID Drives:*
    - Find drives with `sudo mdadm --examine --scan`
    - Attach drives with `sudo mdadm --assemble --scan`
    - Determine the current location with `cat /proc/mdstat`
  - Determine the block ID with `sudo blkid /dev/<location>`
  - Create a persistent mount with `sudo sh -c 'echo "UUID=<block ID> /mnt/raid ext4 defaults 0 0" >> /etc/fstab'`
- **Install Docker:**
  - Follow [`apt` installation here](https://docs.docker.com/engine/install/ubuntu/) 
  - *Note:* Run the post install steps too
- **Install NVIDIA Container Toolkit:**
  - Follow [installation here](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
  - `sudo nvidia-ctk runtime configure --runtime=docker`
- **Reboot:** `sudo reboot`
- **Immich:**
  - `cp immich/example.env immich/.env`
  - `nano .env` and change:
    - `UPLOAD_LOCATION=/mnt/raid/immich/library`
    - `DB_DATA_LOCATION=/mnt/raid/immich/postgres`
    - `DB_PASSWORD=<a new database password>`
- **WiFI Configuration:**
  - `sudo nano /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf`
  - Change `3` to `2`
  - `sudo systemctl restart NetworkManager`
- **Update:** `sudo ./update.sh`
- **Reboot:** `sudo reboot`
- **Configure `.bashrc`:** Run the command below

```sh
cat << 'EOF' >> ~/.bashrc
immich_status=$(docker exec immich_postgres psql -U postgres -d immich -t -A -c \
  "select case when count(*) = 0 then 'ok' else 'corrupt' end from integrity_report where type = 'checksum_mismatch'" \
  2>/dev/null || echo "error")

memos_status=$(docker exec memos sqlite3 -readonly \
  "file:/mnt/raid/memos/memos_prod.db?mode=ro" \
  "select case when pragma_integrity_check = 'ok' then 'ok' else 'corrupt' end;" \
  2>/dev/null || echo "error")

raid6_status=$(grep -qE 'active raid6.*[U]{4,}' /proc/mdstat && echo "ok" || echo "degraded")

printf "%-10s %s\n" \
  "immich:" "$immich_status" \
  "memos:"  "$memos_status" \
  "raid6:"  "$raid6_status"
EOF
```

## Laptop Setup

- **Tailscale:** Run the same setup steps as above
- **Configure SSH Hosts:** Run the command below:

```sh
cat << 'EOF' >> ~/.ssh/config
Host treehouse
  Hostname treehouse
  User treehouse

Host token
  Hostname treehouse
  User treehouse
  RequestTTY yes
  RemoteCommand sh -c "docker logs lab 2>&1 | grep -oP 'token=\K[0-9a-f]+' | tail -1"
EOF
```

## Maintenance

Generally, the server is low maintenance. Approximately once
per month it is wise to run `sudo ./update.sh`. After updating
the system and container images, connect an external drive and 
run `sudo ./backup.sh` to create a complete backup of the RAID.

    - Find drives with `sudo mdadm --examine --scan`
    - Attach drives with `sudo mdadm --assemble --scan`
    - Determine the current location with `cat /proc/mdstat`
  - Determine the block ID with `sudo blkid /dev/<location>`
  - Create a persistent mount with `sudo sh -c 'echo "UUID=<block ID> /mnt/raid ext4 defaults 0 0" >> /etc/fstab'`
- **Install Docker:**
  - Follow [`apt` installation here](https://docs.docker.com/engine/install/ubuntu/) 
  - *Note:* Run the post install steps too
- **Install NVIDIA Container Toolkit:**
  - Follow [installation here](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
  - `sudo nvidia-ctk runtime configure --runtime=docker`
- **Reboot:** `sudo reboot`
- **Immich:**
  - `cp immich/example.env immich/.env`
  - `nano .env` and change:
    - `UPLOAD_LOCATION=/mnt/raid/immich/library`
    - `DB_DATA_LOCATION=/mnt/raid/immich/postgres`
    - `DB_PASSWORD=<a new database password>`
- **WiFi Configuration:**
  - `sudo nano /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf`
  - Change `3` to `2`
  - `sudo systemctl restart NetworkManager`
- **Update:** `sudo ./update.sh`
- **Reboot:** `sudo reboot`
- **Configure `.bashrc`:** Run the command below:

```sh
cat << 'EOF' >> ~/.bashrc
immich_status=$(docker exec immich_postgres psql -U postgres -d immich -t -A -c \
  "select case when count(*) = 0 then 'ok' else 'corrupt' end from integrity_report where type = 'checksum_mismatch'" \
  2>/dev/null || echo "error")

memos_status=$(docker exec memos sqlite3 -readonly \
  "file:/mnt/raid/memos/memos_prod.db?mode=ro" \
  "select case when pragma_integrity_check = 'ok' then 'ok' else 'corrupt' end;" \
  2>/dev/null || echo "error")

raid6_status=$(grep -qE 'active raid6.*[U]{4,}' /proc/mdstat && echo "ok" || echo "degraded")

printf "%-10s %s\n" \
  "immich:" "$immich_status" \
  "memos:"  "$memos_status" \
  "raid6:"  "$raid6_status"
EOF
```

## Laptop Setup

- **Tailscale:** Run the same setup steps as above
- **Configure SSH Hosts:** Run the command below:

```sh
cat << 'EOF' >> ~/.ssh/config
Host treehouse
  Hostname treehouse
  User treehouse

Host token
  Hostname treehouse
  User treehouse
  RequestTTY yes
  RemoteCommand sh -c "docker logs lab 2>&1 | grep -oP 'token=\K[0-9a-f]+' | tail -1"
EOF
```

## Maintenance

Generally, the server is low maintenance. Approximately once
per month it is wise to run `sudo ./update.sh`. After updating
the system and container images, connect an external drive and 
run `sudo ./backup.sh` to create a complete backup of the RAID.
