# GlobalProtect on XPS9350

XPS9350 imports `inputs.gpgui-free.nixosModules.default` and enables
`programs.gpgui-free.enable`. The module lives in
[MaebashiRamens/gpgui-free](https://github.com/MaebashiRamens/gpgui-free).
It builds [GlobalProtect-openconnect](https://github.com/yuezk/GlobalProtect-openconnect)
2.5.4 with `bin/gpgui` replaced by gpgui-free, disables the GUI download helper,
and enables polkit for the VPN service. Both packages use the system's Nixpkgs.
The backend is pinned to 2.5.4 because GlobalProtect 3.x uses a different
credential protocol from the one currently implemented in gpgui-free.

Apply the configuration with:

```sh
sudo nixos-rebuild switch --flake .#XPS9350
```

Launch **GlobalProtect (gpgui-free)** from the application menu, or use:

```sh
gpclient launch-gui
```

The launcher starts the service and supplies the GUI's API key. Running
`gpgui-free` directly does not perform this initialization.
The GUI is experimental; validate authentication and connectivity against
your actual VPN gateway after applying the configuration.

The flake lock pins both projects. To update the integration:

```sh
nix flake update gpgui-free --extra-experimental-features 'nix-command flakes pipe-operators'
```
