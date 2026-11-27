#!/bin/bash
# Reset Apple device authentication provisioning (error -22410).
# Run only when needed; does not reset your Apple Account password.
set -euo pipefail
if [[ $EUID -ne 0 ]]; then
  echo "Run: sudo /bin/bash \"$0\"" >&2
  exit 1
fi
uid=$(/usr/bin/stat -f %u /dev/console)
if [[ "$uid" -lt 500 ]]; then
  echo "No logged-in desktop user found." >&2
  exit 1
fi
p=/var/db/fpsd/adi/adi.pb
if [[ ! -f "$p" || -L "$p" ]]; then
  echo "Expected provisioning file missing or not a regular file: $p" >&2
  exit 1
fi
echo "This resets device authentication and may require signing in again."
read -r -p "Proceed? [y/N] " answer
[[ "$answer" == [yY] || "$answer" == [yY][eE][sS] ]] || exit 0
backup=$(/usr/bin/mktemp -d /var/db/fpsd/adi/.reset-backup.XXXXXXXX)
/bin/chmod 700 "$backup"
/usr/bin/pkill -u "$uid" -x 'App Store' || true
/usr/bin/pkill -u "$uid" -x 'System Settings' || true
/bin/mv "$p" "$backup/adi.pb"
echo "Original saved to $backup/adi.pb"
for service in system/com.apple.adid "gui/$uid/com.apple.akd" "gui/$uid/com.apple.appleaccountd"; do
  if ! /bin/launchctl kickstart -k "$service"; then
    echo "Failed to restart $service. Backup retained: $backup/adi.pb" >&2
    exit 1
  fi
done
echo "Reset complete. Sign in again through the App Store."
/bin/launchctl asuser "$uid" /usr/bin/open -a 'App Store' || true
