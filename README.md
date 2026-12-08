# HexColors

**A lightweight HEX color preview plugin for Vim.**

HexColors is a Vim plugin that automatically detects hexadecimal color codes in the current buffer and displays a visual color indicator next to each occurrence.

It provides an unobtrusive color preview directly within the editing environment, without modifying the original buffer content.

## Screenshots

### Overview

HexColors displays visual color indicators next to hexadecimal color codes directly in Vim.

![HexColors Overview](screenshots/overview.png)

### Multiple Color Formats

HexColors supports multiple hexadecimal color values, including three-digit and six-digit notation.

![HexColors Multiple Colors](screenshots/multiple-colors.png)


## Features

- **Automatic HEX Detection:** Identifies hexadecimal color codes throughout the current buffer.
- **Multiple HEX Formats:** Supports `#RGB` and `#RRGGBB` notation.
- **Inline Color Indicators:** Displays a customizable visual indicator next to each detected color.
- **Non-Intrusive Rendering:** Uses Vim text properties to display virtual text without modifying the original file.
- **Automatic Updates:** Refreshes color indicators when buffers are loaded, entered, or modified.
- **Manual Refresh:** Provides a command to manually refresh color previews.
- **Enable and Disable Controls:** Allows users to enable, disable, or toggle the plugin at runtime.
- **Customizable Appearance:** Supports custom indicator symbols and spacing.
- **Buffer Size Protection:** Includes a configurable line limit to avoid unnecessary processing in large files.

## Requirements

HexColors requires:

- Vim 9.2 or later.
- Vim compiled with `+textprop`.
- `+termguicolors` when running in a terminal.
- GVim is supported without `+termguicolors` when running in its graphical interface.

To check your Vim features, run:

```bash
vim --version
```

## Installation

### Using vim-plug

Add the following line to your `.vimrc`:

```vim
Plug 'Scarlet-Crown/vim-hexcolors'
```

Then execute the following command inside Vim:

```vim
:PlugInstall
```

Restart Vim to load the plugin.

### Manual Installation

Clone the repository:

```bash
git clone https://github.com/Scarlet-Crown/vim-hexcolors.git
```

Copy the plugin file into your Vim configuration directory:

```bash
mkdir -p ~/.vim/plugin

cp vim-hexcolors/plugin/hexcolors.vim ~/.vim/plugin/
```

Restart Vim to activate HexColors.

## Usage

HexColors is enabled by default and automatically detects supported hexadecimal color codes in the current buffer.

No additional configuration is required.

### Commands

| Command | Description |
|---|---|
| `:HexColorsRefresh` | Manually refreshes color indicators in the current buffer. |
| `:HexColorsEnable` | Enables HexColors. |
| `:HexColorsDisable` | Disables HexColors and removes existing indicators. |
| `:HexColorsToggle` | Toggles the plugin between enabled and disabled states. |

## Configuration

HexColors provides several global variables to customize its behavior.

Add the desired settings to your `.vimrc`.

### Enable or Disable by Default

Enable HexColors by default:

```vim
let g:hexcolors_enabled = 1
```

Disable HexColors by default:

```vim
let g:hexcolors_enabled = 0
```

Default: `1`

### Indicator Symbol

Customize the symbol displayed next to detected colors:

```vim
let g:hexcolors_symbol = '▪'
```

Default: `'▪'`

### Indicator Spacing

Configure the number of spaces between the HEX value and its color indicator:

```vim
let g:hexcolors_spacing = 1
```

Default: `1`

### Maximum Buffer Lines

Configure the maximum number of lines HexColors will process:

```vim
let g:hexcolors_max_lines = 5000
```

Default: `5000`

Set the value to `0` to disable the line limit:

```vim
let g:hexcolors_max_lines = 0
```

When a buffer exceeds the configured limit, color indicators are not generated for that buffer.

## Example Configuration

A complete example configuration:

```vim
let g:hexcolors_enabled = 1
let g:hexcolors_symbol = '▪'
let g:hexcolors_spacing = 1
let g:hexcolors_max_lines = 5000
```

## Supported Color Formats

HexColors currently supports the following hexadecimal color notations:

| Format | Example |
|---|---|
| Three-digit HEX | `#F00` |
| Six-digit HEX | `#FF0000` |

Three-digit HEX values are normalized internally to their six-digit equivalents for color rendering.

## Performance

HexColors uses Vim text properties to display color indicators without inserting characters into the original buffer.

To avoid unnecessary processing:

- Buffer changes are checked using Vim's `changedtick`.
- Unchanged buffers are not unnecessarily refreshed.
- A configurable maximum line limit prevents processing excessively large buffers.

The default maximum is 5,000 lines. Set `g:hexcolors_max_lines` to `0` to disable this limit.

## Compatibility

HexColors is designed for Vim 9.2 and later.

It requires `+textprop` and supports:

- Terminal-based Vim with `+termguicolors`.
- GVim running in its graphical interface.

Neovim compatibility has not been established.

## Contributing

Contributions, bug reports, and feature suggestions are welcome.

If you encounter a problem or have an idea for improvement, please open an issue in the GitHub repository.

For code contributions:

1. Fork the repository.
2. Create a dedicated branch for your changes.
3. Commit your modifications.
4. Open a pull request describing your contribution.

Please keep contributions focused and consistent with the project's coding style.

## License

HexColors is distributed under the MIT License.

See the [LICENSE](LICENSE) file for details.

## Author

**Scarlet-Crown**

GitHub: https://github.com/Scarlet-Crown

Repository: https://github.com/Scarlet-Crown/vim-hexcolors
