# Material 3 | SDDM

Login screen in Material Design 3 style. Palette taken from current wallpaper.

![Preview](preview.png)

## Requirements

- SDDM with the Qt 6 greeter
- Qt 6.5 or newer

## Install

```bash
git clone https://github.com/xeteriss/material-sddm.git
cd ~/.local/share/sddm/themes/material-sddm
./install.sh
```

## Preview (no session restart needed)

```bash
./preview.sh
```

## Avatars

You may install an image with:

```bash
./set-avatar.sh ~/Pictures/avatar.png
```

```ini
avatar=/path/to/avatar.png
```

## Wallpaper

To pin a different wallpaper:

```bash
./set-wallpaper.sh ~/Pictures/wallpaper.jpg
```

```bash
./set-wallpaper.sh --auto
```

## Delete

```bash
sudo rm -rf /usr/share/sddm/themes/material-sddm
sudo rm -rf /etc/systemd/system/material-sddm-preseed.service
sudo systemctl disable material-sddm-preseed.service
sudo rm -rf /etc/sddm.conf.d/20-material-sddm.conf
sudo mv /etc/sddm.conf.d/backup/theme.conf /etc/sddm.conf.d/theme.conf 2>/dev/null || true
sudo systemctl daemon-reload
```

## License

Theme code is released under the MIT License (see `LICENSE`). Rubik is licensed under the SIL Open Font License 1.1 and Material Symbols under the Apache License 2.0; the full texts are in `assets/fonts/`.