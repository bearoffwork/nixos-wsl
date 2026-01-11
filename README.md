# NixOS on WSL2 Demo Configuration

This is a demonstration NixOS configuration for WSL2, showcasing how Nix can provide a reproducible development environment on Windows with full NVIDIA GPU support.

## What's This?

This repository contains a complete NixOS setup for WSL2 that includes:

- **NVIDIA GPU Support** - Access your GPU from containers using CDI (Container Device Interface)
- **Podman/Docker** - Rootless containers with Docker compatibility
- **Modern CLI Tools** - ripgrep, fd, bat, eza, zoxide, fzf, and more
- **Neovim** - Fully configured with LSP support
- **Zsh + Starship** - Modern shell with nice prompt
- **Direnv** - Automatic environment loading for projects
- **Home Manager** - Declarative dotfile management

## Prerequisites

- Windows 10/11 with WSL2 enabled
- NVIDIA GPU (for GPU features, optional)
- NVIDIA driver installed on Windows (for GPU features)
- Basic familiarity with terminal commands

## Installation

### Step 1: Install NixOS-WSL

If you already have a WSL distribution (like Ubuntu) running, you can adopt NixOS-WSL alongside it:

1. **Download the latest NixOS-WSL release**
   - Go to [NixOS-WSL Releases](https://github.com/nix-community/NixOS-WSL/releases)
   - Download `nixos.wsl` from the latest release
   - Double-click the downloaded file

2. **Start NixOS-WSL**
   ```powershell
   wsl -d NixOS
   ```

For more details, see the [official documentation](https://nix-community.github.io/NixOS-WSL/).

### Step 2: Clone This Repository

**Default location (recommended):**
```bash
mkdir -p ~/src/p
cd ~/src/p
git clone https://github.com/bearoffwork/nixos-wsl nix-config
cd nix-config
```

<details>
<summary><b>Click here if you want to use a custom clone location</b></summary>

If you prefer a different location (e.g., `~/projects/nix-config` or `~/dotfiles`):

1. **Clone to your desired location:**
   ```bash
   mkdir -p ~/projects
   cd ~/projects
   git clone https://github.com/bearoffwork/nixos-wsl nix-config
   cd nix-config
   ```

2. **Update the symlink path in `home-manager/home.nix:44`:**

   Change this line:
   ```nix
   source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/src/p/nix-config";
   ```

   To your custom path:
   ```nix
   source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/projects/nix-config";
   ```

3. **Continue with Step 3 below**

The symlink allows you to run `home-manager switch` without the `--flake` flag from anywhere after initial setup.

</details>

### Step 3: Update Configuration Files

Search for all TODOs and update them with your information:

```bash
grep -r "# TODO" --exclude-dir=.git
```

**Required changes:**

1. **`flake.nix:56`** - Change the home-manager configuration name:
   ```nix
   homeConfigurations = {
     "yourname@bench" = home-manager.lib.homeManagerConfiguration {
   ```

2. **`home-manager/cli/git.nix:25-27`** - Set your git identity:
   ```nix
   user = {
     name = "Your Name";
     email = "your.email@example.com";
   };
   ```

3. **`home-manager/home.nix:34`** - Change username:
   ```nix
   home = {
     username = "yourname";
   ```

4. **`hosts/bench/default.nix:14`** - Change default user:
   ```nix
   wsl.defaultUser = "yourname";
   ```

5. **`hosts/bench/users.nix:3-4`** - Change username:
   ```nix
   users.users = {
     yourname = {
   ```

### Step 4: Apply System Configuration

Build the configuration using the boot method (required for username changes):

```bash
# Build the configuration (don't switch yet, use boot)
sudo nixos-rebuild boot --flake .#bench

# Exit WSL
exit
```

Then in PowerShell/CMD:

```powershell
# Terminate the NixOS instance
wsl -t NixOS

# Start as root once (this applies the boot configuration)
wsl -d NixOS --user root exit

# Terminate again
wsl -t NixOS

# Now start normally with your new username
wsl -d NixOS
```

See the [official username change guide](https://nix-community.github.io/NixOS-WSL/how-to/change-username.html) for more details.

### Step 5: Apply Home Manager Configuration

Back in NixOS-WSL with your new username:

```bash
cd ~/src/p/nix-config

# Apply home-manager configuration
home-manager switch --flake .#yourname@bench
```

### Step 6: Reload Your Shell

```bash
exec zsh
```

You're all set! The shell will now show a nice Starship prompt and all the modern CLI tools are ready to use.

## What You Get

### NVIDIA GPU Support

Run GPU-accelerated containers using CDI (Container Device Interface):

```bash
podman run --rm --device nvidia.com/gpu=all ubuntu nvidia-smi
```

Use with Docker Compose:

```yaml
services:
  my-service:
    image: nvidia/cuda:12.0.0-base-ubuntu22.04
    devices:
      - nvidia.com/gpu=all
```

> **Note:** GPU support is WIP. See [`.claude/host.bench.nvidia.md`](.claude/host.bench.nvidia.md) for detailed setup documentation.

### Modern CLI Tools

All these tools are pre-installed and configured:

- **[`rg`](https://github.com/BurntSushi/ripgrep)** (ripgrep) - Blazingly fast grep alternative
- **[`fd`](https://github.com/sharkdp/fd)** - Fast and user-friendly find alternative
- **[`bat`](https://github.com/sharkdp/bat)** - Cat clone with syntax highlighting
- **[`eza`](https://github.com/eza-community/eza)** - Modern ls replacement, aliased to `ls`
- **[`zoxide`](https://github.com/ajeetdsouza/zoxide)** - Smart cd that learns your habits, aliased to `cd`
- **[`fzf`](https://github.com/junegunn/fzf)** - Fuzzy finder for command history and files
- **[`just`](https://github.com/casey/just)** - Command runner (like make but better)
- **[`tig`](https://github.com/jonas/tig)** - Text-mode interface for git
- **[`htop`](https://github.com/htop-dev/htop)** - Interactive process viewer
- **[`viddy`](https://github.com/sachaos/viddy)** - Modern watch alternative
- **[`dust`](https://github.com/bootandy/dust)** - Intuitive du alternative

### Shell Configuration

**Aliases:**
```bash
g      # git
j      # just
hm     # home-manager
ls     # eza (with colors and icons)
cd     # zoxide (smart jumping with history)
```

**Shell features:**
- Syntax highlighting as you type
- Command autosuggestions from history
- Starship prompt showing git status, directory, etc.
- fzf integration for fuzzy searching

### Podman & Docker

Rootless Podman with Docker compatibility:
- `podman` commands work as-is
- `docker` commands aliased to podman
- Docker Compose support included
- Docker socket available for tools expecting it

### VS Code Integration

<details>
<summary><b>Click here for VS Code setup instructions</b></summary>

If you use VS Code with WSL, see the [official VS Code integration guide](https://nix-community.github.io/NixOS-WSL/how-to/vscode.html) for proper setup with NixOS-WSL.

Key points:
- Install "WSL" extension in VS Code
- Connect to NixOS-WSL: `code --remote wsl+NixOS`
- VS Code Server works with NixOS but requires additional configuration
- The guide covers FHS compatibility and extension management

</details>

## Daily Usage

### Making Changes

After modifying configuration files, apply them:

**System-level changes** (files in `hosts/bench/`):
```bash
sudo nixos-rebuild switch --flake .#bench
```

**User-level changes** (files in `home-manager/`):
```bash
home-manager switch --flake .#yourname@bench
```

Or simply (after the symlink is set up):
```bash
home-manager switch
```

### Installing New Packages

**System-wide packages** - Add to `hosts/bench/default.nix`:
```nix
environment.systemPackages = with pkgs; [
  # Search packages: https://search.nixos.org/packages?channel=unstable
  # Examples:
  # bun
  # nodejs_24
];
```

**User-level packages** - Add to `home-manager/home.nix`:
```nix
home.packages = with pkgs; [
  package-name
];
```

Then apply changes with the appropriate command above.

### Common Commands

```bash
# Update all packages (updates flake.lock)
nix flake update

# Apply updates to system
sudo nixos-rebuild switch --flake .

# Apply updates to user environment
home-manager switch

# Rollback if something breaks
sudo nixos-rebuild switch --rollback

# Clean up old generations (free disk space)
sudo nix-collect-garbage -d

# Search for packages
nix search nixpkgs package-name
```

## Understanding Nix

### What Makes This Different?

1. **Declarative** - Your entire system is defined in configuration files
2. **Reproducible** - Same config = same result, every time
3. **Rollback** - Made a mistake? Instantly rollback to previous generation
4. **Atomic** - Changes are all-or-nothing, no broken states
5. **Multi-version** - Run different versions of packages simultaneously

### Key Concepts

- **Flakes** - Modern Nix format with `flake.nix` and `flake.lock` (like package.json and package-lock.json)
- **Home Manager** - Manages user environment and dotfiles declaratively
- **Nixpkgs** - The package repository with 80,000+ packages
- **Generations** - Each rebuild creates a new generation you can rollback to

### File Structure

```
.
├── flake.nix              # Main flake entry point
├── flake.lock             # Pinned versions (like package-lock.json)
├── hosts/
│   └── bench/             # Host-specific configuration
│       ├── default.nix    # Main host config
│       ├── nvidia.nix     # NVIDIA GPU setup
│       ├── docker.nix     # Podman/Docker setup
│       ├── users.nix      # User configuration
│       └── usual.nix      # Nix flakes settings
├── home-manager/          # Home Manager configuration
│   ├── home.nix           # Main home config
│   ├── cli/               # CLI tool configs
│   │   ├── git.nix        # Git configuration
│   │   ├── zsh/           # Zsh and Starship
│   │   ├── direnv.nix     # Direnv integration
│   │   └── sops.nix       # Secrets management
│   └── neovim/            # Neovim configuration
└── pkgs/                  # Custom packages
```

## Troubleshooting

### GPU not working in containers?

Check if CDI file exists and service is running:
```bash
ls -lh /etc/cdi/nvidia.yaml
sudo systemctl status nvidia-cdi-generator.service
```

If missing, try regenerating:
```bash
sudo systemctl restart nvidia-cdi-generator.service
```

### Home Manager command not found?

Reload your shell after initial setup:
```bash
exec zsh
```

### Neovim plugins not loading?

Plugins are managed by Nix and installed to `~/.local/share/nvim-packs/`. If you see issues, check if the directory exists.

### Changes not taking effect?

Make sure you ran the appropriate rebuild command after editing files. Check for typos in your `.nix` files - Nix will show detailed error messages.

## Learning More

- **[NixOS Manual](https://nixos.org/manual/nixos/stable/)** - Official documentation
- **[Nix Pills](https://nixos.org/guides/nix-pills/)** - Excellent tutorial series explaining concepts
- **[Home Manager Manual](https://nix-community.github.io/home-manager/)** - User environment management
- **[Zero to Nix](https://zero-to-nix.com/)** - Beginner-friendly introduction
- **[NixOS-WSL Docs](https://nix-community.github.io/NixOS-WSL/)** - WSL-specific information

## Notes

- Host name is kept as `bench` - no need to change this
- Username defaults to `bear` - update it to your own in Step 3
- Some packages are commented out (AWS CLI, wireguard) - uncomment if needed
- This config uses selective unfree policy (only NVIDIA/CUDA packages allowed)
- Extracted from [@bearoffwork/nix-config](https://github.com/bearoffwork/nix-config) and simplified for demonstration

## Questions?

Ask during the demo!
