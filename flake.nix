{
  description = "Operately development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              bash
              gnumake
              docker
              docker-compose
              git
              openssl
            ];

            shellHook = ''
              ./devenv up
              _devenv_run() {
                ./devenv "$@"
                if [ $? -eq 127 ]; then
                  command "$@"
                fi
              }
              _devenv_accept_line() {
                BUFFER="_devenv_run ''${BUFFER}"
                zle .accept-line
              }
              zle -N accept-line _devenv_accept_line
            '';
          };
        });
    };
}
