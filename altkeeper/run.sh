#!/bin/bash
set -euo pipefail

umask 077
usb=false
if [[ -f /data/options.json ]]; then
    usb=$(jq -r '.usb_pairing == true' /data/options.json)
fi
if [[ "$usb" == true ]]; then
    install -d -m 0700 -o root -g root /data/lockdown
    # HAOS passes root-owned USB nodes through without applying Debian's udev rules.
    usbmuxd --foreground &
else
    export ALTKEEPER_NO_USB=1
fi

# Ingress authenticates the user. Protect the host's loopback listener with a per-boot PIN.
pin=$(openssl rand -hex 32)
basic=$(printf 'ingress:%s' "$pin" | openssl base64 -A)
printf 'proxy_set_header Authorization "Basic %s";\n' "$basic" > /run/altkeeper-auth.conf
ALTKEEPER_WEB_PIN="$pin" altkeeper serve --bind 127.0.0.1:19873 &
unset pin basic
nginx -g 'daemon off;' &
wait -n
exit 1
