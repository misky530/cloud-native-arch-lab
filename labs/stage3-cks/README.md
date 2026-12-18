# Stage 3：云原生纵深防御 & 拿下 CKS（Week 15 – Week 24）

本目录存放阶段三（第 15～24 周）的安全加固策略、内核沙箱配置与运行时入侵检测规则：

* **`week15-16-control-plane-hardening/`**：RBAC 最小权限审计、API Server Audit Policy、etcd 静态加密（EncryptionConfiguration）、Kubelet 安全基线。
* **`week17-18-psa-zero-trust/`**：Pod Security Admission（`restricted` 基线）、Cilium/Calico 默认拒绝（Default-Deny）网络微隔离、Admission Webhook。
* **`week19-20-kernel-sandboxing/`**：自定义 `Seccomp` 系统调用白名单、`AppArmor` Profile、Capabilities 裁剪与 `gVisor (runsc)` RuntimeClass 隔离。
* **`week21-24-supply-chain-falco/`**：Trivy 镜像扫漏、SBOM 清单、自定义 **Falco（Modern eBPF）** 威胁检测规则与 `/chaos cks` 限时加固冲刺。
