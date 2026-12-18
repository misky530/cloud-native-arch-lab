# Week 01：破除容器黑盒 —— Linux 内核隔离与虚拟网络手搓实战

> **本周目标**：彻底撕掉 Docker 的“魔法外壳”，在 Ubuntu 24.04（Linux 6.8 内核）上亲眼看到容器在内核眼里到底是什么。  
> **时间预算**：4 个工作日晚上（每次 45 分钟）+ 1 个弹性休息日 + 周末整块 2.5 小时。

---

## Day 1（45 分钟）：云端靶场点火 & 揭穿容器的“进程假象”

### 1. 初始化你的 Ubuntu 24.04 主力机（15 分钟）
登录云服务器后执行仓库自带的一键脚本：
```bash
sudo ./scripts/bootstrap-ubuntu2404.sh
newgrp docker && source ~/.bashrc
```

### 2. 实验 A：宿主机视角看容器进程与 Namespace（15 分钟）
1. 启动一个后台 Nginx 容器：`docker run -d --name box1 nginx:1.27-alpine`
2. 在宿主机找出它的真实 PID：`PID=$(docker inspect -f '{{.State.Pid}}' box1)`
3. 查看 `/proc/$PID/ns/` 下的内核命名空间句柄（`cgroup`, `ipc`, `mnt`, `net`, `pid`, `uts`），与宿主机 `ls -l /proc/1/ns/` 对比编号。

### 3. 实验 B：不用 Docker，1 条命令造一个“容器视图”（15 分钟）
```bash
sudo unshare --pid --uts --mount --fork /bin/bash
# 在这个新 Shell 中执行：
hostname my-mini-container
mount -t proc proc /proc
ps aux          # 看看此时 PID 1 是谁？为什么宿主机其他几百个进程全消失了？
exit
```
**自检思考**（想完再找 AI 复盘）：为什么不执行 `mount -t proc proc /proc` 时，在隔离的 PID Namespace 里敲 `ps aux` 依然能看到宿主机的所有进程？

---

## Day 2（45 分钟）：Cgroups v2 亲手触发一次内核 `OOMKilled`

以后在 K8s 里看到 `OOMKilled (Exit Code 137)`，不要再猜了，今天亲手在 Ubuntu 24.04 默认启用的 **Cgroups v2** 里造一次案发现场：

1. 进入统一层级目录并创建自定义控制组：
   ```bash
   sudo mkdir -p /sys/fs/cgroup/lab-oom
   cat /sys/fs/cgroup/lab-oom/cgroup.controllers
   ```
2. 锁死内存上限为 `20MB`，并彻底禁用该组的 Swap（防止交换分区兜底）：
   ```bash
   echo $((20 * 1024 * 1024)) | sudo tee /sys/fs/cgroup/lab-oom/memory.max
   echo 0 | sudo tee /sys/fs/cgroup/lab-oom/memory.swap.max
   ```
3. 开一个新子 Shell，把自己的 PID 塞进这个笼子，然后用 Python 一次申请 50MB 内存：
   ```bash
   sudo bash -c 'echo $$ > /sys/fs/cgroup/lab-oom/cgroup.procs && python3 -c "a = bytearray(50 * 1024 * 1024)"'
   ```
4. 观察 `Killed` 输出与返回码 `echo $?`（是否为 `137` = `128 + SIGKILL(9)`？），然后立刻查内核判决书：
   ```bash
   sudo dmesg -T | tail -n 25
   cat /sys/fs/cgroup/lab-oom/memory.events
   ```
5. 清理控制组：`sudo rmdir /sys/fs/cgroup/lab-oom`

---

## Day 3（45 分钟）：OverlayFS 写时复制（CoW）实验

搞懂容器镜像为什么能秒级启动百个实例而不占百倍硬盘：

1. 创建实验目录：
   ```bash
   mkdir -p /tmp/overlay-lab/{lower1,lower2,upper,work,merged}
   echo "from base image v1" > /tmp/overlay-lab/lower1/base.txt
   echo "config=default"     > /tmp/overlay-lab/lower2/app.conf
   ```
