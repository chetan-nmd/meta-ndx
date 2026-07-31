# rfc3987 is GPL-3+ and only provides optional format:uri/iri validation.
# Nothing in this image validates URI formats; drop it for license compliance.
RDEPENDS:${PN}:remove = "python3-rfc3987"
