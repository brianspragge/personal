#!/usr/bin/env bash
# ------------------------------------------------------------
# Copy personal config files from the repo into $HOME.
# For each file: shows what differs (if the destination exists)
# and asks whether to copy it. No symlinks are created.
# ------------------------------------------------------------
set -uo pipefail

BASE="$HOME/Repos/personal/omarchy/dev/user"

# Returns 0 if src and dst are in sync, 1 otherwise. Prints what differs.
needs_copy() {
    local src="$1" dst="$2"

    if [[ ! -e "$dst" ]]; then
        echo "    (not installed)"
        return 1
    fi

    if [[ -d "$src" && -d "$dst" ]]; then
        if diff -rq "$src" "$dst" >/dev/null 2>&1; then
            return 0
        fi
        echo "    differences:"
        diff -rq "$src" "$dst" 2>&1 | sed 's/^/      /' | head -30 || true
        return 1
    fi

    if diff -q "$src" "$dst" >/dev/null 2>&1; then
        return 0
    fi
    echo "    diff (repo -> installed):"
    diff -u "$dst" "$src" 2>&1 | sed 's/^/      /' | head -60 || true
    return 1
}

copy_one() {
    local src="$1" dst="$2" desc="$3"

    if [[ ! -e "$src" ]]; then
        echo "WARN: source missing, skipping: $src"
        return 0
    fi

    echo "--- $desc"
    if needs_copy "$src" "$dst"; then
        echo "    already in sync, skipping."
        return 0
    fi

    local ans
    read -r -p "    Copy $desc? [Y/n] " ans
    case "${ans,,}" in
        n|no) echo "    skipped."; return 0 ;;
        *) ;;
    esac

    mkdir -p "$(dirname "$dst")"
    if [[ -d "$src" ]]; then
        if [[ -d "$dst" ]]; then
            cp -r -- "$src/." "$dst/"
        else
            cp -r -- "$src" "$dst"
        fi
    else
        cp -f -- "$src" "$dst"
        if [[ -x "$src" ]]; then
            chmod +x -- "$dst"
        fi
    fi
    echo "    copied -> $dst"
}

# dot-files
copy_one "$BASE/.bashrc"  "$HOME/.bashrc"  ".bashrc"
copy_one "$BASE/.inputrc" "$HOME/.inputrc" ".inputrc"
copy_one "$BASE/.vimrc"   "$HOME/.vimrc"   ".vimrc"

# image used by the mycal alias in .bashrc
copy_one "$BASE/Pictures/Macbaconai-floating-oriental-roofing-island.jpeg" \
         "$HOME/Pictures/Macbaconai-floating-oriental-roofing-island.jpeg" \
         "Pictures/Macbaconai-floating-oriental-roofing-island.jpeg"

# hypr
for f in autostart bindings input looknfeel monitors; do
    copy_one "$BASE/.config/hypr/$f.lua" "$HOME/.config/hypr/$f.lua" "hypr/$f.lua"
done

# opencode
copy_one "$BASE/.config/opencode/cli.json" "$HOME/.config/opencode/cli.json" "opencode/cli.json"
copy_one "$BASE/.config/opencode/AGENTS.md" "$HOME/.config/opencode/AGENTS.md" "opencode/AGENTS.md"

# scripts in .local/bin
copy_one "$BASE/.local/bin/getcolor"  "$HOME/.local/bin/getcolor"  "getcolor"
copy_one "$BASE/.local/bin/gpgcli"     "$HOME/.local/bin/gpgcli"     "gpgcli"
copy_one "$BASE/.local/bin/gpg_ref.txt" "$HOME/.local/bin/gpg_ref.txt" "gpg_ref.txt"

# vim thesaurus
copy_one "$BASE/.vim/thesaurus" "$HOME/.vim/thesaurus" ".vim/thesaurus"

# personal .desktop launchers
copy_one "$BASE/.local/share/applications/Aseprite.desktop" \
         "$HOME/.local/share/applications/Aseprite.desktop" \
         "Aseprite.desktop"
