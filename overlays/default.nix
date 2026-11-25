{ inputs, ... }:
{
  additions =
    final: _prev:
    import ../pkgs {
      inherit (final) pkgs;
    };

  modifications =
    final: prev:
    let
      patchGnomeExtension =
        {
          extension,
          patches,
        }:
        extension.overrideAttrs (oldAttrs: {
          postInstall = (oldAttrs.postInstall or "") + ''
            ${
              patches
              |> builtins.map (
                { file, replacements }:
                replacements
                |> builtins.map (r: ''
                  substituteInPlace "$out/share/gnome-shell/extensions/${extension.extensionUuid}/${file}" \
                    --replace-fail "${r.from}" "${r.to}"
                '')
                |> builtins.concatStringsSep "\n"
              )
              |> builtins.concatStringsSep "\n"
            }
          '';
        });
    in
    {
      gnomeExtensions = prev.gnomeExtensions // {
        disable-3-finger-gestures-redux = patchGnomeExtension {
          extension = prev.gnomeExtensions.disable-3-finger-gestures-redux;
          patches = [
            {
              file = "extension.js";
              replacements = [
                {
                  from = "Main.overview._swipeTracker._touchpadGesture,";
                  to = "// Main.overview._swipeTracker._touchpadGesture,";
                }
                {
                  from = "Main.wm._workspaceAnimation._swipeTracker._touchpadGesture,";
                  to = "// Main.wm._workspaceAnimation._swipeTracker._touchpadGesture,";
                }
                {
                  from = "Main.overview._overview._controls._workspacesDisplay._swipeTracker._touchpadGesture,";
                  to = "// Main.overview._overview._controls._workspacesDisplay._swipeTracker._touchpadGesture,";
                }
                {
                  from = "Main.overview._overview._controls._appDisplay._swipeTracker._touchpadGesture,";
                  to = "Main.overview._overview._controls._appDisplay._swipeTracker._touchpadGesture,";
                }
              ];
            }
          ];
        };
      };

      ghidrust = final.unstable.ghidra.passthru.buildGhidraExtension {
        pname = "ghidrust";
        version = "unstable-2024-05-19";

        src = final.fetchFromGitHub {
          owner = "DMaroo";
          repo = "GhidRust";
          rev = "a4c5ebeee4c7506c29191fc5be9fc0cda9934952";
          hash = "sha256-LKbj1qOeMdiEoe9DTjwHQ6qQUv33ExUReEZ3xEyE7Cw=";
        };

        postPatch = ''
          substituteInPlace src/main/java/ghidrust/analyzer/RustStdAnalyzer.java \
            --replace-fail 'monitor.checkCanceled();' 'monitor.checkCancelled();'
        '';

        meta = {
          description = "Rust binary analysis extension for Ghidra";
          homepage = "https://github.com/DMaroo/GhidRust";
          license = final.lib.licenses.asl20;
        };
      };

      ghidra = final.unstable.ghidra.withExtensions (_: [
        final.ghidrust
      ]);
    };

  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config = {
        allowUnfree = true;
        allowUnsupportedSystem = true;
      };
    };
  };

  os-prober-fix = _final: prev: {
    os-prober = prev.os-prober.overrideAttrs (oldAttrs: {
      postPatch = (oldAttrs.postPatch or "") + ''
        substituteInPlace common.sh \
          --replace-fail 'lsblk --nodeps --noheading --output FSTYPE -- "$1"' \
                         'lsblk --nodeps --noheading --output FSTYPE -- "$1" 2>/dev/null'
      '';
    });
  };

  ipu7-packages =
    final: _prev:
    let
      ipu7-pkgs = import inputs.nixpkgs-ipu7 {
        system = final.stdenv.hostPlatform.system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      inherit (ipu7-pkgs)
        ipu7-camera-bins
        ipu7x-camera-hal
        ipu75xa-camera-hal
        ;
      # icamerasrc is in gst_all_1 namespace
      inherit (ipu7-pkgs.gst_all_1)
        icamerasrc-ipu7x
        icamerasrc-ipu75xa
        ;
      # ipu7-drivers out-of-tree kernel module (required for icamerasrc)
      # The in-tree module (kernel 6.17+) crashes with icamerasrc
      linuxPackages_ipu7 = ipu7-pkgs.linuxPackages;
    };
}
