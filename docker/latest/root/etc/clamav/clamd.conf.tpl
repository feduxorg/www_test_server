# Rendered by bin/docker-entrypoint with envsubst.
# clamdscan only needs to know where clamd listens.
TCPSocket ${CLAMAV_CLAMD_TCP_SOCKET}
TCPAddr ${CLAMAV_CLAMD_TCP_ADDRESS}
