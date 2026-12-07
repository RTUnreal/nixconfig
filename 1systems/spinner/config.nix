{
  config,
  pkgs,
  selflib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./retiolum-cfg.nix
    ../../2configs/nvidia-prime.nix
    ../../2configs/alexandria.nix
    ../../2configs/wanze.nix
    ../../2configs/trail.nix
    ../../2configs/grafana-json-api.nix
    ../../2configs/ghidra.nix
    ../../2configs/neko
  ];
  rtinf = {
    base = {
      systemType = "server";
      laptopServer = {
        buildinDisplayName = "intel_backlight";
      };
    };
    virtualisation.enable = true;
    magnet = {
      enable = true;
      openFirewall = true;
    };
    misc = {
      bluetooth = true;
      docker = true;
      wacom = true;
    };
    dirtickvpn = {
      interfaces = {
        wg0 = {
          meta = selflib.homevpn;
          privateKeyFile = "/var/lib/wireguard/private";
        };
        panopticon = {
          privateKeyFile = "/var/lib/wireguard/panopticon-pk";
        };
      };
      egressInterfaceName = "enp2s0f1";
    };
    flix = {
      enable = true;
      magnet = {
        wgConfPath = "/root/airvpn.conf";
      };
    };
    panopticon = {
      meta = selflib.panopticon;
      scrapper.enable = true;
    };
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

  services.grafana = {
    enable = true;
    settings = {
      security.secret_key = "SW2YcwTIb9zpOOhoPsMm";
      server = {
        http_addr = "0.0.0.0";
      };
      "auth.anonymous" = {
        enabled = true;
        org_name = "Main Org.";
        #hide_version = true;
      };
    };
  };

  networking = {
    firewall = {
      allowedTCPPorts = [
        3000
        8888
        9997
      ];
    };

    wireguard.interfaces.wg0.generatePrivateKeyFile = true;
  };

  users.users.${config.services.jellyfin.user}.extraGroups = [ config.rtinf.magnet.group ];

  hardware.enableRedistributableFirmware = true;
  hardware.nvidia.open = false;

  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/disk/by-path/pci-0000:00:17.0-ata-3.0";
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "spinner";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
