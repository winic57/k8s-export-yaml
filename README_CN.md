# k8s-export-yaml - Kubernetes 资源导出工具

一个便捷的 CLI 工具，用于将 Kubernetes 命名空间中的所有资源配置导出为 YAML 文件。

## ✨ 主要特性

- 🚀 一键导出命名空间中的所有 K8s 资源
- 🌐 **支持 UTF-8 和 ANSI (GBK) 字符集**
- 📦 **自动为每个资源类型文件夹创建合并文件**
- 🔗 **自动创建全局合并文件（包含所有资源）**
- 🎯 支持多种资源类型：
  - Deployments、Services、Ingresses
  - ConfigMaps、Secrets
  - PersistentVolumes、PersistentVolumeClaims、StorageClasses
  - DaemonSets、StatefulSets、Jobs
- 🧹 自动清理 YAML 中的运行时数据（uid、resourceVersion 等）
- 📊 显示资源导出统计
- 🔍 支持 dry-run 预览模式

## 📋 系统要求

- `kubectl` - Kubernetes 命令行工具
- `bash` 4.0+
- `iconv`（可选，用于字符集转换）

## 🚀 安装

```bash
git clone https://github.com/xiaowenxiao/k8s-export-yaml.git
cd k8s-export-yaml
chmod +x install.sh
./install.sh
```

## 📖 使用方法

### 基本用法

```bash
# 导出命名空间（默认 UTF-8 编码）
k8s-export-yaml -n your-namespace

# 使用 ANSI (GBK) 编码（适用于中文 Windows）
k8s-export-yaml -n your-namespace --charset ansi

# 指定输出目录
k8s-export-yaml -n your-namespace -o /backup/k8s

# 预览模式（不实际导出）
k8s-export-yaml -n your-namespace --dry-run
```

### 命令行参数

```
用法: k8s-export-yaml [-n namespace] [-o output-dir] [--dry-run] [--charset charset]

参数:
  -n, --namespace    目标 Kubernetes 命名空间（必需）
  -o, --output       YAML 文件输出目录（默认: ./<namespace>）
  --dry-run          预览模式，不实际导出
  --charset          字符集（utf-8 或 ansi，默认: utf-8）
```

## 📂 输出目录结构

```
your-namespace/
├── deployment/
│   ├── app1.yaml
│   ├── app2.yaml
│   └── merged-deployment.yaml         # 所有 deployment 的合并文件 ⭐
├── service/
│   ├── svc1.yaml
│   ├── svc2.yaml
│   └── merged-service.yaml            # 所有 service 的合并文件 ⭐
├── configmap/
│   ├── config1.yaml
│   └── merged-configmap.yaml          # 所有 configmap 的合并文件 ⭐
├── ...
└── all-resources-merged.yaml           # 全局合并文件（所有资源）⭐⭐
```

## 💡 使用场景

### 1. 命名空间备份
```bash
k8s-export-yaml -n production -o backups/production-$(date +%Y%m%d)
```

### 2. 批量部署单个资源类型
```bash
# 只部署所有 deployment
kubectl apply -f production/deployment/merged-deployment.yaml

# 部署整个命名空间
kubectl apply -f production/all-resources-merged.yaml
```

### 3. 命名空间克隆
```bash
# 导出 production
k8s-export-yaml -n production -o /tmp/prod

# 修改命名空间名称
sed -i 's/namespace: production/namespace: staging/g' /tmp/prod/all-resources-merged.yaml

# 部署到 staging
kubectl create namespace staging
kubectl apply -f /tmp/prod/all-resources-merged.yaml
```

### 4. Windows 环境查看（避免中文乱码）
```bash
k8s-export-yaml -n production --charset ansi
# 现在可以用 Windows 记事本打开，中文正常显示
```

## 🔧 字符集说明

### UTF-8（默认）
- ✅ 跨平台标准格式
- ✅ Git 友好
- ✅ 现代编辑器完全支持
- ⚠️ 旧版 Windows 记事本可能显示中文乱码

### ANSI (GBK)
- ✅ 所有 Windows 版本记事本正确显示中文
- ✅ 适合纯中文环境
- ⚠️ 不是国际标准
- ⚠️ 在非中文系统上可能乱码

## 📝 合并文件说明

### 文件夹级别合并文件
- 文件名格式：`merged-<资源类型>.yaml`
- 包含该文件夹内的所有资源
- 使用标准 YAML 多文档格式（`---` 分隔）
- 可直接用于 `kubectl apply`

### 全局合并文件
- 文件名：`all-resources-merged.yaml`
- 包含所有导出的资源
- 按路径排序（先资源类型，再资源名）
- 适合一次性部署整个命名空间

## ⚠️ 注意事项

1. **字符集转换** 需要 `iconv` 工具
   - Ubuntu/Debian: `sudo apt-get install libc-bin`
   - CentOS/RHEL: `sudo yum install glibc-common`
   - macOS: `brew install libiconv`

2. **合并文件** 不包含已有的合并文件，避免递归

3. **Dry-run 模式** 所有功能（包括合并）都支持预览

## 🤝 贡献

欢迎提交 Pull Request！对于重大更改，请先开 issue 讨论。

## 📝 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 📚 更多文档

- [CHANGELOG.md](CHANGELOG.md) - 更新日志
- [FEATURES_CN.md](FEATURES_CN.md) - 详细功能说明
- [DEMO_CN.md](DEMO_CN.md) - 使用演示和示例
- [UPDATE_SUMMARY_CN.md](UPDATE_SUMMARY_CN.md) - 更新摘要

## 🙏 致谢

- [kubectl](https://kubernetes.io/docs/reference/kubectl/overview/) - Kubernetes 命令行工具
- [yq](https://github.com/mikefarah/yq) - YAML 处理器

---
为 Kubernetes 社区用 ❤️ 制作
