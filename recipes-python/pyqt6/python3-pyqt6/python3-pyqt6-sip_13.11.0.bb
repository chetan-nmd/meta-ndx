SUMMARY = "The sip module support for PyQt6"
HOMEPAGE = "https://pypi.org/project/PyQt6-sip/"

# NOTE:
# - PyPI metadata for 13.11.0 shows BSD-2-Clause, while some downstreams label it differently.
# - If you're using Riverbank commercial sources instead of PyPI, you should NOT fetch from PyPI
#   and you should set LICENSE according to your commercial licensing/compliance needs.
LICENSE = "BSD-2-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=bc996f4e03c98eae60de43496026f863"

inherit pypi setuptools3

# 13.11.0 sdist on PyPI is named "pyqt6_sip-13.11.0.tar.gz" (lowercase),
# so use lowercase here to avoid fetch/name mismatches.
PYPI_PACKAGE = "pyqt6_sip"

SRC_URI[sha256sum] = "d463af37738bda1856c9ef513e5620a37b7a005e9d589c986c3304db4a8a14d3"

BBCLASSEXTEND = "native nativesdk"
