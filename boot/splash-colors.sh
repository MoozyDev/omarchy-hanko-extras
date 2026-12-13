#!/bin/bash
# Hanko — boot splash and login screen colors for a Hanko theme (Omarchy 4.6+).
#
# Omarchy writes the splash colors from the theme on every theme change
# (omarchy-theme-set-splash). For a Hanko theme this then writes the variant's
# own from its boot/plymouth.md: background `fond`, text and logo `noir`,
# errors `creme`. Omarchy lets wheel users write these without a password.
#
# Installed by `hanko boot on` as ~/.config/omarchy/hooks/theme-set.d/50-hanko-boot,
# which Omarchy runs after each theme change with the theme's name.
#
#   splash-colors.sh [theme-name]   (default: the current theme)

set -u

theme="${1:-$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null)}"
[[ $theme == hanko-* ]] || exit 0

md="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/themes/$theme/boot/plymouth.md"
[[ -f $md ]] || { echo "hanko-boot: $md absent, couleurs de démarrage inchangées" >&2; exit 0; }

color() { grep -m1 "\`$1\`" "$md" | grep -oE '#[0-9a-fA-F]{6}' | head -1 | tr -d '#' | tr 'A-F' 'a-f'; }
bg=$(color fond)
fg=$(color noir)
cream=$(grep -oE 'creme[^#]*#[0-9a-fA-F]{6}' "$md" | head -1 | grep -oE '[0-9a-fA-F]{6}$' | tr 'A-F' 'a-f')
[[ -n $bg && -n $fg ]] || { echo "hanko-boot: couleurs introuvables dans $md" >&2; exit 1; }

# background, foreground (text, field), accent (the logo), error.
exec omarchy-theme-set-splash-colors "$bg" "$fg" "$fg" "${cream:-f1e7d6}"
