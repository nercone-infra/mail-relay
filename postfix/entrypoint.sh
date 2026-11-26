#!/bin/sh
# Renders the Postfix configuration and runs Postfix in the foreground.
set -eu

GROUPS_STRICT="X25519MLKEM768 SecP384r1MLKEM1024 SecP256r1MLKEM768 MLKEM1024 MLKEM768 secp384r1 secp256r1"

cp /etc/postfix.d/main.cf     /etc/postfix/main.cf
cp /etc/postfix.d/master.cf   /etc/postfix/master.cf
cp /etc/postfix.d/openssl.cnf /etc/postfix/openssl.cnf

# TLS of outbound connections to other mail servers (see openssl.cnf).
case "${MAIL_OUTBOUND_TLS:-strict}" in
    strict)
        postconf -e "tls_config_name = postfix_strict" \
            "tls_eecdh_auto_curves = ${GROUPS_STRICT}" \
            "tls_high_cipherlist = ECDHE-ECDSA-AES256-GCM-SHA384"
        ;;
    compatible)
        postconf -e "tls_config_name = postfix_compatible" \
            "tls_eecdh_auto_curves = ${GROUPS_STRICT} X25519" \
            "tls_high_cipherlist = ECDHE+AESGCM:ECDHE+CHACHA20:DHE+AESGCM:DHE+CHACHA20:ECDHE+AES:DHE+AES"
        ;;
    *)
        echo "postfix: MAIL_OUTBOUND_TLS must be strict or compatible" >&2
        exit 1
        ;;
esac

postfix set-permissions > /dev/null 2>&1 || true
postfix check

exec postfix start-fg
