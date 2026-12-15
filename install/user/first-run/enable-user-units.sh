#!/bin/bash

# Enable and start the user units available in this deployment. Some
# configuration-only deployments omit optional units; those are skipped.
# Runs at first-run rather
# than at finalize-user time because the user manager isn't live during the
# ISO chroot — by first-run, the Hyprland/uwsm session is up and enabling with
# `--no-reload`, followed by a single `daemon-reload` and per-unit `start`,
# writes the .wants symlinks and starts the services in the first session
# without reloading the user manager once per unit. ConditionPath* in the unit
# files keep the enabled units inert on hardware they don't apply to.

set -euo pipefail

omarchy-input-method configure --defaults || echo "Input method defaults deferred; run omarchy setup input after login." >&2

# Enable one at a time without reloading on every call: given a list, systemctl
# enables none of it when it cannot find one unit, while 8 separate reloads
# stall the user manager during first-login startup.
units=(
  bt-agent.service
  owed.service
  omarchy-recover-internal-monitor.service
  omarchy-sleep-lock.service
  omarchy-migrate-notify.service
  omarchy-boot-notify.service
  omarchy-fcitx5.service
  omarchy-crash-watch.service
  omarchy-clock-resync.timer
)

failed=0
enabled=()
for unit in "${units[@]}"; do
  if systemctl --user enable --no-reload "$unit"; then
    enabled+=("$unit")
  else
    failed=1
  fi
done

systemctl --user daemon-reload

# One at a time: given a list, systemctl enables none of it when it cannot find
# one unit, and that should not cost the session its bluetooth agent as well.
failed=0
for unit in \
  bt-agent.service \
  owed.service \
  omarchy-recover-internal-monitor.service \
  omarchy-sleep-lock.service \
  omarchy-migrate-notify.service \
  omarchy-fcitx5.service \
  omarchy-crash-watch.service; do
  if ! systemctl --user cat "$unit" >/dev/null 2>&1; then
    continue
  fi
  systemctl --user enable --now "$unit" || failed=1
done

owe_theme_hook="${OMARCHY_OWE_THEME_HOOK:-/usr/share/owe/10-owe-sync}"
if [[ -e $owe_theme_hook ]]; then
  omarchy-hook-install theme-set "$owe_theme_hook" || failed=1
fi
exit "$failed"
