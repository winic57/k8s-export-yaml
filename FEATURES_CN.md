# 新功能说明文档

## 功能概述

本次更新为 k8s-export-yaml 工具添加了三个主要功能：

### 1. 字符集支持（UTF-8 和 ANSI）

#### 功能描述
- 支持 UTF-8 和 ANSI（GBK）两种字符集
- 通过 `--charset` 参数指定字符集
- 默认使用 UTF-8 字符集

#### 使用场景
- **UTF-8**：适用于 Linux、macOS 和现代 Windows 系统
- **ANSI（GBK）**：适用于中文 Windows 系统，特别是使用记事本或旧版编辑器查看 YAML 文件时

#### 命令示例
```bash
# 使用默认 UTF-8 字符集
k8s-export-yaml -n production

# 显式指定 UTF-8
k8s-export-yaml -n production --charset utf-8

# 使用 ANSI（GBK）字符集
k8s-export-yaml -n production --charset ansi
```

#### 技术实现
- 使用 `iconv` 工具进行字符集转换
- ANSI 模式使用 GBK 编码
- 如果系统未安装 `iconv`，会给出警告并保持 UTF-8 编码
- 设置环境变量 `LANG=C.UTF-8` 和 `LC_ALL=C.UTF-8` 确保默认使用 UTF-8

---

### 2. 文件夹级别的 YAML 合并

#### 功能描述
- 为每个资源类型文件夹自动创建一个合并的 YAML 文件
- 合并文件包含该文件夹内所有独立的资源 YAML 文件
- 如果文件夹内没有 YAML 文件，则跳过该文件夹

#### 命名规则
合并文件命名格式：`merged-<资源类型>.yaml`

例如：
- `deployment/merged-deployment.yaml`
- `service/merged-service.yaml`
- `configmap/merged-configmap.yaml`

#### 目录结构示例
```
my-namespace/
├── deployment/
│   ├── app1.yaml
│   ├── app2.yaml
│   ├── app3.yaml
│   └── merged-deployment.yaml      # 包含 app1、app2、app3 的合并文件
├── service/
│   ├── svc1.yaml
│   ├── svc2.yaml
│   └── merged-service.yaml         # 包含 svc1、svc2 的合并文件
└── configmap/
    ├── config1.yaml
    └── merged-configmap.yaml       # 包含 config1 的合并文件
```

#### 文件格式
使用标准的 YAML 多文档格式，文档之间使用 `---` 分隔符：

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app1
...
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app2
...
```

#### 使用场景
- 批量应用某一类型的所有资源：`kubectl apply -f deployment/merged-deployment.yaml`
- 快速查看某类型的所有资源配置
- 版本控制和备份

---

### 3. 全局 YAML 合并

#### 功能描述
- 在输出目录的根目录创建一个全局合并文件
- 文件名：`all-resources-merged.yaml`
- 包含所有命名空间导出的所有资源

#### 目录结构示例
```
my-namespace/
├── deployment/
│   ├── app1.yaml
│   ├── app2.yaml
│   └── merged-deployment.yaml
├── service/
│   ├── svc1.yaml
│   ├── svc2.yaml
│   └── merged-service.yaml
├── configmap/
│   ├── config1.yaml
│   └── merged-configmap.yaml
└── all-resources-merged.yaml        # 包含所有资源的全局合并文件
```

#### 合并顺序
- 按文件路径字母顺序排序
- 先按资源类型文件夹排序（configmap、daemonset、deployment 等）
- 同一文件夹内按资源名称排序

#### 排除规则
- 不包含已经创建的合并文件（`merged-*.yaml`）
- 避免递归包含

#### 使用场景
- 一次性部署整个命名空间的所有资源：`kubectl apply -f all-resources-merged.yaml`
- 完整备份命名空间配置
- 命名空间迁移和克隆
- 灾难恢复

---

## 完整使用示例

### 示例 1：基本导出（UTF-8）
```bash
k8s-export-yaml -n production
```

**输出：**
- 每个资源的独立 YAML 文件
- 每个文件夹的合并文件（`merged-*.yaml`）
- 全局合并文件（`all-resources-merged.yaml`）
- 所有文件使用 UTF-8 编码

### 示例 2：ANSI 编码导出
```bash
k8s-export-yaml -n production --charset ansi
```

**输出：**
- 同上，但所有文件使用 GBK（ANSI）编码
- 适合在中文 Windows 系统上使用记事本查看

### 示例 3：指定输出目录
```bash
k8s-export-yaml -n production -o /backup/k8s/production --charset utf-8
```

### 示例 4：预览模式
```bash
k8s-export-yaml -n production --dry-run
```

**效果：**
- 显示将要执行的操作
- 不实际创建任何文件
- 包括合并操作的预览

---

## 技术细节

### 字符集转换
- 使用 `iconv` 命令行工具
- 转换命令：`iconv -f UTF-8 -t GBK input.yaml > output.yaml`
- 如果转换失败，保留原始 UTF-8 文件

### 文件合并逻辑
```bash
# 为每个文件夹合并
for subdir in deployment service ingress configmap secret pv pvc storageclass daemonset statefulset job; do
    merge_yaml_in_folder "${OUTPUT_DIR}/${subdir}"
