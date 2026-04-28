#!/bin/bash
# Start the per-user devshell instance if not already running
if ! apptainer instance list 2>/dev/null | awk 'NR>1 {print $1}' | grep -qx devshell; then
    apptainer instance start \
        -B /home/$USER \
        -B /data \
        --nv \
        /data/containers/devshell.sif \
        devshell
fi
