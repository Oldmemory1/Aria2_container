#!/bin/bash
set -e

SSH_PORT=${SSH_PORT:-7723}

# Start nginx
nginx -g 'daemon off;' &

# Start aria2
aria2c --conf-path=/etc/aria2/aria2.conf -D

# Start SSH
sed -i -E "s/^#?Port .*/Port $SSH_PORT/" /etc/ssh/sshd_config
/usr/sbin/sshd

exec "$@"
