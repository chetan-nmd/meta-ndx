# NXP demo applications (smart kitchen, voice, BT player) have no clinical
# function on Discovery, expand attack surface, and pull LGPL paramiko.
RDEPENDS:${PN}:remove = "nxp-demo-experience"
