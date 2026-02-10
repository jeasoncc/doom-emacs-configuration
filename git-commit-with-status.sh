#!/bin/bash
# Git commit wrapper with status marking
# Usage: ./git-commit-with-status.sh <status> <message>
# Example: ./git-commit-with-status.sh normal "修复了 PDF 导出问题"
# Example: ./git-commit-with-status.sh abnormal "临时修复，需要进一步测试"

STATUS=$1
MESSAGE=$2

if [ -z "$STATUS" ] || [ -z "$MESSAGE" ]; then
    echo "用法: $0 <status> <message>"
    echo "  status: normal 或 abnormal"
    echo "  message: 提交信息"
    echo ""
    echo "示例:"
    echo "  $0 normal \"修复了 PDF 导出问题\""
    echo "  $0 abnormal \"临时修复，需要进一步测试\""
    exit 1
fi

# 验证状态
if [ "$STATUS" != "normal" ] && [ "$STATUS" != "abnormal" ]; then
    echo "错误: 状态必须是 'normal' 或 'abnormal'"
    exit 1
fi

# 构建提交信息
COMMIT_MSG="[$STATUS] $MESSAGE"

# 执行 git commit
git commit -m "$COMMIT_MSG"

echo ""
echo "✓ 提交完成: $COMMIT_MSG"
