#!/bin/sh
set -eu
if [ "${1:-}" != ufohubd ]; then
    exec gosu ufohub "$@"
fi
shift
data_dir=/home/ufohub/.ufohub
config="$data_dir/ufohub.conf"
install -d -m 0700 -o ufohub -g ufohub "$data_dir"
if [ ! -e "$config" ]; then
    umask 077
    temporary_config=$(mktemp "$data_dir/.ufohub.conf.XXXXXX")
    trap 'rm -f "$temporary_config"' EXIT
    rpc_user=$(od -An -N16 -tx1 /dev/urandom | tr -d '[:space:]')
    rpc_password=$(od -An -N32 -tx1 /dev/urandom | tr -d '[:space:]')
    test "${#rpc_user}" -eq 32
    test "${#rpc_password}" -eq 64
    cat > "$temporary_config" <<CONF
server=1
disablewallet=1
listen=1
port=15812
rpcport=15811
rpcbind=0.0.0.0
rpcallowip=10.240.2.0/24
rpcuser=$rpc_user
rpcpassword=$rpc_password
addnode=116.203.64.255
CONF
    chown ufohub:ufohub "$temporary_config"
    ln -T "$temporary_config" "$config" || test -f "$config"
    rm -f "$temporary_config"
    trap - EXIT
fi
exec gosu ufohub ufohubd -datadir="$data_dir" -conf="$config" -daemon=0 -printtoconsole "$@"
