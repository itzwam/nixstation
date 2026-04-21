{...}: {
  imports = [ ./g810-led.nix ];

  disabledModules = [
    "services/hardware/g810-led.nix"
  ];
}
