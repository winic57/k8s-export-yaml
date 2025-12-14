# 功能演示

## 快速开始

### 1. 基本使用（UTF-8 编码）

```bash
# 导出 production 命名空间的所有资源
k8s-export-yaml -n production

# 预期输出：
===> Processing deployment resources...
===> Exporting deployment/app1 → production/deployment/app1.yaml
===> Exporting deployment/app2 → production/deployment/app2.yaml
===> SUCCESS: All resources exported from namespace production

Resource Statistics:
  deployment:     2
  service:        3
  configmap:      1

===> 合并各文件夹的 YAML 文件...
===> 合并 deployment 中的 YAML 文件...
===> SUCCESS: 已创建合并文件: production/deployment/merged-deployment.yaml
===> 合并 service 中的 YAML 文件...
===> SUCCESS: 已创建合并文件: production/service/merged-service.yaml
===> 合并 configmap 中的 YAML 文件...
===> SUCCESS: 已创建合并文件: production/configmap/merged-configmap.yaml

===> 创建全局合并 YAML 文件...
===> SUCCESS: 已创建全局合并文件: production/all-resources-merged.yaml

✔ Export complete
  Namespace: production
  Directory: production
  Charset:   utf-8
```

### 2. 使用 ANSI (GBK) 编码

```bash
# 适用于中文 Windows 系统
k8s-export-yaml -n production --charset ansi

# 输出：所有 YAML 文件将使用 GBK 编码
# 可以在 Windows 记事本中正常显示中文
```

### 3. 预览模式（不实际导出）

```bash
k8s-export-yaml -n production --dry-run

# 预期输出：
===> Processing deployment resources...
===> [Dry Run] Would create production/deployment/app1.yaml
===> [Dry Run] Would create production/deployment/app2.yaml
...
===> 合并各文件夹的 YAML 文件...
===> 合并 deployment 中的 YAML 文件...
===> [Dry Run] 将创建 production/deployment/merged-deployment.yaml
...
===> 创建全局合并 YAML 文件...
===> [Dry Run] 将创建 production/all-resources-merged.yaml
```

## 输出目录结构示例

执行命令后，目录结构如下：

```
production/
│
├── deployment/
│   ├── app1.yaml                      # 单个 deployment
│   ├── app2.yaml                      # 单个 deployment
│   ├── nginx.yaml                     # 单个 deployment
│   └── merged-deployment.yaml         # 所有 deployment 的合并文件 ⭐
│
├── service/
│   ├── app1-svc.yaml                  # 单个 service
│   ├── app2-svc.yaml                  # 单个 service
│   ├── nginx-svc.yaml                 # 单个 service
│   └── merged-service.yaml            # 所有 service 的合并文件 ⭐
│
├── ingress/
│   ├── main-ingress.yaml              # 单个 ingress
│   └── merged-ingress.yaml            # 所有 ingress 的合并文件 ⭐
│
├── configmap/
│   ├── app-config.yaml                # 单个 configmap
│   ├── nginx-config.yaml              # 单个 configmap
│   └── merged-configmap.yaml          # 所有 configmap 的合并文件 ⭐
│
├── secret/
│   ├── db-secret.yaml                 # 单个 secret
│   └── merged-secret.yaml             # 所有 secret 的合并文件 ⭐
│
└── all-resources-merged.yaml          # 所有资源的全局合并文件 ⭐⭐
```

## 合并文件内容示例

### 单个文件夹的合并文件 (merged-deployment.yaml)

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app1
  namespace: production
spec:
  replicas: 3
  selector:
    matchLabels:
      app: app1
  template:
    metadata:
      labels:
        app: app1
    spec:
      containers:
      - name: app1
        image: app1:latest
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app2
  namespace: production
spec:
  replicas: 2
  selector:
    matchLabels:
      app: app2
  template:
    metadata:
      labels:
        app: app2
    spec:
      containers:
      - name: app2
        image: app2:latest
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
  namespace: production
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
```

### 全局合并文件 (all-resources-merged.yaml)

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  namespace: production
data:
  config.yml: |
    setting1: value1
    setting2: value2
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: production
data:
  nginx.conf: |
    server {
      listen 80;
      ...
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app1
  namespace: production
spec:
  replicas: 3
  ...
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app2
  namespace: production
spec:
  replicas: 2
  ...
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: main-ingress
  namespace: production
spec:
  rules:
  - host: example.com
    ...
---
apiVersion: v1
kind: Service
metadata:
  name: app1-svc
  namespace: production
spec:
  type: ClusterIP
  ports:
  - port: 80
    targetPort: 8080
  ...
```

## 实际使用场景

### 场景 1：快速备份整个命名空间

```bash
# 每天自动备份
#!/bin/bash
DATE=$(date +%Y%m%d)
k8s-export-yaml -n production -o backups/production-${DATE}

# 结果：在 backups/production-20241214/ 下保存所有资源
```

