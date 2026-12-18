# Cloud-Native & Distributed Systems Architecture Lab

> **从 Docker Compose 到 Kubernetes 内核，拿下 CKA & CKS 双证，最终贯通高可伸缩分布式系统架构。**  
> 一套专为**在职工程师 / 有娃技术人**设计的 30 周可持续实战靶场（每周约 8 小时，拒绝死记硬背与题库速通）。

---

## 一、 核心认知图谱：双线演进模型

很多工程师误以为 `Docker Compose → Kubernetes = 分布式/可伸缩系统`。实际上，**Kubernetes 只是分布式系统的“数据中心操作系统（底座）”，而非分布式业务架构本身**。本项目围绕两条主线交叉演进：

```text
【底座编排演进线】
物理单机 ──▶ VM (硬件虚拟化) ──▶ 容器 (Namespaces/Cgroups) ──▶ Compose (单机编排) ──▶ Kubernetes (跨节点集群OS)
                                                                                           │
                                                     ┌─────────────────────────────────────┤
                                                     ▼ (向内解剖：K8s 自身即顶级分布式教材)    ▼ (向外托底：算力弹性/自愈/安全边界)
                                          • etcd & Raft 强一致共识                【系统架构演进线】
                                          • 声明式 API & 水平触发调谐循环           单体应用 ──▶ 无状态化改造 (12-Factor)
                                          • List-Watch & Informer 本地缓存                  ──▶ 异步削峰 / 分布式缓存 / 数据分片
                                          • 乐观并发控制 (resourceVersion)                   ──▶ 可观测性 / 流量治理 / 混沌韧性
                                                                                            ──▶ 高可伸缩分布式系统
```

* **CKA（集群管理）+ CKS（纵深安全）**：解决底座编排、网络存储排障与内核/供应链安全（占版图 **60%**）。
* **可观测性 + 流量韧性 + 数据密集型架构（DDIA）**：解决应用与有状态数据层的水平扩展瓶颈（补齐关键 **40%**）。

---

## 二、 时间预算与双模学习法（每周 ~8 小时）

* **工作日（4 天 × 45～60 分钟 + 1 天弹性留白日）**：不做长视频催眠，只敲 **1 个独立微实验（Micro-lab）** 或精读 10 页分布式原理。
* **周末（1 个半天 × 3 小时整块时间）**：留给需要连续上下文的硬核实操（搭集群、`/chaos` 盲排故障、Killer.sh 模考、分布式压测）。
* **AI 双模铁律（极其重要）**：
  * **原理拆解 & 靶场搭建（开启 AI 超能力）**：配合本仓库的 [`AGENTS.md`](./AGENTS.md) / [`CLAUDE.md`](./CLAUDE.md)，让 AI 充当苏格拉底教练、故障注入器（`/chaos`）和第四阶段微服务脚手架生成器（`/scaffold`）。
  * **排障实操 & 考证冲刺（强制断掉 AI 盲打）**：CKA/CKS 考场严禁任何 AI 与搜索引擎。每周至少 3 次实验彻底关闭 AI，仅凭 [`docs/no-ai-muscle-memory.md`](./docs/no-ai-muscle-memory.md) 的肌肉记忆、`kubectl explain` 与官方文档解题。

---

## 三、 30 周四阶段全景打卡路线图

### 阶段一：容器底层破黑盒 & Linux 盲打断奶（第 1–2 周）
- [ ] **Week 01**：脱离 Docker 手搓容器隔离（`unshare`、`cgroups v2`、`ip netns`、`veth pair` 网桥通信）与 `containerd`/`crictl` 实操 → [实验手册](./labs/stage1-foundation/week01-container-internals.md)
- [ ] **Week 02**：Linux & Vim & OpenSSL 考场高频排障命令“脱 AI 盲打”通关 → [实验手册](./labs/stage1-foundation/week02-linux-blind-drill.md)
- **阶段真懂验收**：能徒手画出同宿主机两容器通信的数据包内核路径；不借助 AI 独立排查 systemd 服务、端口占用与 X.509 证书过期时间。

### 阶段二：吃透 K8s 分布式控制面 & 拿下 CKA（第 3–14 周）
- [ ] **Week 03–05**：亲手将一套真实 `docker-compose.yml` 全栈项目（Web + DB + Redis + 网关）拆解重构为多节点 K8s 清单（Deployment / StatefulSet / Service / Gateway API / ConfigMap / Secret / PVC）
- [ ] **Week 06–07**：周末精简版 *Kubernetes The Hard Way* + 控制面源码级机制（etcd/Raft、API Server 准入链、Controller 水平触发调谐循环、Scheduler 两阶段调度）
- [ ] **Week 08–09**：CNI 跨节点网络（Calico/Cilium）、CoreDNS、NetworkPolicy、Helm、Kustomize、CRD、`kubeadm` 集群升级与 `etcd` 快照恢复
- [ ] **Week 10–12**：启动 `/chaos cka` 模式，完成 20+ 次无 AI 限时故障盲排（覆盖 CKA 30% 排障权重）
- [ ] **Week 13–14**：完成 2 次官方 Killer.sh 高仿真模考 → **通过 CKA 认证**
- **阶段真懂验收**：拿下 CKA；能完整复述敲下 `kubectl apply` 后五大核心组件之间的异步事件流与状态收敛机制。