copy_one "$BASE/.local/share/applications/BambuStudio.desktop" \
         "$HOME/.local/share/applications/BambuStudio.desktop" \
         "BambuStudio.desktop"
copy_one "$BASE/.local/share/applications/Casio Calculator.desktop" \
         "$HOME/.local/share/applications/Casio Calculator.desktop" \
         "Casio Calculator.desktop"
copy_one "$BASE/.local/share/applications/Defold.desktop" \
         "$HOME/.local/share/applications/Defold.desktop" \
         "Defold.desktop"
copy_one "$BASE/.local/share/applications/Fred.desktop" \
         "$HOME/.local/share/applications/Fred.desktop" \
         "Fred.desktop"
copy_one "$BASE/.local/share/applications/gf2.desktop" \
         "$HOME/.local/share/applications/gf2.desktop" \
         "gf2.desktop"
copy_one "$BASE/.local/share/applications/Raddbg.desktop" \
         "$HOME/.local/share/applications/Raddbg.desktop" \
         "Raddbg.desktop"
copy_one "$BASE/.local/share/applications/Wayland-Docs.desktop" \
         "$HOME/.local/share/applications/Wayland-Docs.desktop" \
         "Wayland-Docs.desktop"
copy_one "$BASE/.local/share/applications/WhatsApp.desktop" \
         "$HOME/.local/share/applications/WhatsApp.desktop" \
         "WhatsApp.desktop"
copy_one "$BASE/.local/share/applications/Youtube Music.desktop" \
         "$HOME/.local/share/applications/Youtube Music.desktop" \
         "Youtube Music.desktop"

