PREFIX?=	/usr/local
MANDIR?=	${PREFIX}/share/man/man8

install:
	install -d ${DESTDIR}${PREFIX}/sbin ${DESTDIR}${MANDIR}
	install -m 555 bectl-diff ${DESTDIR}${PREFIX}/sbin/bectl-diff
	install -m 444 bectl-diff.8 ${DESTDIR}${MANDIR}/bectl-diff.8

uninstall:
	rm -f ${DESTDIR}${PREFIX}/sbin/bectl-diff ${DESTDIR}${MANDIR}/bectl-diff.8

lint:
	sh -n bectl-diff
	mandoc -Tlint -W warning bectl-diff.8
	if command -v shellcheck >/dev/null; then shellcheck -s sh bectl-diff; \
	else echo "shellcheck not installed (pkg install hs-ShellCheck), skipped"; fi

.PHONY: install uninstall lint
