# Omarchy visual dotfiles

The `config/` directory mirrors `~/.config/`. It contains the Ghostty,
Hyprland, Omarchy, tmux, Neovim, Zed, terminal and font configuration files.
Omarchy's shell layout, the gray Matte Black palette, and the Zen selection
stylesheet are included. The desktop currently uses Vantablack and Papercraft.

## Install

On Omarchy, with Bash and rsync installed, run:

```sh
./install.sh --dry-run
./install.sh
```

The script saves overwritten files under
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-restore/`, applies Vantablack,
and selects Papercraft. Reopen any apps still showing previous settings.
Use `--target DIRECTORY` to copy the files to an alternate config directory
without applying a desktop theme. The Zed settings file contains only the
visual settings from the original.

To install the Zen stylesheet, close Zen and pass the profile directory shown
in Zen's `about:profiles` as `--zen-profile DIRECTORY`. The script copies the
stylesheet and enables custom CSS in that profile.

## Visual dependencies

- Install the ASUS power plugin separately if you want its widget in the
  Omarchy bar. The shell layout includes its widget ID.
- Hyprland includes the original laptop display settings, including 1.5×
  scale and HDR on `eDP-1`. Adjust `config/hypr/monitors.lua` for other hardware.
