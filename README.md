# HexColors

A lightweight HEX color preview plugin for Vim.

HexColors detects hexadecimal color codes in your files and displays a small colored indicator next to each occurrence.

## Features

- Detects HEX color codes.
- Supports `#RGB` and `#RRGGBB` formats.
- Displays a virtual color indicator next to each detected color.
- Does not modify the original buffer content.
- Automatically refreshes color previews when editing.

## Requirements

- Vim 9.2 or later.
- Vim compiled with `+textprop` and `+termguicolors`.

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

## Usage

HexColors works automatically when Vim loads the plugin.

No additional configuration is required.

### Manual Refresh

To manually refresh color previews in the current buffer, execute:

```vim
:HexColorsRefresh
```

## License

This project is distributed under the MIT License. See the [LICENSE](LICENSE) file for details.
