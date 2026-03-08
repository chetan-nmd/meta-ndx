do_configure:prepend() {
    # Remove Qt 6.7+ UnixProcessFlag enums
    sed -i '/CreateNewSession,/d' ${S}/sip/QtCore/qprocess.sip
    sed -i '/DisconnectControllingTerminal,/d' ${S}/sip/QtCore/qprocess.sip
    sed -i '/ResetIds,/d' ${S}/sip/QtCore/qprocess.sip
    sed -i '/DisableCoreDumps,/d' ${S}/sip/QtCore/qprocess.sip
}


do_install:prepend() {
    # Copy LICENSE to build directory where sip-distinfo expects it
    cp ${S}/LICENSE ${B}/LICENSE
}
