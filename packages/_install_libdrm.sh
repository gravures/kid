# shellcheck disable=SC2034
REPO='https://gitlab.freedesktop.org/mesa/drm.git'
PROGRAM=libdrm
DEST=/opt/lib


function get_version() {
    if [ -e "$DEST"/version ] ; then
        cat "$DEST"/version
    else
        return 1
    fi
}


function finish() {
    version::parse "$VERSION_TAG" > version
    sudo mv -f version "$DEST"/version
}


function configure() {
    local cpuarch=${cpuarch:-"native"}
    local arch_dir="x86_64"
    local build_type='plain'
    local debug_flags=''
    local ndebug=true
    local strip_option='--strip' 

    local version
    version=$(version::parse "$VERSION_TAG")
    local libdrm_dir="$DEST/libdrm-$version"

    local native_config
    read -r -d '' native_config <<EOF
[binaries]
cmake = '/usr/bin/false'
EOF

    export CFLAGS="-march=${cpuarch} ${debug_flags} -O2 -fdebug-prefix-map=${HOME}/build=. -fstack-protector-strong -Wformat -Werror=format-security -Wall"
    export CPPFLAGS="-Wdate-time -D_FORTIFY_SOURCE=2"
    export CXXFLAGS="-march=${cpuarch} ${debug_flags} -O2 -fdebug-prefix-map=${HOME}/build=. -fstack-protector-strong -Wformat -Werror=format-security -Wall"
    export LDFLAGS="-Wl,-z,relro"

    LC_ALL=C.UTF-8 meson setup "$src_dir" \
        --wrap-mode=nodownload \
        --buildtype=$build_type \
        $strip_option \
        --native-file=<(echo "$native_config") \
        --prefix="$libdrm_dir" \
        --sysconfdir=/etc \
        --localstatedir=/var \
        --libdir="${arch_dir["64"]}" \
        -Damdgpu=enabled \
        -Dintel=enabled \
        -Dnouveau=enabled \
        -Dradeon=enabled \
        -Dvmwgfx=disabled \
        -Dman-pages=disabled \
        -Dvalgrind=disabled \
        -Dfreedreno-kgsl=false \
        -Dinstall-test-programs=false \
        -Dudev=false \
        -Dtests=false

}
