#!/bin/bash

# Ensure the script halts if any command fails (e.g., stopping a Docker
# container) to prevent data corruption.
set -e

# Set mount point for backup drive.
BACKUP_DRIVE="/mnt/backup/"

# Verify the backup drive is online and is a mounted drive (rather than a
# plain directory on the machine).
if ! mountpoint -q "$BACKUP_DRIVE"; then
    echo "Error: $BACKUP_DRIVE not mounted! Try these steps:"
    echo "- lsblk"
    echo "- sudo mkdir -p $BACKUP_DRIVE"
    echo "- sudo mount /dev/sde1 $BACKUP_DRIVE"
    exit 1
fi

# Verify the backup drive is formatted as ext4 (other filesystems such as
# FAT32 improve compatibility with other operating systems, but do not
# preserve Linux timestamps and permissions and can cause rsync to
# unnecessarily copy and replace files).
if [ "$(findmnt -n -o FSTYPE -T "$BACKUP_DRIVE")" != "ext4" ]; then
    echo "Error: $BACKUP_DRIVE is not formatted as ext4!"
    exit 1
fi

# Halt all Docker containers.
(cd immich/ && docker compose down)
(cd lab/ && docker compose down)
(cd memos/ && docker compose down)

# Run backup (may take a long time) to:
# - Back up new files
# - Update existing files
# - Preserve all permissions
# - Delete files in backup that were intentionally removed (e.g., deleting a
#   picture in Immich)
rsync -av --delete --info=progress2 --exclude="lost+found" /mnt/raid/ "$BACKUP_DRIVE"

# Restart Docker containers.
(cd immich/ && docker compose up -d)
(cd lab/ && docker compose up -d)
(cd memos/ && docker compose up -d)

# Flush buffered disk writes physically.
echo "Syncing disk caches..."
sync

# Unmount backup drive for safe removal.
umount "$BACKUP_DRIVE"

# Report completion.
echo "Success!"
