# OCLP-Apple-Account-Fix
Resets stale adi.pb that causes apple account sign-in errors 

# Apple Account Authentication Reset

## Purpose
Fixes a suspected stale Apple device authentication provisioning file associated with native macOS sign-in error `-22410` (`selected protocol key missing`). Successfully used on my MacPro5,1 running macOS Sequoia 15.8.3 with OpenCoreLegacyPatcher.

## Usage
Open Terminal, cd to the files directory and run:

sudo ./reset-apple-account.sh

When complete, sign in through the App Store. Return to System Settings to sign in to iCloud if needed.

## What it does
- Closes System Settings and the App Store.
- Moves `/var/db/fpsd/adi/adi.pb` into a uniquely named, protected backup directory alongside the original file.
- Restarts `com.apple.adid`, `com.apple.akd`, and `com.apple.appleaccountd`.
- Reopens the App Store so macOS can provision authentication again.

## Notes
- Run only if the authentication problem returns; administrator privileges are required.
- May require reauthentication with Apple services.
- Does not intentionally modify the Keychain, Apple Account password, OpenCore configuration, or root patches.
- The script prints the backup location. Keep the backup if troubleshooting is necessary.
- This is an unofficial repair for the observed error, not a universal Apple Account fix. 
