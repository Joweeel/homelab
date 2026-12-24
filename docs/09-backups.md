# Backups with Proxmox Backup Server

Proxmox Backup Server runs in its own container (CT 105).

- After the first backup, it only stores what changed, which saves a lot of space.
- Backups go to a separate hard drive, not the system disk.
- It is added to Proxmox as the storage `pbs`.
