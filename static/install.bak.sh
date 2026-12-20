#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

REPO="dont-be-evil-company/ducktools"
MARKER="https://ducktools.dev"
BINARIES="ducktools duckfmt ducklint duckpkg"

print_status() {
	echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
	echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
	echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
	echo -e "${RED}[ERROR]${NC} $1"
}

detect_platform() {
	local os
	local arch

	case "$(uname -s)" in
		Linux*) os="linux" ;;
		Darwin*) os="darwin" ;;
		CYGWIN* | MINGW* | MSYS*)
			print_error "This script is designed for Unix-like systems (Linux/macOS)"
			print_error "For Windows, use: iwr https://ducktools.dev/install.ps1 -useb | iex"
			exit 1
			;;
		*)
			print_error "Unsupported operating system: $(uname -s)"
			exit 1
			;;
	esac

	case "$(uname -m)" in
		x86_64 | amd64) arch="amd64" ;;
		arm64 | aarch64) arch="arm64" ;;
		*)
			print_error "Unsupported architecture: $(uname -m)"
			exit 1
			;;
	esac

	echo "${os}-${arch}"
}

get_latest_version() {
	local redirect_url=""

	if command -v curl >/dev/null 2>&1; then
		redirect_url=$(curl -sI "https://github.com/${REPO}/releases/latest" | tr -d '\r' | awk 'tolower($1)=="location:" {print $2}')
	elif command -v wget >/dev/null 2>&1; then
		redirect_url=$(wget --spider -S "https://github.com/${REPO}/releases/latest" 2>&1 | tr -d '\r' | awk 'tolower($1)=="location:" {print $2}')
	else
		print_error "Neither curl nor wget is available. Please install one of them."
		exit 1
	fi

	redirect_url="${redirect_url##*/}"
	if [ -z "$redirect_url" ] || [ "$redirect_url" = "latest" ]; then
		print_error "Failed to get latest version from GitHub"
		exit 1
	fi

	echo "$redirect_url"
}

download_archive() {
	local version="$1"
	local os="$2"
	local arch="$3"
	local dest="$4"
	local bare="${version#v}"
	local name="ducktools_${bare}_${os}_${arch}.tar.gz"
	local url="https://github.com/${REPO}/releases/download/${version}/${name}"

	print_status "Downloading ${url}"
	if command -v curl >/dev/null 2>&1; then
		curl -fL -o "$dest" "$url"
	else
		wget -O "$dest" "$url"
	fi
}

get_install_dir() {
	if [ "$(id -u)" -eq 0 ]; then
		echo "/usr/local/bin"
	else
		local user_bin="${HOME}/.local/bin"
		mkdir -p "$user_bin"
		echo "$user_bin"
	fi
}

detect_shell_rc() {
	if [ -n "$ZSH_VERSION" ]; then
		echo "${HOME}/.zshrc"
	elif [ -n "$BASH_VERSION" ]; then
		echo "${HOME}/.bashrc"
	elif [ -n "$SHELL" ]; then
		case "$SHELL" in
			*/zsh) echo "${HOME}/.zshrc" ;;
			*/bash) echo "${HOME}/.bashrc" ;;
			*) echo "${HOME}/.profile" ;;
		esac
	else
		echo "${HOME}/.profile"
	fi
}

is_ducktools_binary() {
	local path="$1"
	grep -a -q "$MARKER" "$path" 2>/dev/null
}

install_binary() {
	local source_path="$1"
	local install_path="$2"
	local label="$3"
	local staged_path="${install_path}.new"

	if [ -f "$install_path" ]; then
		if ! is_ducktools_binary "$install_path"; then
			if [ "$label" = "ducktools" ]; then
				print_error "Refusing to overwrite ${install_path}: existing file is not a Ducktools binary"
				exit 1
			fi
			print_warning "Skipping ${install_path}: existing file is not a Ducktools binary"
			return 0
		fi
		local backup_path
		backup_path="${install_path}.backup.$(date +%Y%m%d_%H%M%S)"
		print_warning "Backing up existing binary to ${backup_path}"
		cp "$install_path" "$backup_path"
	fi

	print_status "Installing ${label} to ${install_path}..."
	if cp "$source_path" "$staged_path" && chmod +x "$staged_path" && mv -f "$staged_path" "$install_path"; then
		print_success "${label} installed successfully to ${install_path}"
	else
		rm -f "$staged_path"
		print_error "Failed to install ${label}"
		exit 1
	fi
}

ensure_path() {
	local install_dir="$1"

	if [[ "$install_dir" == *"/.local/bin"* ]]; then
		local shell_rc
		shell_rc=$(detect_shell_rc)
		if ! grep -q "\.local/bin" "$shell_rc" 2>/dev/null; then
			print_status "Adding ${HOME}/.local/bin to PATH in ${shell_rc}"
			{
				echo ""
				echo "# Add local bin directory to PATH"
				echo "export PATH=\$HOME/.local/bin:\$PATH"
			} >>"$shell_rc"
			print_warning "Please restart your shell or run 'source ${shell_rc}' to update PATH"
		fi
	fi
}

main() {
	print_status "Installing ducktools..."

	local platform os arch
	platform=$(detect_platform)
	os="${platform%-*}"
	arch="${platform#*-}"
	print_status "Detected platform: ${platform}"

	local version
	version=$(get_latest_version)
	print_status "Latest version: ${version}"

	local temp_dir
	temp_dir=$(mktemp -d)
	local archive="${temp_dir}/ducktools.tar.gz"

	if ! download_archive "$version" "$os" "$arch" "$archive"; then
		rm -rf "$temp_dir"
		print_error "Failed to download the release archive"
		exit 1
	fi

	tar -xzf "$archive" -C "$temp_dir"

	local install_dir
	install_dir=$(get_install_dir)

	local name
	for name in $BINARIES; do
		if [ ! -f "${temp_dir}/${name}" ]; then
			rm -rf "$temp_dir"
			print_error "Archive is missing ${name}"
			exit 1
		fi
		install_binary "${temp_dir}/${name}" "${install_dir}/${name}" "$name"
	done

	ensure_path "$install_dir"
	rm -rf "$temp_dir"

	print_success "ducktools installation completed successfully!"
	print_status "You can now run: ducktools version"
}

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
	print_error "Either curl or wget is required but neither is installed."
	exit 1
fi

if ! command -v tar >/dev/null 2>&1; then
	print_error "tar is required but is not installed."
	exit 1
fi

main "$@"
