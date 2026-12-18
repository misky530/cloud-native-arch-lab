# Stage 2：吃透 Kubernetes 分布式控制面 & 拿下 CKA（Week 03 – Week 14）

本目录存放阶段二（第 3～14 周）的实验清单、手写 YAML 演进与复盘笔记：

* **`week03-05-compose-to-k8s/`**：将你真实的 `docker-compose.yml` 全栈项目手工拆解重构为多节点 K8s 清单（无状态 `Deployment`、有状态 `StatefulSet` + `PVC`、`Gateway API`、`ConfigMap/Secret`）。
* **`week06-07-control-plane/`**：*Kubernetes The Hard Way* 核心链路实录，深入剖析 `etcd` Raft 共识、List-Watch 与 Controller 水平触发调谐循环。
* **`week08-09-networking-helm-ops/`**：Calico/Cilium CNI 跨节点路由、CoreDNS、NetworkPolicy、Helm Chart、Kustomize、`kubeadm` 无损升级与 `etcd` 快照恢复。
* **`week10-14-chaos-and-cka/`**：20+ 次 `/chaos cka` 盲排复盘记录与 Killer.sh 模考错题本。
