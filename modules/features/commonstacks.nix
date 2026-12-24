{ ... }:
{
  flake.homeModules.commonstacks =
    { pkgs, ... }:
    let
      commonstacks = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "commonstacks";
        version = "0.1.35";

        src = pkgs.fetchurl {
          url = "https://releases.commonstacks.com/v${finalAttrs.version}/CommonStacks_${finalAttrs.version}_amd64.deb";
          hash = "sha256-qgrqOY/2XAmgH3uPdD8y9hPkbPwOFyKjJ9qAHdE5ezM=";
        };

        nativeBuildInputs = with pkgs; [
          dpkg
          autoPatchelfHook
          wrapGAppsHook3
        ];

        buildInputs = with pkgs; [
          webkitgtk_4_1
          gtk3
          libsoup_3
          glib-networking
          openssl
        ];

        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r usr/* $out/
          mv "$out/share/applications/Common Stacks.desktop" $out/share/applications/commonstacks.desktop
          substituteInPlace $out/share/applications/commonstacks.desktop \
            --replace-fail 'Categories=' 'Categories=Office;Viewer;'
          runHook postInstall
        '';

        meta = {
          description = "Local-first OPDS storefront";
          homepage = "https://commonstacks.com";
          sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
          platforms = [ "x86_64-linux" ];
          mainProgram = "CommonStacks";
        };
      });
    in
    {
      home.packages = [ commonstacks ];
    };
}
