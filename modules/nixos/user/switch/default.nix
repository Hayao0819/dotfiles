# Nintendo Switch (CFW) USB tools
{ pkgs, ... }:

{
  # extraRules lands in 99-local.rules, after 73-seat-late.rules turns uaccess into ACLs.
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "switch-udev-rules";
      destination = "/etc/udev/rules.d/70-switch.rules";
      text = ''
        SUBSYSTEM=="usb", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="3000", TAG+="uaccess"
      '';
    })
  ];

  environment.systemPackages = [
    pkgs.usbutils
    pkgs.sphaira-usb-export
  ];
}