done

# 创建全局合并文件
merge_all_yaml
```

### 排除模式
- 查找文件时排除已有的合并文件：
  ```bash
  find "${folder}" -maxdepth 1 -name "*.yaml" -type f ! -name "merged-*.yaml"
  ```

### Dry-run 支持
- 所有新功能都支持 `--dry-run` 模式
- 会显示将要创建的合并文件路径
- 不实际写入任何文件

---

## 兼容性

### 向后兼容
- 完全向后兼容现有用法
- 默认行为不变（UTF-8 编码）
- 不指定 `--charset` 时使用 UTF-8

### 依赖项
- **必需**：`kubectl`、`yq`、`bash` 4.0+
- **可选**：`iconv`（用于 ANSI 字符集转换）
  - 如果未安装 `iconv`，ANSI 模式会回退到 UTF-8 并给出警告

### 系统支持
- Linux：✓ 完全支持
- macOS：✓ 完全支持
- Windows (WSL)：✓ 完全支持
- Windows (Git Bash)：✓ 支持（需要 iconv）

---

## 故障排除

### 问题 1：字符集转换失败
**症状：** 看到警告 "iconv not found, keeping UTF-8 encoding"

**解决方案：**
```bash
# Ubuntu/Debian
sudo apt-get install libc-bin

# CentOS/RHEL
sudo yum install glibc-common

# macOS
brew install libiconv
```

### 问题 2：合并文件为空
**可能原因：**
- 文件夹中没有 YAML 文件
- 所有资源导出失败

**检查：**
```bash
# 查看日志输出
k8s-export-yaml -n my-namespace

# 检查是否有导出的文件
ls -la my-namespace/deployment/
```

### 问题 3：中文乱码
**Windows 记事本显示乱码：**
- 使用 `--charset ansi` 参数
- 或使用支持 UTF-8 的编辑器（如 VS Code、Notepad++）

---

## 最佳实践

1. **备份场景**：使用 UTF-8 编码，便于版本控制
   ```bash
   k8s-export-yaml -n production -o backup/$(date +%Y%m%d)
   ```

2. **Windows 环境**：使用 ANSI 编码
   ```bash
   k8s-export-yaml -n production --charset ansi
   ```

3. **快速部署**：使用合并文件
   ```bash
   # 部署单个资源类型
   kubectl apply -f my-namespace/deployment/merged-deployment.yaml
   
   # 部署整个命名空间
   kubectl apply -f my-namespace/all-resources-merged.yaml
   ```

4. **命名空间克隆**：
   ```bash
   # 导出原命名空间
   k8s-export-yaml -n production -o production-backup
   
   # 修改命名空间名称
   sed -i 's/namespace: production/namespace: staging/g' production-backup/all-resources-merged.yaml
   
   # 创建新命名空间并应用
   kubectl create namespace staging
   kubectl apply -f production-backup/all-resources-merged.yaml
   ```
