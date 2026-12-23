# 方案C 第二块网卡 —— 待执行清单（我已备好，只等 VM 关机或你在 GUI 点一下）

## 现状确认（已实测）
- controller: ens33 被 neutron-linuxbridge 拉入 brq1d95064e-26；管理 IP 192.168.20.10 目前挂在**网桥**上
- compute:   ens33 未被桥接，192.168.20.133/24 由 DHCP 取得（ifcfg BOOTPROTO=dhcp）
- 业务子网 vm-subnetwork = 192.168.20.0/24 ← 与管理网同段，必须换
- 两台 .vmx 均已备份到本工作区：controller.vmx.orig / computing.vmx.orig
- 关键限制：VM 处于运行状态时改 .vmx 会被 VMware 覆盖；且 ethernet1.pciSlotNumber = "-1" 这一行必须先删除

## 路线一（推荐，无需关机）：VMware GUI 热添加
对每台 VM：虚拟机(M) → 设置… → 添加… → 网络适配器 → 高级(设备类型: e1000) → 网络连接: 自定义 VMnet8 (NAT) → 确定
然后 guest 内 ip -br link 会看到新口（预计 ens34）。

## 路线二（需先正常关机两台 VM）：我直接写 .vmx
把下面两行替换掉原有的 `ethernet1.pciSlotNumber = "-1"`：

ethernet1.present = "TRUE"
ethernet1.virtualDev = "e1000"
ethernet1.connectionType = "custom"
ethernet1.name = "VMnet8"
ethernet1.startConnected = "TRUE"
ethernet1.addressType = "generated"
ethernet1.allowguestconnectioncontrol = "false"

## 加好网卡后我要执行的改动（已写好脚本，随时可跑）
1. 两台 /etc/neutron/plugins/ml2/linuxbridge_agent.ini
   physical_interface_mappings=provider:ens34
2. controller: 让 ens33 彻底脱离网桥（删 NM 的 brq profile + Neutron 重配），ens33 专管管理面
3. 重建业务网到不冲突网段（建议 192.168.100.0/24）：
   openstack subnet delete vm-subnetwork
   openstack subnet create --network vm-network --subnet-range 192.168.100.0/24 \
     --gateway 192.168.100.1 --allocation-pool start=192.168.100.2,end=192.168.100.254 \
     --dhcp --dns-nameserver 192.168.20.2 vm-subnetwork
4. 清理旧实例残留端口（VM_host 仍占 192.168.20.145、myport 占 .120）
5. 重启顺序：neutron-linuxbridge-agent → openstack-nova-compute → 验证 agent alive
6. 自检：openstack server create 起一台 cirros，确认拿到 192.168.100.x + VNC 控制台可见 login:

## 已完成且验证通过的修复（集群已从瘫痪恢复）
- controller hosts/ifcfg/nova.conf/metadata_agent/openstack.cnf 全部迁到 192.168.20.10
- compute hosts 修正（原指向已死的 192.168.45.10）、serial base_url 改主机名
- MySQL bind-address=192.168.20.10 已监听，compute 可达 3306/5672
- nova-compute up、4 个 neutron agent 全 True、hypervisor computer up、cell0/cell1 未动
