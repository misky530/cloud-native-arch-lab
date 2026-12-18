# CKA / CKS 闭卷考场“脱 AI 盲打”肌肉记忆清单

> **核心原则**：在 CKA / CKS 的 120 分钟远程监考终端中，**没有 AI、没有 Google、没有个人笔记**。  
> 以下所有操作必须练到**无需思考参数、手指自动敲出**的程度。

---

## 一、 开考前 60 秒黄金初始化（每次练习都先敲一遍）

进入考场终端的第一件事，配置 `vim` 缩进与 `kubectl` 自动补全：

```bash
# 1. Vim 防缩进灾难配置（Tab 自动转 2 个空格，自动对齐）
cat <<'EOF' > ~/.vimrc
set tabstop=2
set shiftwidth=2
set expandtab
set autoindent
set number
EOF

# 2. kubectl 别名与 Tab 补全（官方文档 Cheat Sheet 第一页也可复制，但背下来只需 10 秒）
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k

# 3. 导出高频干跑参数环境变量，省去每道题重复敲 25 个字母
export do="--dry-run=client -o yaml"
```

使用效果：
```bash
k run nginx --image=nginx:1.27 $do > pod.yaml
k create deploy web --image=nginx:1.27 --replicas=3 $do > deploy.yaml
```

---

## 二、 Vim 改 YAML 救命快捷键（严禁一行行按空格！）

| 场景 | 按键操作（Normal 模式下） |
| :--- | :--- |
| 显示/隐藏行号 | `:set nu` / `:set nonu` |
| 粘贴外部文本防阶梯错位 | 粘贴前先敲 `:set paste`，粘完敲 `:set nopaste` |
| **整块代码向右/向左缩进 2 格** | 按 `V`（大写）上下选中多行，按 `>`（右移）或 `<`（左移），按 `.` 重复上一次移动 |
| 快速跳到第 42 行 / 文件末尾 / 文件开头 | `42G` / `G` / `gg` |
| 搜索关键字并跳转下一个/上一个 | `/securityContext` 回车 → `n`（下一个）/ `N`（上一个） |
| 撤销 / 重做 | `u`（撤销） / `Ctrl + r`（重做） |

---

## 三、 Linux 节点级排障 5 大金刚（不问 AI 必须会背）

当遇到 `Node NotReady`、组件起不来、网络不通时，按此固定流水线排查：

### 1. Systemd 服务与配置文件定位（修 Kubelet / Containerd 必考）
```bash
systemctl status kubelet                 # 看运行状态及加载了哪个 drop-in 配置文件！
systemctl cat kubelet                    # 直接打印完整的 service 文件和覆盖参数（神器！）
journalctl -u kubelet -xe --no-pager     # 看报错原因（证书错？端口占用？cgroup 驱动不一致？swap 没关？）
systemctl daemon-reload && systemctl enable --now kubelet
```

### 2. 容器运行时底层排障（API Server 挂了连 `kubectl` 都用不了时）
```bash
crictl ps -a                             # 查看所有底层容器（含刚退出的 Exited 静态 Pod！）
crictl logs <CONTAINER_ID>               # 直接看挂掉的 kube-apiserver / etcd 报错日志
crictl inspect <CONTAINER_ID>            # 查看挂载路径与运行时参数
```
> 静态 Pod 默认清单目录永远在：**`/etc/kubernetes/manifests/`**（改完保存 Kubelet 会自动重建，若没动静就重启 kubelet）。

### 3. 网络、端口与进程追踪
```bash
ss -tulpn                                # 查所有 TCP/UDP 监听端口及对应 PID（替代旧版 netstat）
ss -tulpn | grep 6443                    # 快速确认 API Server 是否在监听
ip addr                                  # 看网卡与 CNI 网桥 IP
ip route                                 # 看跨节点 Pod 网段路由表
ps aux | grep kube-apiserver             # 直接从运行进程参数里抓证书路径、etcd 地址、审计日志路径！
```

### 4. X.509 证书有效期与域名校验（CKA/CKS 高频）
```bash
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -text -noout
# 重点看三行：Issuer（签发者）、Validity（Not Before / Not After 是否过期）、Subject Alternative Name（包含的 IP/DNS）

kubeadm certs check-expiration           # kubeadm 集群一键检查全套证书过期时间
```

### 5. 文件检索与文本过滤
```bash
grep -rn "audit-log" /etc/kubernetes/    # 递归搜索配置项在哪一个文件和行号
find /etc -name "*seccomp*" 2>/dev/null  # 查找配置文件位置（屏蔽权限报错）
```

---

## 四、 `kubectl` 考场提速三板斧

### 1. 忘了 YAML 字段层级？别翻网页，直接问终端内置字典！
```bash
k explain pod.spec.securityContext
k explain pod.spec.containers.livenessProbe
k explain networkpolicy.spec.egress --recursive   # 一键打印完整字段树与类型！
```

### 2. 秒级定位故障与事件排序
```bash
k get nodes -o wide
k get pods -A -o wide
k describe pod <pod-name> -n <ns>        # 90% 的调度/挂载/拉镜像错误都在最底部的 Events 里！
k get events -A --sort-by='.lastTimestamp'
k logs <pod-name> -c <container-name> --previous  # 看 CrashLoopBackOff 上一次崩溃前的遗言！
```

### 3. 切集群 Context（每道题开头必敲！漏敲等于白做 0 分！）
考场每道题上方都会给一条 `kubectl config use-context xxx`，**养成条件反射：读题第一秒先复制执行切换 context！**

### 4. 强制极速删除顽固 Pod（省下 30 秒优雅等待期）
```bash
k delete pod <name> --grace-period=0 --force
```
