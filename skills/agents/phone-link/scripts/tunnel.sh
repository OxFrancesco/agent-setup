#!/usr/bin/env bash
# Opens a Cloudflare quick tunnel to a local port for a limited time and prints its https URL.
# Usage: tunnel.sh <port> [minutes]   (default 15 minutes; the tunnel stops by itself after that)
# Stop it early: pkill -f "cloudflared tunnel --no-autoupdate --url http://localhost:<port>"
set -euo pipefail

port="${1:?usage: tunnel.sh <port> [minutes]}"
minutes="${2:-15}"
bin="$HOME/.local/bin/cloudflared"

if ! command -v cloudflared >/dev/null 2>&1 && [ ! -x "$bin" ]; then
  os="$(uname -s | tr '[:upper:]' '[:lower:]')"
  case "$(uname -m)" in
    aarch64|arm64) arch=arm64 ;;
    x86_64|amd64) arch=amd64 ;;
    *) echo "unsupported arch $(uname -m)" >&2; exit 1 ;;
  esac
  mkdir -p "$HOME/.local/bin"
  if [ "$os" = darwin ]; then
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/cf.tgz" "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-$arch.tgz"
    tar -xzf "$tmp/cf.tgz" -C "$tmp" && mv "$tmp/cloudflared" "$bin" && rm -rf "$tmp"
  else
    curl -fsSL -o "$bin" "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-$arch"
  fi
  chmod +x "$bin"
fi
cf="$(command -v cloudflared || echo "$bin")"

if ! curl -s -o /dev/null --max-time 5 "http://localhost:$port/"; then
  echo "nothing answers on http://localhost:$port/ — start the server first" >&2
  exit 1
fi

log="$(mktemp -t phone-link.XXXXXX.log)"
(setsid timeout "$((minutes * 60))" "$cf" tunnel --no-autoupdate --url "http://localhost:$port" >"$log" 2>&1 &)

for _ in $(seq 1 40); do
  url="$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' "$log" | head -1 || true)"
  [ -n "$url" ] && break
  sleep 1
done
if [ -z "${url:-}" ]; then
  echo "no tunnel URL after 40s; log: $log" >&2
  tail -20 "$log" >&2
  exit 1
fi

# The hostname takes a few seconds to exist. Look it up over DNS-over-HTTPS and pin it with --resolve: asking the
# local resolver too early caches "no such host" here for minutes, even though the link already works everywhere else.
host="${url#https://}"
code=000
for _ in $(seq 1 30); do
  ip="$(curl -s --max-time 5 -H 'accept: application/dns-json' "https://cloudflare-dns.com/dns-query?name=$host&type=A" |
    grep -o '"data":"[0-9.]*"' | head -1 | cut -d'"' -f4 || true)"
  if [ -n "$ip" ]; then
    code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 --resolve "$host:443:$ip" "$url/" || true)"
    [ "$code" != 000 ] && [ "$code" != 530 ] && break
  fi
  sleep 2
done
echo "url=$url"
echo "status=$code"
echo "closes_in=${minutes}m"
echo "log=$log"
