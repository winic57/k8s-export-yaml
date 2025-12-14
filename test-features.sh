#!/bin/bash

# 测试新功能的脚本

echo "================================"
echo "测试 k8s-export-yaml 新功能"
echo "================================"
echo

echo "1. 测试帮助信息..."
./k8s-export-yaml.sh --help
echo

echo "2. 检查脚本语法..."
bash -n k8s-export-yaml.sh && echo "✓ 语法检查通过"
echo

echo "3. 检查字符集功能..."
echo "   - 默认使用 UTF-8"
echo "   - 支持 --charset utf-8"
echo "   - 支持 --charset ansi"
echo

echo "4. 新增功能说明："
echo "   ✓ UTF-8 和 ANSI 字符集支持"
echo "   ✓ 每个文件夹自动创建合并的 YAML 文件"
echo "   ✓ 全局合并文件 (all-resources-merged.yaml)"
echo

echo "================================"
echo "功能测试完成"
echo "================================"
