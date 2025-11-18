# shellcheck disable=SC2034
REPO='https://github.com/zed-industries/zed.git'
PROGRAM=zed

exit 1

# FIXME: DOIT 

# linux() {
#     if [ -n "${ZED_BUNDLE_PATH:-}" ]; then
#         cp "$ZED_BUNDLE_PATH" "$temp/zed-linux-$arch.tar.gz"
#     else
#         echo "Downloading Zed"
#         curl "https://zed.dev/api/releases/$channel/latest/zed-linux-$arch.tar.gz" > "$temp/zed-linux-$arch.tar.gz"
#     fi

#     suffix=""
#     if [ "$channel" != "stable" ]; then
#         suffix="-$channel"
#     fi

#     appid=""
#     case "$channel" in
#       stable)
#         appid="dev.zed.Zed"
#         ;;
#       nightly)
#         appid="dev.zed.Zed-Nightly"
#         ;;
#       preview)
#         appid="dev.zed.Zed-Preview"
#         ;;
#       dev)
#         appid="dev.zed.Zed-Dev"
#         ;;
#       *)
#         echo "Unknown release channel: ${channel}. Using stable app ID."
#         appid="dev.zed.Zed"
#         ;;
#     esac

#     # Unpack
#     rm -rf "$HOME/.local/zed$suffix.app"
#     mkdir -p "$HOME/.local/zed$suffix.app"
#     tar -xzf "$temp/zed-linux-$arch.tar.gz" -C "$HOME/.local/"

#     # Setup ~/.local directories
#     mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"

#     # Link the binary
#     if [ -f "$HOME/.local/zed$suffix.app/bin/zed" ]; then
#         ln -sf "$HOME/.local/zed$suffix.app/bin/zed" "$HOME/.local/bin/zed"
#     else
#         # support for versions before 0.139.x.
#         ln -sf "$HOME/.local/zed$suffix.app/bin/cli" "$HOME/.local/bin/zed"
#     fi

#     # Copy .desktop file
#     desktop_file_path="$HOME/.local/share/applications/${appid}.desktop"
#     cp "$HOME/.local/zed$suffix.app/share/applications/zed$suffix.desktop" "${desktop_file_path}"
#     sed -i "s|Icon=zed|Icon=$HOME/.local/zed$suffix.app/share/icons/hicolor/512x512/apps/zed.png|g" "${desktop_file_path}"
#     sed -i "s|Exec=zed|Exec=$HOME/.local/zed$suffix.app/libexec/zed-editor|g" "${desktop_file_path}"
# }
