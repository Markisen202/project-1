#!/usr/bin/env bash
#a tool from the toolbox used for wiping data containers like USB-sticks or drives(HDD and SSD alike)
set -euo pipefail

# Ensure the script is run with root privileges
if [ "$EUID" -ne 0 ]; then
  echo "[-] Please run this script with sudo or as root."
  exit 1
fi

echo "=========================================="
echo "       SECURE DISK & PARTITION WIPER      "
echo "=========================================="
echo ""

# Step 1: Display connected drives and partitions
echo "[+] Scanning connected drives and partitions..."
lsblk -e 7,11,254 -o NAME,SIZE,TYPE,FSTYPE,MODEL,MOUNTPOINTS
echo ""
echo "------------------------------------------"

# Step 2: Prompt user and validate target
while true; do
  read -r -p "Enter target disk or partition (e.g., sdb, sdb1, nvme0n1, nvme0n1p1) [or 'q' to quit]: " TARGET_INPUT
  
  if [ "$TARGET_INPUT" = "q" ] || [ "$TARGET_INPUT" = "Q" ]; then
    echo "[-] Operation cancelled."
    exit 0
  fi

  TARGET_DEV="${TARGET_INPUT#/dev/}" # Strip leading /dev/ if entered
  DEV_PATH="/dev/$TARGET_DEV"

  if [ -z "$TARGET_DEV" ] || [ ! -b "$DEV_PATH" ]; then
    echo "[-] '$DEV_PATH' is not a valid block device. Please try again."
    echo ""
    continue
  fi

  DEV_TYPE=$(lsblk -dno TYPE "$DEV_PATH" 2>/dev/null || true)
  if [ "$DEV_TYPE" != "disk" ] && [ "$DEV_TYPE" != "part" ]; then
    echo "[-] '$DEV_PATH' is a $DEV_TYPE (must be a 'disk' or 'part'). Please try again."
    echo ""
    continue
  fi

  # Protect the active root filesystem (/)
  ROOT_SRC=$(findmnt -n -o SOURCE / 2>/dev/null || true)
  ROOT_DISK=$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null || true)

  if [ "$DEV_PATH" = "$ROOT_SRC" ] || [ "$TARGET_DEV" = "$ROOT_DISK" ] || lsblk -n -o MOUNTPOINTS "$DEV_PATH" | grep -q "^/$"; then
    echo "[-] CRITICAL ERROR: $DEV_PATH is or contains the active root filesystem (/)!"
    echo "[-] For system safety, wiping the host OS drive is prohibited."
    exit 1
  fi

  break
done

# Step 3: Unmount active mounts on the target
MOUNTED_PARTS=$(lsblk -n -o MOUNTPOINTS "$DEV_PATH" | grep -v '^$' || true)
if [ -n "$MOUNTED_PARTS" ]; then
  echo ""
  echo "[!] Active mount points detected on $DEV_PATH:"
  echo "$MOUNTED_PARTS"
  echo "[!] Unmounting..."
  if [ "$DEV_TYPE" = "disk" ]; then
    umount -A -f "$DEV_PATH" 2>/dev/null || true
  else
    umount -f "$DEV_PATH" 2>/dev/null || true
  fi
fi

# Step 4: Show target summary and require confirmation
echo ""
echo "================ TARGET DETAILS ================"
lsblk -o NAME,SIZE,TYPE,MODEL,FSTYPE,MOUNTPOINTS "$DEV_PATH"
echo "================================================"
echo ""
echo "[!] WARNING: ALL DATA ON $DEV_PATH ($DEV_TYPE) WILL BE PERMANENTLY DESTROYED!"
read -r -p "Are you sure? Type 'Y' in cap to proceed: " CONFIRM

if [ "$CONFIRM" != "Y" ]; then
  echo "[-] Aborted by user. No data was harmed."
  exit 0
fi

# Step 5: Wipe filesystem signatures and partition tables
echo ""
echo "[+] Wiping signatures and metadata on $DEV_PATH..."
wipefs -a "$DEV_PATH" 2>/dev/null || true

# Step 6: Perform wipe (fast blkdiscard if SSD/NVMe, fallback to direct I/O zero-fill)
ROTA=$(lsblk -dno ROTA "$DEV_PATH" 2>/dev/null || echo "1")
if [ "$ROTA" = "0" ] && command -v blkdiscard &>/dev/null; then
  echo "[+] Solid-state device detected. Attempting fast hardware discard (TRIM)..."
  if blkdiscard -v "$DEV_PATH" 2>/dev/null; then
    echo "[+] Fast discard completed successfully."
  else
    echo "[-] Hardware discard not supported or failed; falling back to zero-fill..."
    dd if=/dev/zero of="$DEV_PATH" bs=4M oflag=direct status=progress conv=fsync
  fi
else
  echo "[+] Starting zero-fill on $DEV_PATH with direct I/O..."
  dd if=/dev/zero of="$DEV_PATH" bs=4M oflag=direct status=progress conv=fsync
fi

echo ""
echo "[+] Wiping process completed successfully for $DEV_PATH!"
