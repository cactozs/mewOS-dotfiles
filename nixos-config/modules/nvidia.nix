# NVIDIA dGPU (RTX 3050 Mobile / GA107) + hybrid graphics
#
# The laptop is hybrid: AMD Radeon 680M (Rembrandt) is the primary GPU that
# drives the panel, the NVIDIA dGPU is used on demand (PRIME render offload).
# Wayland/niri stays on the AMD iGPU — that is the stable setup — and games /
# CUDA / Blender can be started on the dGPU with `nvidia-offload <cmd>`.
{ config, pkgs, ... }:

let
  # Bus IDs taken from `lspci`:
  #   01:00.0  NVIDIA GA107M [GeForce RTX 3050 Mobile]
  #   05:00.0  AMD Rembrandt [Radeon 660M / 680M]
  nvidiaBusId = "PCI:1:0:0";
  amdgpuBusId = "PCI:5:0:0";
in
{
  services.xserver.videoDrivers = [
    "modesetting" # AMD iGPU / Xwayland
    "nvidia" # dGPU
  ];

  hardware.nvidia = {
    # Kernel modesetting is required for Wayland and for PRIME to work.
    modesetting.enable = true;

    # Open kernel modules (GA107 is Turing+, they are the supported path).
    open = true;

    # GA107 supports fine-grained power management: the dGPU is fully powered
    # down until something asks for it (battery life!). Requires offload PRIME.
    powerManagement.enable = true;
    powerManagement.finegrained = true;

    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true; # provides `nvidia-offload`
      inherit nvidiaBusId amdgpuBusId;
    };

    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Diagnostics: `nvidia-smi`, `vulkaninfo`, `nvtop`.
  environment.systemPackages = with pkgs; [
    vulkan-tools
    nvtop # was nvtopPackages.nvidia (deprecated, now a single package)
  ];
}
