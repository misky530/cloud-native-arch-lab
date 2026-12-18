# Week 02：Linux & Kubectl 考场“脱 AI 盲打”断奶周

> **本周铁律**：做本周每一个实验时，**必须先关掉所有 AI 窗口和搜索引擎**！只允许使用终端自带的 `--help`、`man`、`kubectl explain` 以及 [`docs/no-ai-muscle-memory.md`](../../docs/no-ai-muscle-memory.md)。完成后再打开 AI 复盘。

---

## Day 1（45 分钟）：Vim 极速 YAML 手术与 `kubectl explain` 字典寻宝

**限时挑战（不准用鼠标复制粘贴，纯键盘操作）**：
1. 先默写一遍开考 60 秒黄金初始化（配置 `~/.vimrc`、`alias k=kubectl`、补全和 `export do="--dry-run=client -o yaml"`）。
2. 使用 `k run secure-nginx --image=nginx:1.27-alpine $do > pod.yaml` 生成基础模板。
3. **只允许查 `k explain`**，在 15 分钟内用 `vim` 给 `pod.yaml` 准确补齐以下配置并成功在 `arch-lab` 集群跑起来：
   * Pod 级别 `securityContext`：指定 `runAsUser: 101`、`fsGroup: 101`
   * 容器级别添加 `readinessProbe`：每 5 秒对端口 `80` 路径 `/` 发起 `httpGet` 探测
   * 容器级别挂载一个 `emptyDir` 卷到 `/var/cache/nginx` 和 `/var/run`（思考：为什么改成非 root 用户 `101` 后必须挂载这两个目录 Nginx 才能启动成功？自己用 `k logs` 看报错并修复！）

---

## Day 2（45 分钟）：Systemd、日志与端口冲突盲排训练

在 Ubuntu 24.04 主力机上执行以下“自造故障”命令（复制执行即可，不用细看内容），然后**掐表 10 分钟**盲排修复：

```bash
# 一键制造一个复合故障的模拟守护服务 mock-agent
sudo bash -c 'cat <<EOF > /etc/systemd/system/mock-agent.service
[Unit]
Description=Mock Kubelet Agent Drill
After=network.target

[Service]
ExecStart=/usr/bin/python3 -m http.server 10255 --bind 127.0.0.1 --directory /var/lib/mock-agent-missing
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
mkdir -p /etc/systemd/system/mock-agent.service.d
cat <<EOF > /etc/systemd/system/mock-agent.service.d/10-override.conf
[Service]
ExecStart=
ExecStart=/usr/bin/python3 -m http.server 10255 --bind 127.0.0.1 --directory /nonexistent-dir --invalid-flag
EOF
nohup python3 -m http.server 10255 --bind 127.0.0.1 >/dev/null 2>&1 &
systemctl daemon-reload && systemctl start mock-agent || true'
```

**通关目标**：
1. 仅凭 `systemctl status`、`systemctl cat`、`journalctl -u` 和 `ss -tulpn` 找出导致 `mock-agent` 无法正常提供服务的 **3 个连续故障点**；
2. 创建 `/var/lib/mock-agent-ok` 目录，修好服务配置并杀掉抢占端口的幽灵进程，使 `curl -I http://127.0.0.1:10255` 返回 `200 OK`；
3. 练完清理：`sudo systemctl disable --now mock-agent && sudo rm -rf /etc/systemd/system/mock-agent.service* /var/lib/mock-agent-ok && sudo systemctl daemon-reload`。

---

## Day 3（45 分钟）：OpenSSL 证书解剖与 `kind` 控制面 PKI 巡检

K8s 组件间通信全靠双向 TLS（mTLS），证书问题占排障大头：

1. 进入 `kind` 控制面节点：`docker exec -it arch-lab-control-plane bash`
2. 切换到 `/etc/kubernetes/pki/` 目录，**不查 AI**，使用 `openssl x509` 和 `kubeadm certs` 回答以下 4 个问题并记录下来：
   * `apiserver.crt` 的签发者（`Issuer`）是谁？精确过期日期（`Not After`）是哪一天？
   * `apiserver.crt` 的 `Subject Alternative Name (SAN)` 里包含了哪些 DNS 域名和哪些 IP 地址？为什么访问未列入 SAN 的 IP 会报 `x509: certificate is valid for ..., not ...`？
   * `etcd/server.crt` 是由 `/etc/kubernetes/pki/ca.crt` 签发的，还是由独立的 `etcd/ca.crt` 签发的？
   * Kubelet 用来向 API Server 证明自己身份的客户端证书放在节点的哪个路径？（提示：用 `ps aux | grep kubelet` 顺藤摸瓜查 `--kubeconfig` 文件！）

---

## Day 4（45 分钟）：`kubectl` 命令式 YAML 生成 15 分钟竞速赛

准备一个空目录 `/tmp/speed-run`，**开手机倒计时 15 分钟，全程禁 AI、禁网页**，仅靠 `k create --help` / `k run --help` / `k expose --help` + `$do`，一口气生成并 `apply` 以下 6 个资源：

1. 创建 Namespace `drill`（后续资源全在 `drill` 下）。
2. 创建 ConfigMap `app-cfg`，包含键值对 `ENV=prod` 和 `LOG_LEVEL=info`。
3. 创建 Secret `db-sec`，包含 `DB_PASS=S3cr3tP@ss`。
4. 创建 Deployment `api-srv`（镜像 `nginx:1.27-alpine`，3 副本），将 `app-cfg` 所有键注入为环境变量。
5. 将 Deployment `api-srv` 暴露为 ClusterIP Service `api-svc`（Service 端口 `8080` 转发到容器端口 `80`）。
6. 启动一个一次性临时调试 Pod（`busybox:1.36`，`--rm -it --restart=Never`），在里面执行 `wget -qO- http://api-svc.drill.svc.cluster.local:8080` 验证联通！
7. 完成后删除 `drill` 命名空间；若超时超过 15 分钟，第二天重刷一遍直到压进 10 分钟以内！

---

## 周末 Boss 战（2.5 小时）：首次召唤 AI 考官执行 `/chaos` 盲测

1. 确保 `kind` 集群 `arch-lab` 正常运行（`k get nodes` 全 `Ready`）。
2. 在本仓库打开你的 AI Agent（Antigravity / Claude Code / Codex），直接发送指令：
   > `/chaos cka`（请按入门级难度注入第 1 道集群或工作负载故障，限时 12 分钟）
3. **立刻最小化 AI 窗口**，切到纯 SSH 终端开始排障。
4. 修复完成后回到 AI 窗口输入 `/verify` 交卷评分。连续通关 **3 道** 不同类型的故障（节点级、网络 Service 级、Pod 存储/配置级），阶段一即宣告圆满毕业！
