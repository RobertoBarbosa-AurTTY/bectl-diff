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

.PHONY: install uninstall lint
