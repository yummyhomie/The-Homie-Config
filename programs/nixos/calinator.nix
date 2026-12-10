{ pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.calinator.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
