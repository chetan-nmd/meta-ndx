# Our app doesn't use Qt Quick 3D; remove it from the Qt6 packagegroup.
RDEPENDS:${PN}:remove = " qtquick3d qtquick3d-dev qtquick3d-examples "
