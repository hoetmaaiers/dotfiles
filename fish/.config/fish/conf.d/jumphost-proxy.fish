# Route VPN-domain traffic of CLI tools (copilot, codex, ...) through the jumphost routing proxy.
# Only set when the proxy is actually listening, so tools keep working when the jumphost is down.
if status is-interactive; and nc -z -w 1 127.0.0.1 1081 >/dev/null 2>&1
    set -gx HTTPS_PROXY http://127.0.0.1:1081
    set -gx HTTP_PROXY http://127.0.0.1:1081
    set -gx NO_PROXY localhost,127.0.0.1,::1
end
