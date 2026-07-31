# meta-ndx/recipes-python/python3-pycognito/python3-pycognito_2024.5.1.bb
SUMMARY = "Python class to integrate Boto3's Cognito client"
HOMEPAGE = "https://github.com/pvizeli/pycognito"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"

PYPI_PACKAGE = "pycognito"
SRC_URI[sha256sum] = "e211c66698c2c3dc8680e95107c2b4a922f504c3f7c179c27b8ee1ab0fc23ae4"

inherit pypi setuptools3

RDEPENDS:${PN} += "\
    python3-boto3 \
    python3-requests \
    python3-envs \
    python3-pyjwt \
"
