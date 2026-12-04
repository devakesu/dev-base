#!/usr/bin/env bash
# Shared DevContainer post-create helper sourced/invoked by per-project init_workspace.sh
set -e

dev_init_common() {
    local target_dir="${1:-$PWD}"
    shift || true
    local volume_dirs=("$@")

    # 1. Silence sudo hint & map unnamed host GIDs
    touch "$HOME/.sudo_as_admin_successful" "$HOME/.hushlogin" 2>/dev/null || true
    for gid in $(id -G 2>/dev/null); do
        if ! getent group "$gid" >/dev/null 2>&1; then
            sudo groupadd -g "$gid" "host-group-$gid" 2>/dev/null || true
        fi
    done

    # 2. Ensure mounted volume target dirs have vscode ownership (non-recursive fast check)
    for vdir in "${volume_dirs[@]}"; do
        [ -z "$vdir" ] && continue
        if [ ! -d "$vdir" ]; then
            sudo mkdir -p "$vdir" 2>/dev/null || true
        fi
        if [ -d "$vdir" ] && [ "$(stat -c '%u' "$vdir" 2>/dev/null)" != "$(id -u)" ]; then
            sudo chown -R vscode:vscode "$vdir" 2>/dev/null || true
            sudo chmod -R 775 "$vdir" 2>/dev/null || true
        fi
    done

    # 3. Git config diversion
    if [ ! -L "$HOME/.gitconfig" ]; then
        if [ -f "$HOME/.gitconfig" ]; then
            mv "$HOME/.gitconfig" "$HOME/.gitconfig_local"
        else
            touch "$HOME/.gitconfig_local"
        fi
        ln -sf "$HOME/.gitconfig_local" "$HOME/.gitconfig"
    fi
    chmod 644 "$HOME/.gitconfig_local" 2>/dev/null || true

    # 4. SSH Agent & commit signing
    local has_ssh_key=false
    local clean_key=""
    if [ -S "${SSH_AUTH_SOCK:-}" ] && ssh-add -L >/dev/null 2>&1; then
        clean_key=$(ssh-add -L 2>/dev/null | tr -d '\r' | head -n 1 || true)
        if [ -n "$clean_key" ]; then
            has_ssh_key=true
            git config --global user.signingkey "$clean_key"
            git config --global gpg.format ssh
            git config --global commit.gpgsign true
            git config --global tag.gpgsign true
        fi
    fi

    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    touch "$HOME/.ssh/known_hosts" && chmod 644 "$HOME/.ssh/known_hosts"
    for host in github.com gitlab.com; do
        ssh-keygen -F "$host" -f "$HOME/.ssh/known_hosts" >/dev/null 2>&1 || \
            ssh-keyscan -t ed25519,ecdsa,rsa "$host" >> "$HOME/.ssh/known_hosts" 2>/dev/null || true
    done

    # 5. Git identity fallback
    local current_name current_email auto_email
    current_name=$(git config --global user.name 2>/dev/null || true)
    current_email=$(git config --global user.email 2>/dev/null || true)
    if [ -z "$current_name" ] || [ -z "$current_email" ]; then
        if [ -t 0 ]; then
            [ -z "$current_name" ] && read -rp "Enter Git Name: " current_name && git config --global user.name "$current_name"
            [ -z "$current_email" ] && read -rp "Enter Git Email: " current_email && git config --global user.email "$current_email"
        else
            auto_email=$(ssh-add -L 2>/dev/null | awk '{print $3}' | grep "@" | head -n 1 || true)
            [ -z "$current_name" ] && git config --global user.name "${GIT_NAME:-User}"
            [ -z "$current_email" ] && git config --global user.email "${GIT_EMAIL:-${auto_email:-dev@example.com}}"
        fi
    fi

    if [ "$has_ssh_key" = true ]; then
        local final_email allowed_file="$HOME/.ssh/allowed_signers"
        final_email=$(git config --global user.email 2>/dev/null || echo "*")
        mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
        echo "${final_email:-*} ${clean_key}" > "$allowed_file"
        chmod 600 "$allowed_file"
        git config --global gpg.ssh.allowedSignersFile "$allowed_file"
    fi

    # 6. Safe directory
    git config --global --add safe.directory "$target_dir" 2>/dev/null || true

    # 7. Direnv & Infisical helper in ~/.bashrc
    if ! grep -q 'direnv hook bash' "$HOME/.bashrc" 2>/dev/null; then
        cat << 'EOF' >> "$HOME/.bashrc"

# Direnv shell hook
if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook bash)"
    eval "$(direnv export bash 2>/dev/null)"
