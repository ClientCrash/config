# cosm: the desktop theme. Palette, fonts and the generated bitmaps live here;
# every module that draws something does `theme = import ../theme { inherit pkgs; }`.
#
# Look: opaque near-black panels, bone-white text, one safety-orange accent,
# zero rounding, zero blur, all-caps monospace, mechanical snap animations.
{ pkgs }:
let
  inherit (pkgs) lib;

  username = "noah";
  hostName = "nixos";
  release = lib.trivial.release;

  # Oxanium (OFL) for big display type, pinned to an upstream commit
  oxaniumRev = "a8f39e0c71186190027a093e9001459410192d1e";
  oxaniumFile = weight: sha256: pkgs.fetchurl {
    name = "Oxanium-${weight}.ttf";
    url = "https://raw.githubusercontent.com/sevmeyer/oxanium/${oxaniumRev}/fonts/ttf/Oxanium-${weight}.ttf";
    inherit sha256;
  };
  oxaniumExtraBold = oxaniumFile "ExtraBold" "1ii6r7h0zcdhcvhhr1hh89knja3mpnbz5kglpp3i7lb9dam5cazf";
  oxaniumSemiBold = oxaniumFile "SemiBold" "1p1wfd5f2lwhb3af0ri05h0hlmb06cwxdxddcqhibc37xv27xmz2";
  oxanium = pkgs.runCommand "oxanium-font" { } ''
    install -Dm644 ${oxaniumExtraBold} $out/share/fonts/truetype/Oxanium-ExtraBold.ttf
    install -Dm644 ${oxaniumSemiBold} $out/share/fonts/truetype/Oxanium-SemiBold.ttf
  '';

  departure = pkgs.nerd-fonts.departure-mono;
  departureFile = "${departure}/share/fonts/opentype/NerdFonts/DepartureMono/DepartureMonoNerdFontMono-Regular.otf";

  node = lib.toUpper hostName;
in
rec {
  inherit username hostName release;

  # hex without '#'; use c.x for "#rrggbb" and rgba.x for hyprland-style
  hex = {
    void = "111111"; # background
    panel = "242424"; # surfaces
    edge = "333333"; # inactive borders, rules
    bone = "EBECE8"; # primary text
    dim = "BDBDB8"; # secondary text
    ash = "7A7A7A"; # muted labels
    orange = "FF5500"; # the accent
    burnt = "CC3D00"; # fields on orange, subtle borders
    red = "E62E25"; # errors
    phosphor = "D8F3DC"; # glow
    green = "9BBF85";
    amber = "FFB000";
    steel = "7A9CB8";
    teal = "8FB8B0";
  };
  c = lib.mapAttrs (_: v: "#${v}") hex;
  rgba = lib.mapAttrs (_: v: "rgba(${v}ff)") hex;

  font = {
    ui = "DepartureMono Nerd Font"; # bar, launcher, notifications, lock
    display = "Oxanium"; # big type
    mono = "JetBrainsMono Nerd Font"; # terminal and editor
  };
  fontPackages = [ departure oxanium pkgs.nerd-fonts.jetbrains-mono ];
  uiFontFile = departureFile;

  # bitmaps for the boot unlock screen and hyprlock (plymouth/*.png)
  assets = pkgs.runCommand "cosm-assets"
    {
      nativeBuildInputs = [ pkgs.imagemagick ];
      UI_FONT = departureFile;
      DISPLAY_FONT = oxaniumExtraBold;
      USERNAME = lib.toUpper username;
      NODE = "${node} // CRYPTROOT";
      RELEASE = release;
    } ''
    bash ${./render.sh}
  '';

  plymouth = { kernel }: pkgs.runCommand "plymouth-theme-cosm" { } ''
    d=$out/share/plymouth/themes/cosm
    mkdir -p $d
    cp ${assets}/plymouth/*.png $d/
    substitute ${./plymouth/cosm.script} $d/cosm.script \
      --replace-fail @RELEASE@ ${lib.escapeShellArg release} \
      --replace-fail @NODE@ ${lib.escapeShellArg node} \
      --replace-fail @KERNEL@ ${lib.escapeShellArg kernel}
    cat > $d/cosm.plymouth <<EOF
    [Plymouth Theme]
    Name=cosm
    Description=boot log and split-screen disk unlock
    ModuleName=script

    [script]
    ImageDir=$d
    ScriptFile=$d/cosm.script
    EOF
  '';
}
