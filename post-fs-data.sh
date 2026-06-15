# Certificates are collected during post-fs-data so that they are auto-mounted on top of /system for non-conscrypt devices
MODDIR=${0%/*}
SYS_CERT_DIR=/system/etc/security/cacerts

log() {
    echo "$(date '+%m-%d %H:%M:%S ')" "$@" >> $MODDIR/log.txt
}

collect_user_certs(){

    mkdir -p $MODDIR$SYS_CERT_DIR

    # Clean directory so that deleted certs actually disappear
    rm -rf $MODDIR$SYS_CERT_DIR/*

    log "Grabbing user certs"
    USER_CERT_COUNT=0
    # Add the user-defined certs, looping over all available users
    for dir in /data/misc/user/*; do
        if [ -d "$dir/cacerts-added" ]; then
            for cert in "$dir/cacerts-added"/*; do
                cp "$cert" $MODDIR$SYS_CERT_DIR/
                log "Grabbing user cert: $(basename "$cert")"
                USER_CERT_COUNT=$((USER_CERT_COUNT + 1))
            done
        fi
    done
}

main(){
    echo "" > $MODDIR/log.txt
    log "MagiskTrustUserCerts - post-fs-data.sh"

    collect_user_certs

    log "Grabbing /system certs"
    cp $SYS_CERT_DIR/* $MODDIR$SYS_CERT_DIR

    STAGING_TOTAL=$(ls -1 $MODDIR$SYS_CERT_DIR | wc -l)
    log "Summary: $USER_CERT_COUNT user cert(s) collected, $STAGING_TOTAL total file(s) in staging"
    if [ "$USER_CERT_COUNT" -eq 0 ]; then
        log "WARNING: No user certificates found. Please install user CA certificates via Settings > Security > Install from storage first."
    fi
}
main