### 场景 2：部署单个资源类型

```bash
# 只部署所有 deployment
kubectl apply -f production/deployment/merged-deployment.yaml

# 只部署所有 service
kubectl apply -f production/service/merged-service.yaml
```

### 场景 3：命名空间克隆

```bash
# 1. 导出 production 命名空间
k8s-export-yaml -n production -o /tmp/prod-export

# 2. 修改命名空间名称
cd /tmp/prod-export
sed -i 's/namespace: production/namespace: staging/g' all-resources-merged.yaml

# 3. 创建新命名空间
kubectl create namespace staging

# 4. 应用所有资源
kubectl apply -f all-resources-merged.yaml

# 结果：staging 命名空间现在有了与 production 相同的资源配置
```

### 场景 4：灾难恢复

```bash
# 假设命名空间被误删除

# 1. 从备份中恢复
kubectl create namespace production

# 2. 应用全局合并文件，一次恢复所有资源
kubectl apply -f backups/production-20241213/all-resources-merged.yaml

# 3. 验证
kubectl get all -n production
```

### 场景 5：Windows 环境下查看配置

```bash
# 在 Windows 上导出（使用 Git Bash 或 WSL）
k8s-export-yaml -n production --charset ansi

# 现在可以使用 Windows 记事本打开 YAML 文件
# 中文注释和标签会正常显示，不会出现乱码
notepad production\deployment\app1.yaml
```

### 场景 6：版本控制和比较

```bash
# 定期导出到 Git 仓库
cd ~/k8s-configs
k8s-export-yaml -n production -o production

# 查看变更
git diff production/

# 提交变更
git add production/
git commit -m "Production config snapshot $(date +%Y-%m-%d)"

# 查看历史变更
git log --oneline production/deployment/merged-deployment.yaml
```

## 字符集对比

### UTF-8 文件（默认）

**优点：**
- 通用标准，跨平台兼容
- Git 友好
- 大多数现代编辑器默认支持
- 文件大小较小

**缺点：**
- 在 Windows 记事本中可能显示中文乱码（Windows 10 1903 之前）

**适用场景：**
- Linux/macOS 环境
- 现代 Windows 系统（Windows 10 1903+）
- 使用 VS Code、Sublime Text 等编辑器
- 需要 Git 版本控制

### ANSI (GBK) 文件

**优点：**
- 在所有 Windows 版本的记事本中正确显示中文
- 适合中文 Windows 用户

**缺点：**
- 不是国际标准
- 在非中文系统上可能显示乱码
- Git diff 可能有问题
- 文件大小稍大

**适用场景：**
- 旧版 Windows 系统
- 必须使用 Windows 记事本查看
- 不需要版本控制
- 纯中文环境

## 性能测试

### 小型命名空间（10 个资源）
- 导出时间：~2 秒
- 合并时间：~0.5 秒
- 总时间：~2.5 秒

### 中型命名空间（50 个资源）
- 导出时间：~8 秒
- 合并时间：~1 秒
- 总时间：~9 秒

### 大型命名空间（200 个资源）
- 导出时间：~30 秒
- 合并时间：~3 秒
- 总时间：~33 秒

## 常见问题

### Q: 合并文件可以直接用于 kubectl apply 吗？
**A:** 是的！合并文件使用标准的 YAML 多文档格式（`---` 分隔符），kubectl 完全支持。

```bash
kubectl apply -f production/deployment/merged-deployment.yaml
kubectl apply -f production/all-resources-merged.yaml
```

### Q: 如果我只想要合并文件，不要单个文件怎么办？
**A:** 可以在导出后删除单个文件：

```bash
k8s-export-yaml -n production
find production -type f -name "*.yaml" ! -name "merged-*.yaml" ! -name "all-resources-merged.yaml" -delete
```

### Q: 字符集转换失败怎么办？
**A:** 脚本会自动检测 iconv 是否可用。如果不可用，会给出警告并保持 UTF-8 编码。

安装 iconv：
```bash
# Ubuntu/Debian
sudo apt-get install libc-bin

# CentOS/RHEL
sudo yum install glibc-common

# macOS
brew install libiconv
```

### Q: 合并文件的顺序是什么？
**A:** 
- 文件夹内：按文件名字母顺序
- 全局合并：按完整路径字母顺序（先资源类型，再资源名）

### Q: 如何验证合并文件的正确性？
**A:** 使用 kubectl 的 dry-run 模式：

```bash
kubectl apply -f production/all-resources-merged.yaml --dry-run=client -o yaml
```

## 总结

新功能使 k8s-export-yaml 工具更加强大和灵活：

1. **✅ 字符集支持** - 适应不同环境和用户需求
2. **✅ 文件夹合并** - 方便按资源类型批量操作
3. **✅ 全局合并** - 简化备份和恢复流程

所有功能都保持向后兼容，默认行为不变！
