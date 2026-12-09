PKG_CODE="SSTxdmcp"
VERSION="1.1.5"
URL="https://xorg.freedesktop.org/archive/individual/lib/libXdmcp-1.1.5.tar.xz"
SHA256="d8a5222828c3adab70adf69a5583f1d32eb5ece04304f7f8392b6a353aa2228c"

build_libxdmcp() {
    banner "Building: libXdmcp ${VERSION}"
    local staging_destination="${STAGING}/libxdmcp"
    rm -rf "$staging_destination" "${WORK}/libXdmcp-${VERSION}"

    download "${URL}" "${SOURCES}/libXdmcp-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/libXdmcp-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libXdmcp-${VERSION}.tar.xz"

    # Same X11 cross-compile workarounds as libXau.
    # --without-libbsd: Solaris 7 has no libbsd.
    std_cross_build libxdmcp "${WORK}/libXdmcp-${VERSION}" "$staging_destination" \
        --disable-static \
        --without-libbsd \
        XORG_MACROS_CFLAGS=" " \
        XORG_MACROS_LIBS=" " \
        XDMCP_CFLAGS="${COMMON_X11_CFLAGS}" \
        XDMCP_LIBS="${COMMON_X11_LDFLAGS}"

    # Stage for downstream (libxcb needs libXdmcp)
    cp -rP "${staging_destination}${PREFIX}/lib"/libXdmcp.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/xdmcp.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/libxdmcp"
}
