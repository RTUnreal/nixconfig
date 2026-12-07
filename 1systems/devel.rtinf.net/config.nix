{
  config,
  pkgs,
  selflib,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./../../2configs/devel/forge.nix
    # TODO: remove, bcs deprecated
    # ./../../2configs/devel/buildbot.nix
    ./../../2configs/devel/cache.nix
    ./../../2configs/rtinf-net.nix
  ];
  rtinf = {
    base.systemType = "server";
    dirtickvpn.interfaces = {
      panopticon = {
        privateKeyFile = "/var/lib/wireguard/panopticon-pk";
      };
    };
    panopticon = {
      meta = selflib.panopticon;
    };
  };

  networking.firewall.interfaces."panopticon".allowedTCPPorts = [
    config.services.prometheus.exporters.node.port
    config.services.forgejo.settings.server.HTTP_PORT
  ];

  # Use the GRUB 2 boot loader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda"; # or "nodev" for efi only

  networking = {
    hostName = "devel"; # Define your hostname.
    domain = "rtinf.net";
  };

  services.postgresql.package = pkgs.postgresql_17;
  # environment.systemPackages = [
  #   (pkgs.writeScriptBin "upgrade-pg-cluster" ''
  #     set -eux
  #     # XXX it's perhaps advisable to stop all services that depend on postgresql
  #     systemctl stop postgresql

  #     # XXX replace `<new version>` with the psqlSchema here
  #     export NEWDATA="/var/lib/postgresql/18"

  #     # XXX specify the postgresql package you'd like to upgrade to
  #     export NEWBIN="${pkgs.postgresql_18}/bin"

  #     export OLDDATA="${config.services.postgresql.dataDir}"
  #     export OLDBIN="${config.services.postgresql.package}/bin"

  #     install -d -m 0700 -o postgres -g postgres "$NEWDATA"
  #     cd "$NEWDATA"
  #     sudo -u postgres $NEWBIN/initdb -D "$NEWDATA"

  #     sudo -u postgres $NEWBIN/pg_upgrade \
  #       --old-datadir "$OLDDATA" --new-datadir "$NEWDATA" \
  #       --old-bindir $OLDBIN --new-bindir $NEWBIN \
  #       "$@"
  #   '')
  # ];

  # List services that you want to enable:
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
  };
  security.acme.acceptTerms = true;
  security.acme.defaults.email = "unreal@rtinf.net";

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  #system.copySystemConfiguration = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
