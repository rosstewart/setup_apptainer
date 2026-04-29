# bigdiesel dev container

A shared Apptainer container that gives you a modern Linux userspace (Ubuntu 22.04, glibc 2.35) on top of the host's CentOS 7, so you can run recent VS Code Remote-SSH, Claude Code, and modern Python wheels (PyTorch etc.) without touching the host.

---

## Quick setup

### 1. Server-side (one time)

SSH to the host with plain ssh and run the onboarding script:

```
ssh <username>@thebigdiesel.khoury.northeastern.edu
/data/containers/setup-user.sh
exit
```

This adds a hook to your `~/.bash_profile` that auto-enters the container on SSH login, and starts your Apptainer instance.

### 2. Client-side: SSH config

Locally (not on diesel): Add to `~/.ssh/config` on your laptop (replace `<username>`):

```
Host bigdiesel-dev
    HostName thebigdiesel.khoury.northeastern.edu
    User <username>
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    PreferredAuthentications publickey

Host diesel
    HostName thebigdiesel.khoury.northeastern.edu
    User <username>
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    PreferredAuthentications publickey
    RequestTTY yes
    RemoteCommand INSIDE_DEVSHELL=1 exec bash -l
```

Use `bigdiesel-dev` for VS Code and modern-userspace work; use `diesel` for plain CentOS host shell access.

Verify both:

```
# Standard SSH
ssh diesel
cat /etc/os-release | head -2    # Should be CentOS Linux 7
exit

# Container SSH
ssh -t bigdiesel-dev
cat /etc/os-release | head -2    # Should be Ubuntu 22.04
exit
```

### 3. VS Code

Install the **Remote - SSH** extension (`ms-vscode-remote.remote-ssh`).

Open user settings JSON (`Cmd+Shift+P` → "Preferences: Open User Settings (JSON)") and add:

```json
"remote.SSH.enableRemoteCommand": false,
"remote.SSH.useLocalServer": true,
"remote.SSH.useExecServer": false
```

Then `Cmd+Shift+P` → "Remote-SSH: Connect to Host" → `bigdiesel-dev`. The first connection downloads vscode-server inside the container (~100 MB) and takes a minute or two.

Open a folder, open a terminal (``Ctrl+` ``), and you're inside Ubuntu 22.04 with modern glibc.

### 4. Claude Code

Install the CLI once, inside the container (use VS Code's integrated terminal or `ssh bigdiesel-dev`):

```
curl -fsSL https://claude.ai/install.sh | bash
claude
```

Follow the auth flow on first run. Then install the **Claude Code** VS Code extension from the marketplace — when connected to `bigdiesel-dev`, accept the prompt to install it on the remote.

---

## What lives where

- **Shared, read-only:** `/data/containers/devshell.sif` (the image), helper scripts.
- **Per-user, persists across sessions:** `~/.vscode-server/`, `~/.local/bin/claude`, `~/.claude/`, your conda envs, your code. Home is bind-mounted into the container.
- **Per-user, ephemeral:** anything `apt install`-ed inside a running container. To persist, edit `devshell.def` and rebuild.

Conda envs created on the host (CentOS, glibc 2.17) and in the container (Ubuntu, glibc 2.35) are not interchangeable. Use distinct env names for each.

---

## Common operations

**Check your instance:** `apptainer instance list` — should show `devshell` running.

**Restart your instance** (after server reboot or if things break):

```
apptainer instance stop devshell
/data/containers/start-devshell-instance.sh
```

Then reconnect VS Code.

**Get a host shell from inside the container** (sysadmin work without disconnecting): use `ssh diesel` from another terminal, or run `INSIDE_DEVSHELL=1 bash -l` to bypass the hook.

**GPUs** come through automatically (`--nv` is set in the start script). `nvidia-smi` inside the container shows the host's V100s.

---

## If something breaks

Most issues are fixed by restarting your instance and reconnecting VS Code (see above). If `ssh bigdiesel-dev` lands in CentOS instead of Ubuntu, re-run `/data/containers/setup-user.sh`. For anything else, ping Ross.

---

## Updating the image (maintainers)

```
sudo apptainer build /data/containers/devshell.sif.new /data/containers/devshell.def
sudo mv /data/containers/devshell.sif.new /data/containers/devshell.sif
```

Notify users — they'll need to `apptainer instance stop devshell` and reconnect to pick up the new image.

---

Maintainer: Ross Stewart (`rcstewart`).
