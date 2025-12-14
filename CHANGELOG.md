# 更新日志 (Changelog)

## [新功能] 2024-12-14

### ✨ 主要更新

1. **UTF-8 和 ANSI 字符集支持**
   - 新增 `--charset` 参数，支持 `utf-8` 和 `ansi` 两种字符集
   - 默认使用 UTF-8 字符集
   - ANSI 模式使用 GBK 编码，适用于中文 Windows 系统
   - 自动检测 `iconv` 工具，若不可用则保持 UTF-8 编码

2. **自动合并 YAML 文件功能**
   - 为每个资源类型文件夹自动创建合并的 YAML 文件
   - 合并文件命名格式：`merged-<资源类型>.yaml`
   - 如果文件夹内没有 YAML 文件，则跳过该文件夹
   - 使用标准的 YAML 多文档分隔符 `---` 连接文件

3. **全局合并文件**
   - 在输出目录根目录创建 `all-resources-merged.yaml`
   - 包含所有命名空间导出的资源
   - 按文件路径排序，便于版本控制和查看

### 📝 使用示例

#### 基本使用（UTF-8）
```bash
k8s-export-yaml -n my-namespace
```

#### 使用 ANSI 字符集（适用于中文 Windows）
```bash
k8s-export-yaml -n my-namespace --charset ansi
```

#### 指定输出目录并使用 ANSI 编码
```bash
k8s-export-yaml -n my-namespace -o ./backup --charset ansi
```

#### 预览模式（不实际导出）
```bash
k8s-export-yaml -n my-namespace --dry-run
```

### 📂 输出目录结构

```
my-namespace/
├── deployment/
│   ├── app1.yaml
│   ├── app2.yaml
│   └── merged-deployment.yaml      # 所有 deployment 的合并文件
├── service/
│   ├── svc1.yaml
│   ├── svc2.yaml
│   └── merged-service.yaml         # 所有 service 的合并文件
├── configmap/
│   ├── config1.yaml
│   └── merged-configmap.yaml       # 所有 configmap 的合并文件
├── secret/
│   └── merged-secret.yaml          # 所有 secret 的合并文件
└── all-resources-merged.yaml        # 全局合并文件，包含所有资源
```

### 🔧 技术细节

- 字符集转换使用 `iconv` 工具
- ANSI 模式实际使用 GBK 编码
- 合并文件自动排除已有的合并文件，避免递归包含
- 支持 dry-run 模式，合并功能也会显示预览信息
- 环境变量设置：`LANG=C.UTF-8` 和 `LC_ALL=C.UTF-8`

### 🚀 兼容性

- 完全向后兼容现有功能
- 默认行为保持不变（UTF-8，不指定 charset 参数）
- 可选功能不影响核心导出逻辑