2. 将只读镜像层（`lowerdir`）与容器读写层（`upperdir`）合并挂载到容器视图（`merged`）：
   ```bash
   sudo mount -t overlay overlay \
     -o lowerdir=/tmp/overlay-lab/lower2:/tmp/overlay-lab/lower1,upperdir=/tmp/overlay-lab/upper,workdir=/tmp/overlay-lab/work \
     /tmp/overlay-lab/merged
   ```
3. 在 `merged` 目录里：
   * 修改 `app.conf` → 去观察 `lower2/app.conf` 变没变？`upper/` 里多出了什么？
   * 删除 `base.txt` → 去 `ls -la /tmp/overlay-lab/upper` 看那个特殊的字符设备文件（`c 0, 0` Whiteout 遮罩标记）！
4. 卸载并清理：`sudo umount /tmp/overlay-lab/merged && rm -rf /tmp/overlay-lab`

---

## Day 4（45 分钟）：告别 Docker CLI —— `kind` 多节点集群与 `crictl` 透视 Pod 本质

K8s 早已移除 dockershim，考场与生产节点统一直接操作 `containerd`：

1. 拉起你的 1主2从 K8s 实验集群：
   ```bash
   kind create cluster --config configs/kind-3nodes.yaml
   k get nodes -o wide
   ```
2. 创建一个包含双容器的 Pod（模拟主应用 + Sidecar）：
   ```bash
   k run demo-pod --image=nginx:1.27-alpine
   ```
3. “钻进”该 Pod 所在的 Worker 节点内部，用 `crictl` 观察底层真相：
   ```bash
   NODE=$(k get pod demo-pod -o jsonpath='{.spec.nodeName}')
   docker exec -it "${NODE}" bash
   # 在节点内部执行：
   crictl pods
   crictl ps -a
   ```
4. **核心观察题**：为什么你只跑了 1 个 `nginx` 容器，底层却有一个叫 `pause` 的沙箱环境（PodSandbox）？用 `ps aux` 和 `ls -l /proc/<pid>/ns/net` 验证业务容器与 `pause` 容器是不是共享了同一个 Network Namespace！

---

## 周末整块实验（2.5 小时）：徒手用 `ip netns + veth pair + Linux Bridge` 搭建容器网络

> **为什么必做**：做完这个实验，后续学 Calico、Cilium、Service `iptables` 转发和 NetworkPolicy 时，你脑子里会有清晰的数据包高清地图。

### 任务要求（尝试少看答案，用 `ip --help` 或向 AI 索取思路提示）
1. 创建两个独立的网络命名空间：`ns-red` 和 `ns-blue`。
2. 创建一块宿主机虚拟网桥（虚拟交换机）：`br-lab`（分配网关 IP `10.200.0.1/24` 并拉起 `UP`）。
3. 创建两对虚拟网线（`veth pair`）：
   * `veth-red` 插进 `ns-red`（配 IP `10.200.0.2/24`），另一头 `veth-red-br` 插到宿主机网桥 `br-lab` 上；
   * `veth-blue` 插进 `ns-blue`（配 IP `10.200.0.3/24`），另一头 `veth-blue-br` 插到宿主机网桥 `br-lab` 上。
4. 在 `ns-red` 里 `ping 10.200.0.3`：
   * **常见踩坑预警**：如果在宿主机开着 Docker，可能会发现网桥上的两个命名空间明明同网段却 `ping` 不通！用 `sudo iptables -S FORWARD` 看看是不是 Docker 把默认 `FORWARD` 策略改成了 `DROP`？思考怎么优雅放行 `br-lab` 的转发流量！
5. 给两个命名空间加上默认路由指向 `10.200.0.1`，在宿主机配置一条 `iptables -t nat -A POSTROUTING` SNAT（`MASQUERADE`）规则，让 `ns-red` 里能成功 `ping 1.1.1.1`！
6. 在宿主机用 `sudo tcpdump -i br-lab -nn icmp` 抓包，并在纸上画出完整的数据包进出路径。
7. 全部调通后清理命名空间与网桥（`ip netns del ...` / `ip link del br-lab`）。
