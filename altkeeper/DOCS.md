# Set up AltKeeper

## Wi-Fi on iOS 17 or later

1. Open AltKeeper from **Settings → Apps → AltKeeper → Open web UI**.
2. Connect an unlocked iPhone running iOS 17 or later to the Pi by USB and confirm trust on the iPhone. Use the AltKeeper Configuration tab to turn on `usb_pairing`, then save and restart AltKeeper. Choose **Pair device over USB** in AltKeeper. After pairing, you can turn `usb_pairing` off again and continue over Wi-Fi. [Upstream pairing guide](https://github.com/BartolomeoRusso9/altkeeper/blob/v0.6.1/docs/en/quick-start.md)
3. For an existing app, sign in with the Apple account from the team that originally signed it. With the phone on Wi-Fi, check the installed profiles and choose one app to renew. Confirm that its profile gets a later expiry before enabling automatic renewal. [Upstream renewal guide](https://github.com/BartolomeoRusso9/altkeeper/blob/v0.6.1/docs/en/accounts-and-renewals.md)

## Older iPhone and iPad models over USB

AltKeeper 0.6.1 can use the classic USB connection on devices below iOS 17, including a device running iPadOS 15. The app attempts this connection before looking for a remote pairing record. [Upstream USB transport](https://github.com/BartolomeoRusso9/altkeeper/blob/v0.6.1/src/phone.rs)

1. Enable `usb_pairing` in the AltKeeper Configuration tab, save and restart the app.
2. Connect only the target device to the Pi by USB. Unlock it and confirm trust when prompted. On the dashboard choose **Check again** to read its profiles. **Pair device over USB** creates a remote pairing record for the Wi-Fi workflow.
3. If the expected apps appear, use the account from the team that signed them and choose **Renew app** for one app. Keep the device connected and check the new expiry. A successful profile listing confirms the USB connection. Renewal still needs to be tested on that device.

## Access and account data

The dashboard is available through the Home Assistant administrator panel. AltKeeper uses the host network for local iPhone discovery and receives USB access for optional manual pairing. The package starts the dashboard with automatic USB pairing disabled. Self-contained renewals use the account credentials saved in AltKeeper. The upstream app stores saved passwords in clear text inside its private data directory. Treat app data and backups as sensitive. [Upstream security guide](https://github.com/BartolomeoRusso9/altkeeper/blob/v0.6.1/docs/en/troubleshooting-and-security.md)

Keep the certificate replacement option unchecked when installing an IPA if other apps use the same certificate. Replacing the certificate can interrupt those apps. Renewing a provisioning profile for an existing app uses the profile workflow. [Upstream settings](https://github.com/BartolomeoRusso9/altkeeper/blob/v0.6.1/docs/en/web-and-jit.md)
