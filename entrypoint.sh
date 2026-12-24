#!/bin/sh

config_hs5t() {
cat > config_hs5t.yaml << EOF
misc:
  log-level: 'warn'
tunnel:
  name: tun0
  mtu: 9000
  ipv4: 172.17.0.1
  post-up-script: route.sh
socks5:
  address: 127.0.0.1
  port: 10808
  udp: udp
  mark: 438
EOF
}

config_route() {
    echo "#!/bin/sh" > route.sh
    chmod +x route.sh
    echo "ip route add $SERVER_IP_ADDRESS/32 via 172.16.0.1" >> route.sh
    echo "ip route del default" >> route.sh
    echo "ip route add default via 172.17.0.1" >> route.sh
}

run() {
    cd /app
    config_hs5t
    config_route
    ./hev-socks5-tunnel config_hs5t.yaml &
    ./xray run -config config_xray.json
}

run || exit 1%
