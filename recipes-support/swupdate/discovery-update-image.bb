DESCRIPTION = "Discovery OTA update image (.swu) for SWUpdate A/B update"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit swupdate-image

do_build[depends] = "fsl-image-qt6:do_image_complete"

SRC_URI = " \
    file://sw-description \
    file://post-install-a.sh \
    file://post-install-b.sh \
"

# Override the image name — class defaults to this recipe's name, not fsl-image-qt6
SWUPDATE_IMAGES = "fsl-image-qt6-imx8mp-var-dart"
SWUPDATE_IMAGES_FSTYPES[fsl-image-qt6-imx8mp-var-dart] = ".ext4.zst"
SWUPDATE_IMAGES_NOAPPEND_MACHINE[fsl-image-qt6-imx8mp-var-dart] = "1"
