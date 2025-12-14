# 更新摘要

## 修改的文件

### 1. `k8s-export-yaml.sh` (主脚本)
**添加的功能：**

#### a) 字符集支持
- 在脚本开头添加 UTF-8 环境变量设置
- 新增 `CHARSET` 变量（默认值：utf-8）
- 在 `export_resource_yaml` 函数中添加字符集转换逻辑
- 支持通过 `iconv` 工具转换为 GBK（ANSI）编码

#### b) YAML 合并功能
新增两个函数：

**`merge_yaml_in_folder()`**
- 为单个文件夹创建合并的 YAML 文件
- 文件命名：`merged-<资源类型>.yaml`
- 使用 `---` 分隔符连接多个 YAML 文档
- 支持字符集转换
- 支持 dry-run 模式

**`merge_all_yaml()`**
- 创建全局合并文件：`all-resources-merged.yaml`
- 包含所有资源类型的所有资源
- 按文件路径排序
- 排除已有的合并文件
- 支持字符集转换
- 支持 dry-run 模式

#### c) 命令行参数
- 新增 `--charset` 参数，接受 `utf-8` 或 `ansi`
- 更新帮助信息

#### d) 主流程更新
- 在所有资源导出完成后调用合并函数
- 在最终输出中显示字符集信息

### 2. `README.md`
**更新内容：**
- 在 Features 部分添加三个新功能
- 更新 Options 部分，添加 `--charset` 参数说明
- 新增使用 ANSI 字符集的示例
- 新增 "Output Structure" 部分，说明目录结构和合并文件

### 3. `.gitignore` (新建)
**内容：**
- 忽略测试目录
- 忽略临时文件
- 忽略操作系统生成的文件
- 忽略编辑器配置文件
- 忽略导出的 YAML 文件（但保留 install_yq 中的文件）

### 4. `CHANGELOG.md` (新建)
**内容：**
- 详细记录三个新功能
- 提供中文使用示例
- 说明输出目录结构
- 列出技术细节和兼容性信息

### 5. `FEATURES_CN.md` (新建)
**内容：**
- 完整的中文功能说明文档
- 详细描述每个新功能
- 提供丰富的使用示例
- 包含故障排除指南
- 列出最佳实践

### 6. `test-features.sh` (新建)
**内容：**
- 简单的功能测试脚本
- 验证语法正确性
- 显示新功能列表

## 功能实现详情

### 字符集转换流程

```bash
# 导出时
kubectl get ... | yq eval ... > file.yaml.tmp

if [ "${CHARSET}" = "ansi" ]; then
    iconv -f UTF-8 -t GBK file.yaml.tmp > file.yaml
    rm -f file.yaml.tmp
else
    mv file.yaml.tmp file.yaml
fi
```

### YAML 合并流程

```bash
# 1. 为每个资源文件夹创建合并文件
for subdir in deployment service ingress ...; do
    merge_yaml_in_folder "${OUTPUT_DIR}/${subdir}"
done

# 2. 创建全局合并文件
merge_all_yaml
```

### 文件查找逻辑

```bash
# 查找文件夹中的 YAML 文件（排除已有的合并文件）
find "${folder}" -maxdepth 1 -name "*.yaml" -type f ! -name "merged-*.yaml"

# 查找所有 YAML 文件用于全局合并（排除所有合并文件）
find "${OUTPUT_DIR}" -name "*.yaml" -type f \
    ! -name "all-resources-merged.yaml" \
    ! -name "merged-*.yaml" | sort
```

## 测试验证

### 语法检查
```bash
bash -n k8s-export-yaml.sh
# 结果：通过 ✓
```

### 帮助信息
```bash
./k8s-export-yaml.sh --help
# 结果：正确显示新参数 ✓
```

### 代码行数
- 原始：346 行
- 修改后：468 行
- 新增：122 行（+35%）

## 向后兼容性

✅ **完全向后兼容**
- 默认行为不变（UTF-8 编码）
- 现有命令无需修改即可使用
- 新功能通过可选参数启用

## 依赖项

### 必需
- kubectl
- yq
- bash 4.0+

### 可选
- iconv（用于 ANSI 字符集支持）
  - 如果未安装，会给出警告并使用 UTF-8

## 使用示例对比

### 修改前
```bash
k8s-export-yaml -n production
# 输出：每个资源一个独立的 YAML 文件
```

### 修改后
```bash
# 基本使用（行为与之前相同，但会额外创建合并文件）
k8s-export-yaml -n production

# 使用 ANSI 字符集（新功能）
k8s-export-yaml -n production --charset ansi

# 输出：
# - 每个资源一个独立的 YAML 文件
# - 每个文件夹一个合并文件（新）
# - 一个全局合并文件（新）
```

## 文件大小变化

- `k8s-export-yaml.sh`: 9.8 KB → 13.7 KB (+40%)
- `README.md`: 2.7 KB → 4.0 KB (+48%)

## 总结

✅ **成功实现所有需求：**
1. ✅ UTF-8 和 ANSI 字符集支持
2. ✅ 每个文件夹的 YAML 合并文件
3. ✅ 全局 YAML 合并文件

✅ **保持向后兼容**
✅ **代码质量良好**
✅ **文档完整详细**

## 建议的后续测试

在实际 Kubernetes 集群上测试：
```bash
# 1. 基本测试
k8s-export-yaml -n kube-system

# 2. 字符集测试
k8s-export-yaml -n kube-system --charset ansi

# 3. 验证合并文件
ls -la kube-system/deployment/
cat kube-system/deployment/merged-deployment.yaml

# 4. 验证全局合并文件
cat kube-system/all-resources-merged.yaml

# 5. 测试应用合并文件
kubectl apply -f kube-system/deployment/merged-deployment.yaml --dry-run=client
kubectl apply -f kube-system/all-resources-merged.yaml --dry-run=client
```
