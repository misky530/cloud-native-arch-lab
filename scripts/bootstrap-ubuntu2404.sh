#!/usr/bin/env bash
# ==============================================================================
# Ubuntu 24.04 LTS Cloud Lab Bootstrap Script (8C16G Recommended)
# Target: CKA -> CKS -> High-Scalability Distributed Systems Lab
# Supports: amd64 & arm64 | Idempotent execution
# ==============================================================================
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "❌ 请使用 sudo 运行此脚本: sudo ./scripts/bootstrap-ubuntu2404.sh"
  exit 1
fi

TARGET_USER="${SUDO_USER:-root}"
TARGET_HOME="$(getent passwd "${TARGET_USER}" | cut -d: -f6)"
ARCH="$(dpkg --print-architecture)" # amd64 or arm64

echo "🚀 [1/6] 更新系统源并安装 Linux 内核实验与排障基础工具集 (${ARCH})..."
apt-get update -y
apt-get install -y \
  ca-certificates curl gnupg lsb-release apt-transport-https \
  git vim jq tmux htop tree unzip tar socat conntrack \
  iproute2 iputils-ping dnsutils netcat-openbsd tcpdump strace lsof \
  apparmor apparmor-utils seccomp bash-completion

echo "🐳 [2/6] 安装 Docker Engine 与 Containerd (用于 kind 多节点集群与容器底层实验)..."
if ! command -v docker &>/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  echo \
    "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${VERSION_CODENAME}") stable" > /etc/apt/sources.list.d/docker.list
  apt-get update -y
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

if [[ "${TARGET_USER}" != "root" ]]; then
  usermod -aG docker "${TARGET_USER}"
fi
systemctl enable --now docker

echo "🔧 [3/6] 安装 crictl (K8s 节点级 CRI 排障必备工具)..."
CRICTL_VERSION="v1.32.0"
if ! command -v crictl &>/dev/null; then
  curl -fsSL "https://github.com/kubernetes-sigs/cri-tools/releases/download/${CRICTL_VERSION}/crictl-${CRICTL_VERSION}-linux-${ARCH}.tar.gz" \
    | tar -C /usr/local/bin -xz
fi
cat <<'EOF' > /etc/crictl.yaml
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
debug: false
EOF

echo "☸️  [4/6] 安装最新稳定版 kubectl、kind 与 Helm..."
if ! command -v kubectl &>/dev/null; then
  K8S_STABLE="$(curl -L -s https://dl.k8s.io/release/stable.txt)"
  curl -fsSL "https://dl.k8s.io/release/${K8S_STABLE}/bin/linux/${ARCH}/kubectl" -o /usr/local/bin/kubectl
  chmod +x /usr/local/bin/kubectl
fi

KIND_VERSION="v0.27.0"
if ! command -v kind &>/dev/null; then
  curl -fsSL "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-${ARCH}" -o /usr/local/bin/kind
  chmod +x /usr/local/bin/kind
fi

if ! command -v helm &>/dev/null; then
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

echo "内核参数调优 [5/6] 提升 inotify 句柄上限（防止多节点 kind 集群出现 too many open files）..."
cat <<'EOF' > /etc/sysctl.d/99-k8s-kind.conf
fs.inotify.max_user_watches = 524288
fs.inotify.max_user_instances = 512
net.ipv4.ip_forward = 1
EOF
sysctl --system >/dev/null

echo "⌨️  [6/6] 为用户 ${TARGET_USER} 配置考场同款 Vim 与 kubectl 自动补全..."
VIMRC="${TARGET_HOME}/.vimrc"
if [[ ! -f "${VIMRC}" ]]; then
  cat <<'EOF' > "${VIMRC}"
set tabstop=2
set shiftwidth=2
set expandtab
set autoindent
set number
syntax on
EOF
  chown "${TARGET_USER}:${TARGET_USER}" "${VIMRC}"
fi

BASHRC="${TARGET_HOME}/.bashrc"
if ! grep -q "K8S-LAB-SETUP" "${BASHRC}"; then
  cat <<'EOF' >> "${BASHRC}"

# --- K8S-LAB-SETUP ---
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
export do="--dry-run=client -o yaml"
EOF
fi

echo ""
echo "✅ Ubuntu 24.04 云原生实验环境初始化完成！"
echo "👉 下一步："
echo "   1. 重新登录 SSH（或执行 'newgrp docker && source ~/.bashrc'）让用户组与别名生效"
echo "   2. 拉起 1主2从 多节点集群: kind create cluster --config configs/kind-3nodes.yaml"
echo "   3. 验证节点状态: k get nodes -o wide"
