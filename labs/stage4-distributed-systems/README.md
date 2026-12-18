# Stage 4：跨越 K8s —— 高可伸缩分布式系统架构靶场（Week 25 – Week 30+）

> 在本阶段，可在 AI 助手中开启 **`/scaffold` 模式** 快速生成微服务与压测脚手架代码，将全部精力投入到**分布式系统架构设计、瓶颈定位与混沌容错验证**。

## 核心演练模块
1. **`01-resilience-zero-downtime/`**：高并发流量下的零损滚动发布（Readiness + `preStop` 延迟摘流、PDB、跨拓扑域容灾、网关限流与熔断）。
2. **`02-observability-and-keda/`**：Prometheus + Grafana + OpenTelemetry（Jaeger 全链路追踪），配合 **KEDA** 基于 Kafka/Redis 队列积压深度的事件驱动秒级扩缩容。
3. **`03-ddia-bottleneck-lab/`**：基于 `k6` 的万级并发压测实验——复现无状态 Pod 扩容 10 倍后有状态数据层（连接池耗尽、热点行锁、缓存击穿）的雪崩现场，落地读写解耦、二级缓存与 Outbox/Saga 最终一致性改造。
4. **`04-custom-operator/`**：基于 Kubebuilder 编写一个自定义 Controller，亲手实现声明式 API 的 Reconcile 调谐状态机。
