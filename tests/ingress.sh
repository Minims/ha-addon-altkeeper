#!/bin/bash
set -euo pipefail

image=${1:?Pass the AltKeeper image to test}
app="altkeeper-test-$$"
network=$(docker network create --internal --subnet 172.30.32.0/23 "$app")
data=$(docker volume create)
cleanup() {
    docker rm -f "$app" >/dev/null 2>&1 || true
    docker volume rm "$data" >/dev/null
    docker network rm "$network" >/dev/null
}
trap cleanup EXIT

# Use Supervisor's source address on an isolated network with no USB devices.
ingress() {
    docker run --rm -i --network "$network" --ip 172.30.32.2 --entrypoint bash "$image" -euo pipefail
}

start() {
    docker run -d --init --network "$network" --ip 172.30.32.3 --name "$app" \
        -v "$data:/data" "$image" >/dev/null
    ingress <<'CHECK'
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 \
    -H 'X-Ingress-Path: /api/hassio_ingress/test' -D /tmp/headers http://172.30.32.3:19872/ -o /tmp/ui
grep -qi '^X-Frame-Options: SAMEORIGIN' /tmp/headers
grep -qi "^Content-Security-Policy: default-src 'none'" /tmp/headers
grep -Fq 'fetch("." + path, opt)' /tmp/ui
grep -Fq 'fetch("./api/install/inspect?' /tmp/ui
grep -Fq 'href="./favicon-32.png"' /tmp/ui
grep -Fq 'src="./apple-touch-icon.png"' /tmp/ui
curl -fsS http://172.30.32.3:19872/api/state | jq -e '
  .auto_pair.enabled == false and .auto_renew.enabled == false and
  .pairing == false and .account.present == false and .busy == false'
CHECK
    docker exec "$app" sh -ec '
        test "$(curl -sS -o /dev/null -w "%{http_code}" http://127.0.0.1:19873/)" = 401
        test "$(curl -sS -o /dev/null -w "%{http_code}" -H "X-Forwarded-For: 172.30.32.2" http://127.0.0.1:19872/)" = 403
    '
}

start
docker exec "$app" test ! -S /run/usbmuxd
ingress <<'CHECK'
url=http://172.30.32.3:19872
test "$(curl -sS -o /dev/null -w '%{http_code}' -X POST "$url/api/devices")" = 403
curl -fsS -H 'X-Requested-With: altkeeper' -H 'Content-Type: application/json' \
    -H 'Transfer-Encoding: chunked' --data '{"name":"Test profile"}' "$url/api/devices" | jq -e '.ok'
CHECK
docker exec "$app" sh -ec 'echo "{\"usb_pairing\":true}" > /data/options.json'
docker rm -f "$app" >/dev/null
start
docker exec "$app" test -S /run/usbmuxd
docker exec -i "$app" sh -e <<'CHECK'
for proc in /proc/[0-9]*/comm; do
    if IFS= read -r name < "$proc" 2>/dev/null && [ "$name" = usbmuxd ]; then
        # HAOS does not grant the usbmux user write access to root-owned USB nodes.
        awk '/^Uid:/ {found=1; if ($3!=0) exit 1} END{if (!found) exit 1}' "${proc%/comm}/status"
        exit 0
    fi
done
exit 1
CHECK
ingress <<'CHECK'
curl -fsS http://172.30.32.3:19872/api/devices | jq -e 'any(.devices[]; .name == "Test profile")'
CHECK
echo "Ingress, access restrictions, USB settings and persistent profiles OK"
