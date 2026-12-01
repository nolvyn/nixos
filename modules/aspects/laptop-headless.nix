{ ... }:
{
  # Clamshell/power policy for laptops acting as headless workers:
  # ignore lid close, disable sleep targets, keep CPU scaling responsive, and cap battery charge at 75-80%.
  den.aspects.laptopHeadless = {
    nixos =
      { lib, ... }:
      {
        services.logind.settings.Login = {
          HandleLidSwitch = "ignore";
          HandleLidSwitchDocked = "ignore";
          HandleLidSwitchExternalPower = "ignore";
          IdleAction = "ignore";
        };

        systemd.targets = {
          hibernate.enable = false;
          hybrid-sleep.enable = false;
          sleep.enable = false;
          suspend.enable = false;
        };

        powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";

        # Some laptop ECs enforce start < end, so reset start before raising/lowering end.
        systemd.services.laptop-battery-thresholds = {
          description = "Set laptop battery charge thresholds for AC server duty";
          wantedBy = [ "multi-user.target" ];
          unitConfig.ConditionPathExists = "/sys/class/power_supply/BAT0/charge_control_end_threshold";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            bat="/sys/class/power_supply/BAT0"
            if [ -w "$bat/charge_control_start_threshold" ]; then
              echo 0 > "$bat/charge_control_start_threshold"
            fi
            echo 80 > "$bat/charge_control_end_threshold"
            if [ -w "$bat/charge_control_start_threshold" ]; then
              echo 75 > "$bat/charge_control_start_threshold"
            fi
          '';
        };
      };
  };
}
