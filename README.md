# AltKeeper for Home Assistant

Run AltKeeper 0.6.1 on Home Assistant OS with ARM64. Open its dashboard through Home Assistant Ingress to manage signing and provisioning profiles. Use Wi-Fi remote pairing on iOS 17 or later. For older devices such as an iPad on iPadOS 15, try the [direct USB connection](altkeeper/DOCS.md#older-iphone-and-ipad-models-over-usb). The image verifies and uses the official upstream ARM64 executable. [AltKeeper v0.6.1](https://github.com/BartolomeoRusso9/altkeeper/releases/tag/v0.6.1)

See [setup and pairing](altkeeper/DOCS.md) for the first renewal.

## Install from the app store

Add `https://github.com/Minims/ha-addon-altkeeper` under **Settings → Apps → Install app → Repositories**. Install and start **AltKeeper**, then open its web interface.

## Local installation

Copy the `altkeeper` folder into your Home Assistant `local_apps` share. Remove the `image` entry from the copied `config.yaml` so Supervisor builds from the Dockerfile. Reload the app store, install AltKeeper from **Local apps**, then open its web interface. [Home Assistant app testing guide](https://contributors.home-assistant.io/apps/guides/testing/)
