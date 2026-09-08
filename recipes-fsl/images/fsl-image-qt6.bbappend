# R&D-only tooling. Set NDX_RD_TOOLS = "0" in local.conf for production images.
# The config override must be structurally ABSENT from production builds -
# it would otherwise let a device keep running a superseded assay recipe.
NDX_RD_TOOLS ??= "1"

IMAGE_INSTALL:append = " ${@bb.utils.contains('NDX_RD_TOOLS', '1', 'config-backup', '', d)}"

# Remove Qt Quick 3D (GPL/commercial module) since the app doesn't use it
IMAGE_INSTALL:remove = " \
  qtquick3d qtquick3d-plugins qtquick3d-qmlplugins \
  qtquick3d-dev qtquick3d-staticdev qtquick3d-examples \
"



# Optional: remove Qt Declarative (QML engine) if not needed (enable after testing)
# IMAGE_INSTALL:remove:append = " \
#   qtdeclarative qtdeclarative-plugins qtdeclarative-qmlplugins \
#   qtdeclarative-dev qtdeclarative-staticdev \
# "

remove_qtwayland_compositor_artifacts () {
    rm -f ${IMAGE_ROOTFS}${libdir}/libQt6WaylandCompositor.so.*
    rm -f ${IMAGE_ROOTFS}${libdir}/libQt6WaylandEglCompositorHwIntegration.so.*
    rm -rf ${IMAGE_ROOTFS}${libdir}/qml/QtWayland/Compositor
    rm -rf ${IMAGE_ROOTFS}${libdir}/plugins/wayland-graphics-integration-server
}

# Create persistent data directory
create_data_novel_dir() {
    install -d ${IMAGE_ROOTFS}/data/novel
    chmod 755 ${IMAGE_ROOTFS}/data/novel
}

add_fstab_entries() {
    # Mount persistent data partition
    echo "LABEL=data    /data/novel  ext4  defaults,noatime  0  0" \
        >> ${IMAGE_ROOTFS}/etc/fstab
    # Prevent standby slots from auto-mounting
    echo "LABEL=root_a  /mnt/root_a  ext4  noauto,ro  0  0" \
        >> ${IMAGE_ROOTFS}/etc/fstab
    echo "LABEL=root_b  /mnt/root_b  ext4  noauto,ro  0  0" \
        >> ${IMAGE_ROOTFS}/etc/fstab
}

# hwclock -s in rc.local
add_hwclock_to_rclocal() {
    if ! grep -q "hwclock" ${IMAGE_ROOTFS}/etc/rc.local; then
        # Remove exit 0, add hwclock line, add exit 0 back
        grep -v "^exit 0" ${IMAGE_ROOTFS}/etc/rc.local > ${IMAGE_ROOTFS}/etc/rc.local.tmp
        echo "hwclock -s --noadjfile --utc || true" >> ${IMAGE_ROOTFS}/etc/rc.local.tmp
        echo "exit 0" >> ${IMAGE_ROOTFS}/etc/rc.local.tmp
        mv ${IMAGE_ROOTFS}/etc/rc.local.tmp ${IMAGE_ROOTFS}/etc/rc.local
        chmod 0755 ${IMAGE_ROOTFS}/etc/rc.local
    fi
}

# Ship correct ntp.conf
install_ntp_conf() {
    cat > ${IMAGE_ROOTFS}/etc/ntp.conf <<'EOF'
server 0.pool.ntp.org iburst
server 1.pool.ntp.org iburst
server 2.pool.ntp.org iburst
server 3.pool.ntp.org iburst
EOF
}

add_weston_rotation() {
    cat >> ${IMAGE_ROOTFS}/etc/xdg/weston/weston.ini <<'EOF'

[output]
name=LVDS-1
transform=rotate-180
EOF
}

# Record the image version on the device so the OTA agent and Discovery
# can report what is actually running. Independent of the Discovery
# application version in /opt/discovery/config/version.yml.
write_ndx_image_version() {
    echo "${NDX_IMAGE_VERSION}" > ${IMAGE_ROOTFS}/etc/ndx-image-version
}

