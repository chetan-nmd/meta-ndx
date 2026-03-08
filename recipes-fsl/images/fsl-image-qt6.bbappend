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

ROOTFS_POSTPROCESS_COMMAND:append = " remove_qtwayland_compositor_artifacts; "
# Closed/HAB devices: always embed the HAB-tagged boot container
#WKS_FILE:mx8-nxp-bsp = "imx-imx-boot-singlepart-hab.wks.in"

# Optional fallback (harmless if mx8-nxp-bsp override is active)
#WKS_FILE = "imx-imx-boot-singlepart-hab.wks.in"
