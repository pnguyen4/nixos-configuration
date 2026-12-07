{ config, pkgs, ... }:

{
  # Enable Flakes
  nix = {
    package = pkgs.nixVersions.stable;
    settings.experimental-features = [ "nix-command" "flakes" ];
    settings.download-buffer-size = 524288000;
  };

  # Automatic Garbage Collection of Nix Store
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Save Space by Optimizing the Store (hardlink identical files)
  nix.settings.auto-optimise-store = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # NTFS support via FUSE
  boot.supportedFilesystems = [ "ntfs" ];

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "dvorak";
  };

  # Configure X Server and Window Manager
  services.xserver = {
    enable = true;
    # Configure keymap in X11
    xkb.layout = "us,us";
    xkb.variant = "dvorak,";   # preferred laptop setting
    # xkb.variant = ",dvorak";     # preferred desktop setting
    # No more screen tearing!
    deviceSection = ''
      Option "TearFree" "true"
    '';
    # Use home manager to configure window manager
    desktopManager.session = [
      {
        manage = "desktop";
        name = "home-manager";
        start = ''
          ${pkgs.runtimeShell} $HOME/.xsession &
          waitPID=$!
        '';
      }
    ];
    desktopManager.wallpaper.mode = "scale";
    # Allows localectl to find keyboard definitions in /usr/share/X11/xkb
    exportConfiguration = true;
  };

  # XScreensaver and Screen Locking Settings
  # Using the NixOS module (unlike home-manager's) installs the setuid xscreensaver-auth wrapper and the xscreensaver PAM service that unlocking needs.
  services.xscreensaver.enable = true;
  # The NixOS module has no settings option; xscreensaver reads these as X resources. Time units are minutes
  services.xserver.displayManager.sessionCommands = ''
    ${pkgs.xrdb}/bin/xrdb -merge <<EOF
    xscreensaver.cycle: 5
    xscreensaver.lock: true
    xscreensaver.lockTimeout: 120
    xscreensaver.timeout: 60
    EOF
  '';

    # This just handles all the dbus and systemd stuff automatically
  services.displayManager.gdm.enable = true;
  services.displayManager.defaultSession = "home-manager";

  # Enable CUPS to print documents
  services.printing = {
    enable = true;
    drivers = [ pkgs.gutenprint ];
    # pkgs.hplipWithPlugin ];
  };

  # Zeroconf Service to Locate Printer
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  # Enable sound.
  # services.pulseaudio = {
  #   enable = true;
  #   support32Bit = true;
  #   extraConfig = ''
  #     load-module module-udev-detect tsched=0
  #   '';
  #   daemon.config = {
  #     default-sample-rate = 48000;
  #     alternate-sample-rate = 48000;
  #   };
  # };
  security.rtkit.enable = true;  # real-time scheduling for PipeWire
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Ricing
  programs.dconf.enable = true;
  fonts.packages = with pkgs; [
    # DejaVu fonts are already installed
    emacs-all-the-icons-fonts
    ibm-plex                                                 # has my favorite serif font
    iosevka-bin                                              # primary programming font
    (iosevka-bin.override { variant = "SGr-IosevkaSlab"; })  # secondary programming font
    # nerdfonts
    noto-fonts-cjk-sans                                      # for asian languages
    noto-fonts                                               # for unicode coverage
    # symbola                                                # for more unicode coverage
    terminus_font                                            # good bitmap font
  ];

  # Sorry Stallman Senpai
  nixpkgs.config.allowUnfree = true;

  # Security Settings
  # security.protectKernelImage = true; # turned off because it disables hibernate
  security.pam.services.gdm.enableGnomeKeyring = true;
  services.gnome.gnome-keyring.enable = true;

  services.acpid.enable = true;

  xdg.mime.defaultApplications = {
    "inode/directory" = "thunar.desktop";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "21.05"; # Did you read the comment?
}