write_ndx_release_json() {
    app_ver="$(sed -n \
        's/^Software Version:[[:space:]]*//p' \
        ${IMAGE_ROOTFS}/opt/discovery/config/version.yml 2>/dev/null \
        | head -n 1)"

    [ -n "$app_ver" ] || app_ver="unknown"

    if [ -f "${IMAGE_ROOTFS}/etc/swupdate/swu-pub.pem" ]; then
        key_fp="$(sha256sum \
            ${IMAGE_ROOTFS}/etc/swupdate/swu-pub.pem \
            | awk '{print $1}')"
    else
        key_fp="none"
    fi

    printf '%s\n' \
        '{' \
        "  \"image_version\": \"${NDX_IMAGE_VERSION}\"," \
        "  \"app_version\": \"${app_ver}\"," \
        "  \"distro\": \"${DISTRO}\"," \
        "  \"machine\": \"${MACHINE}\"," \
        "  \"rd_tools\": \"${NDX_RD_TOOLS}\"," \
        "  \"swu_pubkey_sha256\": \"${key_fp}\"" \
        '}' \
        > ${IMAGE_ROOTFS}/etc/ndx-release.json

    chmod 0644 ${IMAGE_ROOTFS}/etc/ndx-release.json
}
# ============================================================
# CUPS Configuration
# ============================================================
configure_cups() {
    # Enable cups.service directly
    install -d ${IMAGE_ROOTFS}/etc/systemd/system/multi-user.target.wants
    ln -sf /lib/systemd/system/cups.service \
        ${IMAGE_ROOTFS}/etc/systemd/system/multi-user.target.wants/cups.service

    # Add SystemGroup to cups-files.conf
    sed -i '1s/^/SystemGroup root lpadmin\n/' \
        ${IMAGE_ROOTFS}/etc/cups/cups-files.conf

    # Add root to lpadmin group
    sed -i 's/^lpadmin:x:\([0-9]*\):\(.*\)/lpadmin:x:\1:\2,root/' \
        ${IMAGE_ROOTFS}/etc/group || true

    # Replace cupsd.conf completely
    cat > ${IMAGE_ROOTFS}/etc/cups/cupsd.conf <<'EOF'
LogLevel debug2
MaxLogSize 1m
Listen localhost:631
Listen /run/cups/cups.sock
Browsing Yes
BrowseLocalProtocols dnssd
DefaultAuthType Basic
WebInterface Yes
<Location />
Order allow,deny
Allow from all
</Location>
<Location /admin>
AuthType Default
Order allow,deny
Allow from 127.0.0.1
Allow from ::1
Require user @SYSTEM
</Location>
<Location /admin/conf>
AuthType Default
Order allow,deny
Allow from 127.0.0.1
Allow from ::1
Require user @SYSTEM
</Location>
<Location /admin/log>
AuthType Default
Order allow,deny
Allow from 127.0.0.1
Allow from ::1
Require user @SYSTEM
</Location>
EOF

    # Create ipps symlink
    if [ ! -e ${IMAGE_ROOTFS}/usr/libexec/cups/backend/ipps ]; then
        cd ${IMAGE_ROOTFS}/usr/libexec/cups/backend && \
            ln -s ipp ipps && \
            chmod 0555 ipps || true
    fi
}

ROOTFS_POSTPROCESS_COMMAND:append = " remove_qtwayland_compositor_artifacts; create_data_novel_dir; add_fstab_entries; add_hwclock_to_rclocal; install_ntp_conf; add_weston_rotation; configure_cups; write_ndx_image_version; write_ndx_release_json;"
# Bumping the version must rebuild the rootfs
do_rootfs[vardeps] += "NDX_IMAGE_VERSION NDX_RD_TOOLS"

# Closed/HAB devices: always embed the HAB-tagged boot container
#WKS_FILE:mx8-nxp-bsp = "imx-imx-boot-singlepart-hab.wks.in"

# Optional fallback (harmless if mx8-nxp-bsp override is active)
#WKS_FILE = "imx-imx-boot-singlepart-hab.wks.in"
WKS_FILE:mx8-nxp-bsp = "imx-imx-boot-ab-data.wks.in"
WKS_FILE = "imx-imx-boot-ab-data.wks.in"
