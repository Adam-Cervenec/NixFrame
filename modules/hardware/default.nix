{ myHost, ... }:

{
    imports =
        (if (myHost.hardware.gpu.nvidia or false) then [ ./nvidia.nix ] else [ ])
        ++ (if (myHost.hardware.bluetooth or false) then [ ./bluetooth.nix ] else [ ])
        ++ (if (myHost.hardware.asusRog or false) then [ ./asusRog.nix ] else [ ])
        ++ (if (myHost.hardware.wol or false) then [ ./wol.nix ] else [ ]);
}
