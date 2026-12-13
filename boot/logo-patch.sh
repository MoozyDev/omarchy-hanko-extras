#!/bin/bash
# Hanko — the Moozy symbol on the boot splash (Omarchy 4.6+).
#
# Since Omarchy 4.6 the disk-unlock screen is a Quickshell UI built into the
# initramfs, and only its .qml files are copied there: the logo is the vector
# wordmark in Logo.qml. This hides the wordmark and draws the Moozy symbol
# (logo/v1/symbole-noir) in its place, in the logo's color (the splash accent,
# which `hanko boot on` sets to the variant's black).
#
# Logo.qml is a package file (owned by root). A pacman hook re-applies this
# after each Omarchy update, before Omarchy rebuilds the boot images.
#
#   logo-patch.sh apply | restore | status

set -euo pipefail

LOGO="${HANKO_SPLASH_LOGO:-/usr/share/omarchy/default/splash/ui/Logo.qml}"
MARK="HANKO-BOOT"
# Height of the symbol, in px. The splash gives the logo a 810 x 190 box and
# puts the unlock field 40 px under it: 220 leaves 25 px above the field.
SIZE=220
PATH_D='M115.56 180.31C169.46 115.48 264.42 103.61 332.62 153.17C432.36 225.63 532.1 298.09 631.84 370.56C673.27 400.66 697.79 448.78 697.79 500C697.79 551.22 673.27 599.34 631.84 629.44C532.1 701.91 432.36 774.37 332.62 846.83C264.42 896.39 169.46 884.52 115.56 819.69C-38.52 634.41 -38.52 365.59 115.56 180.31ZM438.69 100.44C419.95 86.82 411.75 62.92 418.18 40.66C424.62 18.41 444.32 2.57 467.44 1.06C691.14 -13.54 897.22 122.54 971.64 334.01C979.72 356.95 971.77 382.47 952.09 396.77C945.28 401.72 938.46 406.67 931.65 411.62C912.37 425.62 886.27 425.62 866.99 411.62C724.22 307.89 581.46 204.17 438.69 100.44ZM898.95 565.16C917.69 551.54 942.96 551.13 962.14 564.13C981.32 577.13 990.29 600.76 984.58 623.21C925.22 856.68 707.82 1014.63 467.44 998.94C444.32 997.43 424.62 981.59 418.18 959.34C411.75 937.08 419.95 913.18 438.69 899.56C592.11 788.09 745.53 676.63 898.95 565.16Z'

die() { echo "hanko-boot: $*" >&2; exit 1; }
once() { [[ $(grep -cxF -- "$1" "$2" || true) == 1 ]]; }

apply() {
  [[ -f $LOGO ]] || die "introuvable : $LOGO (Omarchy 4.6 requis)"
  if grep -q "$MARK" "$LOGO"; then echo "hanko-boot: déjà appliqué"; return 0; fi
  once '  Repeater {' "$LOGO" || die "ancre 'Repeater' absente (Omarchy a changé le logo) — rien modifié"
  once '    model: logo.bands' "$LOGO" || die "ancre 'model: logo.bands' absente (Omarchy a changé le logo) — rien modifié"
  local tmp
  tmp=$(mktemp "${LOGO}.hanko.XXXXXX")
  awk -v mark="$MARK" -v size="$SIZE" -v d="$PATH_D" '
    $0 == "  Repeater {" {
      print "  Shape { // " mark
      print "    width: " size "; height: " size " // " mark
      print "    x: (logo.width - width) / 2; y: (logo.height - height) / 2 // " mark
      print "    preferredRendererType: Shape.CurveRenderer // " mark
      print "    ShapePath { // " mark
      print "      fillColor: logo.color; strokeColor: \"transparent\" // " mark
      print "      scale: Qt.size(" size " / 1000, " size " / 1000) // " mark
      print "      PathSvg { path: \"" d "\" } // " mark
      print "    } // " mark
      print "  } // " mark
      print
      next
    }
    # The wordmark: no bands, so nothing drawn.
    $0 == "    model: logo.bands" { print "    model: [] // " mark; next }
    { print }
  ' "$LOGO" >"$tmp"
  install -m 644 "$tmp" "$LOGO"
  rm -f "$tmp"
  echo "hanko-boot: logo Moozy appliqué"
}

restore() {
  grep -q "$MARK" "$LOGO" || { echo "hanko-boot: déjà d'origine"; return 0; }
  local tmp
  tmp=$(mktemp "${LOGO}.hanko.XXXXXX")
  awk -v mark="$MARK" '
    $0 == "    model: [] // " mark { print "    model: logo.bands"; next }
    index($0, "// " mark) { next }
    { print }
  ' "$LOGO" >"$tmp"
  install -m 644 "$tmp" "$LOGO"
  rm -f "$tmp"
  echo "hanko-boot: logo Omarchy remis"
}

case "${1:-}" in
  apply) apply ;;
  restore) restore ;;
  status)
    if [[ ! -f $LOGO ]]; then echo missing
    elif grep -q "$MARK" "$LOGO"; then echo patched
    else echo original
    fi
    ;;
  *) echo "usage: $0 apply|restore|status" >&2; exit 2 ;;
esac
