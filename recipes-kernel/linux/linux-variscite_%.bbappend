# This append is required because inherently the image at uboot loads imx8mp-var-dart-dt8mcustomboard.dtb but after making rev 2 needed patches...
# ...we also need to sign imx8mp-var-dart-1.x-dt8mcustomboard.dtb for secure boot to work on rev 1 boards.
FILES:${KERNEL_PACKAGE_NAME}-image += "/boot/Image_1x.gz"

do_sign_kernel:append:mx8mp-nxp-bsp() {
    IMG=${B}/arch/arm64/boot/Image
    DTB_1X=${B}/arch/arm64/boot/dts/freescale/imx8mp-var-dart-1.x-dt8mcustomboard.dtb

    if [ -f "${DTB_1X}" ]; then
        # Pad 1.x DTB
        ${WORKDIR}/align_image.sh ${DTB_1X}
        cp ${DTB_1X}-pad ${DTB_1X}

        # Build HAB blocks
        HAB_BLOCK_KERNEL=$(create_hab_block 0x40480000 ${IMG}_pad_ivt)
        HAB_BLOCK_DTB_1X=$(create_hab_block 0x43000000 ${DTB_1X})

        # Create CSF for 1.x - start from original
        CSF_1X=${IMG}.csf.1x
        cp ${IMG}.csf ${CSF_1X}

        # Remove entire Blocks section including continuation lines
        sed -i '/^    Blocks /d' ${CSF_1X}
        sed -i '/^[[:space:]]*0x/d' ${CSF_1X}

        # Append new blocks
        echo "    Blocks = ${HAB_BLOCK_KERNEL}, \\" >> ${CSF_1X}
        echo "             ${HAB_BLOCK_DTB_1X}" >> ${CSF_1X}

        # Sign
        cd ${WORKDIR} && ${WORKDIR}/cst/release/linux64/bin/cst \
            -i ${CSF_1X} -o ${IMG}.csf.1x.bin

        # Assemble signed image
        cat ${IMG}_pad_ivt ${IMG}.csf.1x.bin > ${IMG}_signed_1x
        gzip -f ${IMG}_signed_1x
        cp ${IMG}_signed_1x.gz ${IMG}_1x.gz
    fi
}

do_install:append() {
    if [ -f "${B}/arch/arm64/boot/Image_1x.gz" ]; then
        install -m 0644 ${B}/arch/arm64/boot/Image_1x.gz ${D}/boot/Image_1x.gz
    fi
}

do_deploy:append() {
    if [ -f "${B}/arch/arm64/boot/Image_1x.gz" ]; then
        install -m 0644 ${B}/arch/arm64/boot/Image_1x.gz ${DEPLOYDIR}/Image_1x.gz
    fi
}
