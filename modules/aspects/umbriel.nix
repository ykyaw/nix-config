# Umbriel: the Noctalia project's own wlroots compositor (scrolling, dwindle,
# master and stacking layouts). Still v0.x, so expect config churn.
# Full option reference: https://docs.noctalia.dev/umbriel/
{ inputs, ... }: {
  flake.modules.nixos.workstation = {
    imports = [ inputs.umbriel.nixosModules.default ];
    programs.umbriel.enable = true;
  };

  flake.modules.homeManager.workstation = {
    imports = [ inputs.umbriel.homeModules.default ];

    programs.umbriel = {
      enable = true;
      settings = {
        input = {
          keyboard.numlock_toggle = true;
          mouse.accel_profile = "flat";
        };
        layout = {
          mode = "scrolling";
          extent_presets = [
            0.333
            0.5
            0.667
          ];
        };
        # Defining [keybinds] replaces Umbriel's whole default set, so this is
        # the packaged default list with kitty swapped for ghostty plus a few
        # app launchers. Mod+right-drag resizes windows by default.
        keybinds = {
          "Mod+Return" = {
            action = "spawn ghostty";
            repeat = false;
          };
          "Mod+B" = {
            action = "spawn firefox";
            repeat = false;
          };
          "Mod+E" = {
            action = "spawn ghostty -e yazi";
            repeat = false;
          };
          "Mod" = "spawn noctalia msg panel-toggle launcher";
          "Mod+Q" = {
            action = "window-close";
            repeat = false;
          };
          "Mod+Escape" = "session-quit";
          "Mod+Shift+Escape" = {
            action = "shortcuts-inhibit-toggle";
            allow_when_inhibited = true;
            repeat = false;
          };

          "XF86AudioRaiseVolume" = {
            action = "spawn noctalia msg volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = "spawn noctalia msg volume-down";
            allow_when_locked = true;
          };
          "XF86AudioMute" = {
            action = "spawn noctalia msg volume-mute";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioPlay" = {
            action = "spawn noctalia msg media toggle";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioNext" = {
            action = "spawn noctalia msg media next";
            allow_when_locked = true;
          };
          "XF86AudioPrev" = {
            action = "spawn noctalia msg media previous";
            allow_when_locked = true;
          };

          "Mod+Left" = "window-focus-left";
          "Mod+Down" = "window-focus-down";
          "Mod+Up" = "window-focus-up";
          "Mod+Right" = "window-focus-right";
          "Mod+H" = "window-focus-left";
          "Mod+J" = "window-focus-down";
          "Mod+K" = "window-focus-up";
          "Mod+L" = "window-focus-right";
          "Mod+F1" = "window-focus-next";
          "Mod+Shift+Left" = "column-move-left";
          "Mod+Shift+Down" = "window-move-down";
          "Mod+Shift+Up" = "window-move-up";
          "Mod+Shift+Right" = "column-move-right";

          "Mod+T" = {
            action = "window-toggle-floating";
            repeat = false;
          };
          "Mod+Shift+T" = {
            action = "window-focus-switch-floating";
            repeat = false;
          };
          "Mod+P" = {
            action = "window-toggle-pinned";
            repeat = false;
          };
          "Mod+M" = {
            action = "window-toggle-maximize-to-edges";
            repeat = false;
          };
          "Mod+F" = {
            action = "window-toggle-fullscreen";
            repeat = false;
          };
          "Mod+Ctrl+F" = {
            action = "window-toggle-maximize";
            repeat = false;
          };
          "Mod+R" = "window-cycle-primary-extent";
          "Mod+Shift+R" = "window-cycle-primary-extent-back";
          "Mod+Minus" = "window-modify-primary-extent -0.02";
          "Mod+Equal" = "window-modify-primary-extent +0.02";
          "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
          "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
          "Mod+Comma" = "window-consume-left";
          "Mod+Period" = "window-consume-right";
          "Mod+Ctrl+Comma" = "window-consume-from-left";
          "Mod+Ctrl+Period" = "window-consume-from-right";
          "Mod+W" = {
            action = "column-toggle-tabbed";
            repeat = false;
          };
          "Mod+Alt+Right" = "column-focus-tab-next";
          "Mod+Alt+Left" = "column-focus-tab-previous";
          "Mod+WheelUp" = "window-focus-left";
          "Mod+WheelDown" = "window-focus-right";
          "Mod+O" = {
            action = "overview-toggle";
            repeat = false;
          };

          "Mod+Shift+Space" = {
            action = "window-move-to-scratchpad";
            repeat = false;
          };
          "Mod+Space" = "scratchpad-toggle";
          "Mod+Ctrl+Space" = {
            action = "window-restore-from-scratchpad";
            repeat = false;
          };
          "Mod+Tab" = "scratchpad-focus-next";
        }
        // builtins.listToAttrs (
          builtins.concatMap (
            n:
            let
              i = toString n;
            in
            [
              {
                name = "Mod+${i}";
                value = "workspace-switch ${i}";
              }
              {
                name = "Mod+Shift+${i}";
                value = "window-move-to-workspace ${i}";
              }
            ]
          ) (builtins.genList (x: x + 1) 9)
        );
      };
    };
  };
}
