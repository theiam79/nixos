{ ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      ...
    }:
    let
      languages = {
        java = {
          packages = with pkgs; [
            jdk25
            maven
            gradle_9
          ];
          env.JAVA_HOME = "${pkgs.jdk25.home}";
        };

        python = {
          packages = with pkgs; [
            python3
            uv
          ];
          env = {
            UV_PYTHON_PREFERENCE = "only-system";
            LD_LIBRARY_PATH = lib.makeLibraryPath [
              pkgs.stdenv.cc.cc
              pkgs.zlib
            ];
          };
        };

        rust = {
          packages = with pkgs; [
            cargo
            rustc
            clippy
            rustfmt
            rust-analyzer
            pkg-config
            openssl
          ];
          env.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
        };
      };

      combinations = lib.foldr (name: rest: [ [ name ] ] ++ map (names: [ name ] ++ names) rest ++ rest) [
      ] (lib.attrNames languages);

      shellFor =
        names:
        pkgs.mkShell {
          packages = lib.concatMap (name: languages.${name}.packages) names;
          env = lib.mergeAttrsList (map (name: languages.${name}.env) names);
        };
    in
    {
      devShells = lib.listToAttrs (
        map (names: lib.nameValuePair (lib.concatStringsSep "-" names) (shellFor names)) combinations
      );
    };
}
