# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, inputs, lib, vars, ... }:
  # this is for sddm themes 
  let 
  unstable = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };

  sddm-astronaut = pkgs.sddm-astronaut.override {
    embeddedTheme = "pixel_sakura";  # or any other theme

  themeConfig = {
      Font = "JetBrains Mono";
    };
};

  # TLP, Power Configure
  cfg = config.custom;
  in
  {
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];
    
    config = {
    #TLP Config
    powerManagement.powertop.enable = false; # enable powertop auto tuning on startup.
    services.system76-scheduler.settings.cfsProfiles.enable = true; # Better scheduling for CPU cycles - thanks System76!!!
    services.thermald.enable = true; # Enable thermald, the temperature management daemon. (only necessary if on Intel CPUs)
    services.power-profiles-daemon.enable = false; # Disable GNOMEs power management
    services.tlp = {
      enable = true; # Enable TLP (better than gnomes internal power manager)
      settings = {
        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;
	CPU_BOOST_ON_SAV = 0;

        CPU_HWP_DYN_BOOST_ON_AC = 1;
        CPU_HWP_DYN_BOOST_ON_BAT = 1;
	CPU_HWP_DYN_BOOST_ON_SAV = 0;

        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
	CPU_SCALING_GOVERNOR_ON_SAV = "powersave";

        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
	CPU_ENERGY_PERF_POLICY_ON_SAV = "power";

        PLATFORM_PROFILE_ON_AC = "performance";
        PLATFORM_PROFILE_ON_BAT = "balanced";
	PLATFORM_PROFILE_ON_SAV = "low-power";

	CPU_MAX_PERF_ON_SAV = 30;
        CPU_MAX_PERF_ON_BAT = 100;
        CPU_MAX_PERF_ON_AC = 100;

        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 81; 
        };
    };

  # sddm-astronaut-theme
  services.displayManager.sddm = {
    enable = true;
    theme = "sddm-astronaut-theme";
    wayland.enable = true;
    extraPackages = with pkgs; [
      kdePackages.qtmultimedia # Required for video backgrounds/audio
    ];
  };

  # Use the systemd-boot EFI boot loader.
  #boot.loader.systemd-boot.enable = true;
  #boot.loader.efi.canTouchEfiVariables = true;
  boot.loader = {
  efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot";
  };

  systemd-boot.enable = false;

  grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
  };
};

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "origami"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.dns = "none";
  #networking.dhcpcd.enable = false;
  networking.nameservers = [
  "1.1.1.1"
  "1.0.0.1"
  "8.8.8.8"
  "8.8.4.4"
  ];

  # Set your time zone.
  time.timeZone = "Asia/Makassar";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Input Method (Fcitx5 + Mozc Japanese)
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
      kdePackages.fcitx5-qt
    ];
  };

  # Enable the GNOME Desktop Environment.
  #services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };
  
  # Flatpak
  services.flatpak.enable = true;

  # Niri
  programs.niri.enable = true;

  # Dux Shell
  programs.dank-material-shell.enable = true;
  
  # fish shell
  programs.fish.enable = true;

  # TLP-PD
  services.tlp.pd.enable = true;

  # Ollama
  #services.ollama.enable = true;

  # Hermes
  services.hermes-agent = {
  enable = true;
  addToSystemPackages = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."asterlusnce" = {
    isNormalUser = true;
    description = "asterlusnce";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
    #  thunderbird
     neovim
     btop
     librewolf
     cmake
     spotify
     discord
     xwayland
     xwayland-satellite
     fastfetch
     git
     gcc
     gdb
     mpv
     python3
     gnome-extension-manager
     ghostty
     libreoffice
     appimage-run
     fuzzel
     ollama-cuda
     playerctl
    ];
  };

  # Disable doc generation globally (avoids broken python3.14-doc sphinx build in nixos-26.11)
  documentation.doc.enable = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
   environment.systemPackages = with pkgs; [
     vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
     wget
     brightnessctl
     sddm-astronaut
     pkgs.obsidian
     pkgs.bluetuith
     pkgs.vscode
     pkgs.anki-bin
     pkgs.lm_sensors
     pkgs.gum
     pkgs.obs-studio
     pkgs.starship
     
    # Run Force Nvidia to Minecraft
    (pkgs.writeShellScriptBin "nvidia-offload-max" ''
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    export __VK_LAYER_NV_optimus=NVIDIA_only
    export OGL_DEDICATED_HW_STATE_PER_CONTEXT=ENABLE_ROBUST_ACCESS
    export SDL_VIDEODRIVER=x11
    exec "$@"
  '')
   ];  
   
# GNOME-keyring 
  #services.gnome.gnome-keyring.enable = true;
  #security.pam.services.sddm.enableGnomeKeyring = true;
  
# zram swap configuration (higher priority so compressed RAM is used first)
  zramSwap = {
  enable = true;
  algorithm = "zstd";
  memoryPercent = 100;
  priority = 100;
  };

# 12GB swapfile on btrfs (fallback after zram is full)
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      priority = 5;
    }
  ];
  
# Fonts
  fonts.packages = with pkgs; [
  jetbrains-mono
  nerd-fonts.jetbrains-mono # If you need the Nerd Font icons
  noto-fonts
  noto-fonts-cjk-sans
  iosevka
  ];

  xdg.terminal-exec = {
  enable = true;
  settings = {
    default = [ "ghostty.desktop" ];
  	};
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [
      "https://cache.nixos-cuda.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  # For offloading, `modesetting` is needed additionally,
  # otherwise the X-server will be running permanently on nvidia,
  # thus keeping the GPU always on (see `nvidia-smi`).
  services.xserver.videoDrivers = [
    "modesetting"  # example for Intel iGPU; use "amdgpu" here instead if your iGPU is AMD
    "nvidia"
  ];

  boot.blacklistedKernelModules = [ "nouveau" ];

  hardware.graphics.enable = true;

  hardware.nvidia.open = false;

  # Nvidia-Beta (Closed Source)
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.stable;

  hardware.nvidia.powerManagement.enable = true;
  #hardware.nvidia.powerManagement.finegrained = true; # set to true for Turing+ GPUs if you want D3cold

  hardware.nvidia.prime = {
    offload = {
      enable = true;
      enableOffloadCmd = true;
    };
    intelBusId = "PCI:0@0:2:0";
    nvidiaBusId = "PCI:1@0:0:0";
    # amdgpuBusId = "PCI:5@0:0:0"; # If you have an AMD iGPU
  };
};
}