# fix hardcoded home paths in .desktop files
DESKTOP_DIR="$HOME/.local/share/applications"
if [[ "$HOME" != "/home/bms" ]] && grep -qE '/home/bms|__home_bms_' "$DESKTOP_DIR"/*.desktop 2>/dev/null; then
    echo "--- *.desktop files contain /home/bms paths"
    read -r -p "    Update to $HOME? [Y/n] " ans
    case "${ans,,}" in
        n|no) echo "    skipped." ;;
        *) encoded_home="__${HOME#/}"
           encoded_home="${encoded_home//\//_}_"
           sed -i -e "s|/home/bms|$HOME|g" -e "s|__home_bms_|$encoded_home|g" "$DESKTOP_DIR"/*.desktop
           echo "    paths and window classes updated" ;;
    esac
fi

# icons for the launchers above
copy_one "$BASE/.local/share/applications/icons/ase64.png" \
         "$HOME/.local/share/applications/icons/ase64.png" \
         "icons/ase64.png"
copy_one "$BASE/.local/share/applications/icons/bambu-studio.png" \
         "$HOME/.local/share/applications/icons/bambu-studio.png" \
         "icons/bambu-studio.png"
copy_one "$BASE/.local/share/applications/icons/casiocalc.png" \
         "$HOME/.local/share/applications/icons/casiocalc.png" \
         "icons/casiocalc.png"
copy_one "$BASE/.local/share/applications/icons/defold.png" \
         "$HOME/.local/share/applications/icons/defold.png" \
         "icons/defold.png"
copy_one "$BASE/.local/share/applications/icons/fred.svg" \
         "$HOME/.local/share/applications/icons/fred.svg" \
         "icons/fred.svg"
copy_one "$BASE/.local/share/applications/icons/gf2.png" \
         "$HOME/.local/share/applications/icons/gf2.png" \
         "icons/gf2.png"
copy_one "$BASE/.local/share/applications/icons/raddbg.png" \
         "$HOME/.local/share/applications/icons/raddbg.png" \
         "icons/raddbg.png"
copy_one "$BASE/.local/share/applications/icons/wayland.png" \
         "$HOME/.local/share/applications/icons/wayland.png" \
         "icons/wayland.png"
copy_one "$BASE/.local/share/applications/icons/WhatsApp.png" \
         "$HOME/.local/share/applications/icons/WhatsApp.png" \
         "icons/WhatsApp.png"
copy_one "$BASE/.local/share/applications/icons/Youtube Music.png" \
         "$HOME/.local/share/applications/icons/Youtube Music.png" \
         "icons/Youtube Music.png"

# content the Casio Calculator launcher opens (photo of the calculator buttons)
copy_one "$BASE/.local/share/applications/Fx-570es_plus-1.png" \
         "$HOME/.local/share/applications/Fx-570es_plus-1.png" \
         "Fx-570es_plus-1.png"

# ------------------------------------------------------------------
# vim ctags (tags/ is not tracked; regenerate on demand)
# ------------------------------------------------------------------
if command -v ctags >/dev/null 2>&1; then
    echo "--- vim ctags"
    read -r -p "    Regenerate ~/.vim/tags (C++, Python, Go, and Rust stdlib)? [Y/n] " ans
    case "${ans,,}" in
        n|no)
            echo "    skipped."
            ;;
        *)
            mkdir -p "$HOME/.vim/tags"
            # C++
            echo "    building C++ tags from /usr/include (this takes a while)..."
            ctags -R --languages=C,C++ --fields=+iaS --extras=+q \
                -f "$HOME/.vim/tags/cpp.tags" "/usr/include" 2>/dev/null || true
            # Python
            PYSTDLIB=$(python -c "import sysconfig; print(sysconfig.get_path('stdlib'))" 2>/dev/null)
            if [[ -n "$PYSTDLIB" ]]; then
                echo "    building Python stdlib tags..."
                ctags -R --languages=Python --fields=+iaS --extras=+q \
                    -f "$HOME/.vim/tags/python_stdlib.tags" "$PYSTDLIB" 2>/dev/null || true
            fi
            # Go
            if command -v go >/dev/null 2>&1; then
                GOROOT=$(go env GOROOT)
                if [[ -n "$GOROOT" && -d "$GOROOT/src" ]]; then
                    echo "    building Go stdlib tags..."
                    ctags -R --languages=Go --fields=+iaS --extras=+q \
                        -f "$HOME/.vim/tags/go_stdlib.tags" "$GOROOT/src" 2>/dev/null || true
                fi
            fi
            # Rust
            if command -v rustc >/dev/null 2>&1; then
                RUSTLIB=$(rustc --print sysroot 2>/dev/null)
                if [[ -n "$RUSTLIB" && -d "$RUSTLIB/lib/rustlib/src/rust/library" ]]; then
                    echo "    building Rust stdlib tags..."
                    ctags -R --languages=Rust --fields=+iaS --extras=+q \
                        -f "$HOME/.vim/tags/rust_stdlib.tags" "$RUSTLIB/lib/rustlib/src/rust/library" 2>/dev/null || true
                fi
            fi
            echo "    tags written to ~/.vim/tags/"
            ;;
    esac
fi

# ------------------------------------------------------------------
# bash tab-completion: show hidden files
# ------------------------------------------------------------------
INPUTC="${OMARCHY_PATH:-/usr/share/omarchy}/default/bash/inputrc"
if [[ -f "$INPUTC" ]] && grep -q "set match-hidden-files off" "$INPUTC"; then
    echo "--- bash tab-completion currently hides dotfiles"
    read -r -p "    Show hidden files in tab-completion? [Y/n] " ans
    case "${ans,,}" in
        n|no)
            echo "    skipped."
            ;;
        *)
            sed -i 's/^set match-hidden-files off/set match-hidden-files on/' "$INPUTC"
            echo "    set -> match-hidden-files on"
            ;;
    esac
else
    echo "--- bash inputrc: match-hidden-files already on (or file missing), skipping."
fi

# ------------------------------------------------------------------
# git signing config
# ------------------------------------------------------------------
echo "--- git signing"
git config --global commit.gpgsign true
git config --global commit.signoff true
git config --global tag.gpgsign true
git config --global log.showSignature true
echo "    commit.gpgsign / tag.gpgsign / log.showSignature set to true"

echo "Done."