### 阶段三：云原生纵深防御 & 拿下 CKS（第 15–24 周）
- [ ] **Week 15–16**：控制面加固（RBAC 最小权限、API Audit 审计日志、etcd 静态加密、Kubelet 安全加固）
- [ ] **Week 17–18**：工作负载准入与零信任网络（PSA/PSS 安全基线、Cilium NetworkPolicy 默认拒绝、mTLS、Admission Webhook）
- [ ] **Week 19–20**：Linux 内核级沙箱与隔离（`Seccomp`、`AppArmor`、Capabilities 裁剪、`gVisor` RuntimeClass）
- [ ] **Week 21–22**：软件供应链安全（Trivy 扫漏、SBOM、镜像签名校验）与 **Falco（Modern eBPF）** 运行时入侵检测
- [ ] **Week 23–24**：启动 `/chaos cks` 极速加固训练 + Killer.sh 模考 → **通过 CKS 认证**（同步触发 CARE 机制自动刷新延长 CKA 有效期）
- **阶段真懂验收**：拿下 CKS；理解容器逃逸路径，能在构建期、准入期、运行期三道防线实施生产级纵深防御。

### 阶段四：跨越 K8s —— 高可伸缩分布式系统架构（第 25–30 周+）
- [ ] **Week 25–26**：流量韧性与零损演进（Readiness + `preStop` 优雅停机防闪断、PDB、拓扑分布约束、网关限流与熔断降级）
- [ ] **Week 27–28**：全链路可观测性（Prometheus + Grafana + OpenTelemetry/Jaeger）+ **KEDA** 基于消息队列积压深度的事件驱动弹性伸缩
- [ ] **Week 29**：配合《DDIA》开展 `k6` 高并发压测实战：定位无状态扩容后有状态层（DB 连接池、行锁竞争、缓存击穿、消息积压）的真实瓶颈并完成异步削峰与读写解耦改造
- [ ] **Week 30**：基于 Kubebuilder 编写一个自定义 Operator（亲手实现 Reconcile Loop，彻底圆满分布式控制面设计思想）

---

## 四、 实验环境推荐架构（Ubuntu 24.04 云端靶场）

放弃本地 Windows 折腾，推荐使用 **1 台 `8核 16G` Ubuntu 24.04 LTS 云服务器（香港/新加坡等海外地域，80G+ SSD）** 作为常驻主力机：

1. **一键初始化主力实验机**：
   ```bash
   git clone https://github.com/misky530/cloud-native-arch-lab.git
   cd cloud-native-arch-lab
   chmod +x scripts/bootstrap-ubuntu2404.sh
   sudo ./scripts/bootstrap-ubuntu2404.sh
   ```
2. **日常 85% 实验**：使用主力机上的 `kind` 秒级拉起 `1 control-plane + 2 workers` 多节点集群（详见 `configs/kind-3nodes.yaml`）。
3. **跨物理机运维实验（15%）**：在练习 `kubeadm` 多机升级与 *The Hard Way* 的周末，于同一 VPC 内按小时临时创建 2 台 `2核 4G` 按量计费节点，练完即焚。
4. **安全红线**：云服务器安全组**仅开放 `SSH (22)` 密钥登录**，严禁对公网暴露 `6443` 或 NodePort；Web UI 一律通过 VS Code Remote-SSH 端口转发或 Tailscale 访问。

---

## 五、 仓库目录结构

```text
cloud-native-arch-lab/
├── AGENTS.md                        # AI Agent 苏格拉底陪练 & /chaos 混沌注入协议 (通用规范)
├── CLAUDE.md                        # Claude Code 专用引导入口
├── configs/
│   └── kind-3nodes.yaml             # 1主2从多节点本地集群拓扑配置
├── docs/
│   └── no-ai-muscle-memory.md       # CKA/CKS 闭卷考场必背 Linux & kubectl 盲打手册
├── scripts/
│   └── bootstrap-ubuntu2404.sh      # Ubuntu 24.04 LTS 云服务器一键初始化脚本
└── labs/
    ├── stage1-foundation/           # 第 1-2 周：容器内核底层与 Linux 盲打实验
    ├── stage2-cka/                  # 第 3-14 周：Compose 迁移、控制面原理与 CKA 排障
    ├── stage3-cks/                  # 第 15-24 周：内核安全加固、供应链与 Falco 运行时检测
    └── stage4-distributed-systems/  # 第 25-30 周：可观测性、KEDA 弹性、DDIA 压测靶场与 Operator
```
