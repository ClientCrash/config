#!/usr/bin/env bash
# Renders the bitmaps for the boot/unlock screens (plymouth + hyprlock)
# with ImageMagick. Called from theme/default.nix; inputs come from env vars:
#   UI_FONT DISPLAY_FONT  font files (Departure Mono, Oxanium ExtraBold)
#   USERNAME NODE RELEASE  text shown on the unlock screen
#   out                   output directory
set -euo pipefail

VOID='#111111' PANEL='#242424' EDGE='#333333' BONE='#EBECE8' ASH='#7A7A7A'
ORANGE='#FF5500' BURNT='#CC3D00' RED='#E62E25' PHOSPHOR='#D8F3DC'
SNOW=$'' # nix snowflake (nerd font)

mkdir -p "$out/plymouth"
cd "$out"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

# white things on black get a tight greenish phosphor halo
glow() { magick "$1" \( +clone -background "$PHOSPHOR" -shadow 30x5+0+0 \) +swap \
  -background none -layers merge +repage "$1"; }

text() { # text <file> <font> <size> <color> <kerning> <string>
  magick -background none -fill "$4" -font "$2" -pointsize "$3" -kerning "$5" label:"$6" -trim +repage "$1"
}

pill() { # black tag with bone text, like the reference's micro-labels
  magick -background "$VOID" -fill "$BONE" -font "$UI_FONT" -pointsize 20 -kerning 3 label:"$2" \
    -trim +repage -bordercolor "$VOID" -border 12x8 "$1"
}

# ---------------------------------------------------------------- plymouth
p=plymouth
for c in VOID BONE ORANGE BURNT RED ASH EDGE; do magick -size 4x4 "xc:${!c}" "$p/px-${c,,}.png"; done

text "$p/logo.png" "$UI_FONT" 220 "$BONE" 0 "$SNOW"; glow "$p/logo.png"
text "$p/title.png" "$DISPLAY_FONT" 120 "$BONE" 14 "NIXOS"; glow "$p/title.png"

# giant rotated title that sits against the seam of the split screen
text "$p/vtitle.png" "$DISPLAY_FONT" 330 "$BONE" 24 "NIXOS"
magick "$p/vtitle.png" -rotate -90 "$p/vtitle.png"; glow "$p/vtitle.png"

# one cycle of the vertical ticker; the script stacks copies and scrolls them
text "$p/ticker.png" "$UI_FONT" 30 "$BONE" 4 "SIGNAL  →  DECRYPT  →  MOUNT  →  BOOT  →  "
magick "$p/ticker.png" -background none -gravity west -extent "%[fx:w+60]x%[h]" \
  -rotate -90 "$p/ticker.png"

pill "$p/pill-user.png" "USER"
pill "$p/pill-pass.png" "PASSPHRASE"
pill "$p/pill-node.png" "NODE"
text "$p/val-user.png" "$UI_FONT" 24 "$BONE" 3 "$USERNAME"
text "$p/val-node.png" "$UI_FONT" 24 "$BONE" 3 "$NODE"
magick -size 560x50 "xc:$VOID" -fill "$BONE" -font "$UI_FONT" -pointsize 22 -kerning 6 \
  -gravity center -annotate -10+0 "DECRYPT" -fill "$ORANGE" -draw "polygon 520,17 534,25 520,33" "$p/bar.png"
magick -size 560x50 "xc:$VOID" -fill "$BONE" -font "$UI_FONT" -pointsize 22 -kerning 6 \
  -gravity center -annotate -10+0 "UNLOCK" -fill "$ORANGE" -draw "polygon 520,17 534,25 520,33" "$p/bar-unlock.png"
magick -size 12x26 "xc:$BONE" "$p/bullet.png"
text "$p/footer.png" "$UI_FONT" 14 "$VOID" 3 "NIXOS $RELEASE  //  SYS.SECURE"
text "$p/denied.png" "$UI_FONT" 16 "$VOID" 3 "ACCESS DENIED"

# breach-style banner: black strip, red text, hazard triangles
seg="$T/seg.png"
magick -background "$VOID" -fill "$RED" -font "$DISPLAY_FONT" -pointsize 56 -kerning 6 \
  label:"ACCESS DENIED" -trim +repage "$seg"
sw=$(magick identify -format %w "$seg")
magick "$seg" -background "$VOID" -gravity west -extent "$((sw + 150))x96" \
  -fill "$RED" -draw "polygon $((sw + 45)),70 $((sw + 75)),22 $((sw + 105)),70" \
  -fill "$VOID" -draw "rectangle $((sw + 73)),38 $((sw + 77)),56 rectangle $((sw + 73)),61 $((sw + 77)),65" \
  -bordercolor "$VOID" -border 30x0 "$seg"
magick "$seg" "$seg" "$seg" "$seg" "$seg" +append -crop 3840x96+0+0 +repage "$p/banner.png"
