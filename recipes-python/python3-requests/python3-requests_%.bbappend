# chardet is LGPL-2.1+. Upstream requests 2.28 depends on charset_normalizer
# (MIT) by default and treats chardet as an optional extra; the poky recipe
# lists chardet instead. Swap the detector to drop the LGPL dependency.
RDEPENDS:${PN}:remove = "python3-chardet"
RDEPENDS:${PN} += "python3-charset-normalizer"