fi
EOF
    fi

    if ! grep -q 'infisical_auth()' "$HOME/.bashrc" 2>/dev/null; then
        cat << 'EOF' >> "$HOME/.bashrc"

infisical_auth() {
  local client_id="${1:-${INFISICAL_SECRETS_UNIVERSAL_AUTH_CLIENT_ID:-${INFISICAL_UNIVERSAL_AUTH_CLIENT_ID:-}}}"
  local client_secret="${2:-${INFISICAL_SECRETS_UNIVERSAL_AUTH_CLIENT_SECRET:-${INFISICAL_UNIVERSAL_AUTH_CLIENT_SECRET:-}}}"
  if [ -z "$client_id" ] || [ -z "$client_secret" ] || [ "$client_id" = "<YOUR_CLIENT_ID>" ]; then
    return 0
  fi
  if command -v infisical >/dev/null 2>&1; then
    local token
    token=$(infisical login --method=universal-auth --client-id="$client_id" --client-secret="$client_secret" --plain --silent 2>/dev/null)
    if [ -n "$token" ]; then
      export INFISICAL_TOKEN="$token"
      echo "🔐 Infisical authenticated."
    fi
  fi
}
EOF
    fi

    if [ -f "$target_dir/.envrc" ] && command -v direnv >/dev/null 2>&1; then
        (cd "$target_dir" && direnv allow .) 2>/dev/null || true
    fi
}

dev_sync_extensions() {
    local primary_cli="" binary_path installed_exts ext ext_lower
    if command -v code >/dev/null 2>&1; then
        primary_cli="code"
    elif command -v antigravity >/dev/null 2>&1; then
        primary_cli="antigravity"
    elif command -v cursor >/dev/null 2>&1; then
        primary_cli="cursor"
    else
        while IFS= read -r binary_path; do
            if [ -n "$binary_path" ] && "$binary_path" --version >/dev/null 2>&1; then
                primary_cli="$binary_path"
                break
            fi
        done < <(find "$HOME/.vscode-server" "$HOME/.antigravity-server" "$HOME/.antigravity-ide-server" "$HOME/.cursor-server" -type f -executable \( -name "code-server" -o -name "antigravity-server" -o -name "antigravity-ide-server" -o -name "cursor-server" \) 2>/dev/null || true)
    fi

    [ -z "$primary_cli" ] && return 0

    installed_exts=$("$primary_cli" --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]' || true)
    for ext in "$@"; do
        ext_lower=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
        if ! echo "$installed_exts" | grep -q "^${ext_lower}$"; then
            "$primary_cli" --install-extension "$ext" --force >/dev/null 2>&1 || true
        fi
    done
}

dev_write_mcp_configs() {
    local extra_json="${1:-}"
    [ -z "$extra_json" ] && extra_json="{}"
    mkdir -p "$HOME/.gemini/config" "$HOME/.gemini/antigravity" "$HOME/.config/Claude" "$HOME/.cursor"
    local cfg
    for cfg in \
        "$HOME/.gemini/config/mcp_config.json" \
        "$HOME/.gemini/antigravity/mcp_config.json" \
        "$HOME/.config/Claude/claude_desktop_config.json" \
        "$HOME/.cursor/mcp.json"
    do
        [ ! -f "$cfg" ] && echo '{"mcpServers":{}}' > "$cfg"
        python3 -c '
import json, sys
cfg_path, extra_raw = sys.argv[1], sys.argv[2]
try:
    with open(cfg_path, "r") as f:
        data = json.load(f)
except Exception:
    data = {}
servers = data.setdefault("mcpServers", {})
servers.setdefault("github", {"command": "github-mcp-server", "args": ["stdio"]})
servers.setdefault("MCP_DOCKER", {"command": "docker", "args": ["mcp", "gateway", "run"]})
servers["context7"] = {"type": "http", "url": "https://mcp.context7.com/mcp", "serverUrl": "https://mcp.context7.com/mcp"}
servers.setdefault("sentry", {"command": "sentry", "args": ["mcp"]})
servers.setdefault("redis", {"command": "redis-mcp-server", "args": ["--url", "redis://localhost:6379/0"]})
servers["cloudflare"] = {"type": "http", "url": "https://mcp.cloudflare.com/mcp", "serverUrl": "https://mcp.cloudflare.com/mcp"}
extra = json.loads(extra_raw)
servers.update(extra)
with open(cfg_path, "w") as f:
    json.dump(data, f, indent=2)
' "$cfg" "$extra_json" 2>/dev/null || true
    done
}
