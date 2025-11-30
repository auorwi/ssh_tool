#!/bin/bash

# SSH 快捷连接配置脚本
# 配置后可通过 ssh name 连接到 user@xxx.xxx.xxx.xxx

set -e

SSH_DIR="$HOME/.ssh"
CONFIG_FILE="$SSH_DIR/config"
HOST_ALIAS="name"
REMOTE_HOST="xxx.xxx.xxx.xxx"
REMOTE_USER="xxx"

echo "=== SSH 快捷连接配置脚本 ==="
echo ""

# 1. 确保 .ssh 目录存在
if [ ! -d "$SSH_DIR" ]; then
    echo "创建 $SSH_DIR 目录..."
    mkdir -p "$SSH_DIR"
    chmod 700 "$SSH_DIR"
fi

# 2. 检查是否已存在 s2 配置
if [ -f "$CONFIG_FILE" ] && grep -q "^Host $HOST_ALIAS$" "$CONFIG_FILE"; then
    echo "⚠️  配置文件中已存在 Host $HOST_ALIAS，跳过添加。"
    echo "如需修改，请手动编辑: $CONFIG_FILE"
else
    # 3. 添加配置
    echo "添加 SSH 配置..."
    
    # 如果文件存在且不为空，先添加空行
    if [ -f "$CONFIG_FILE" ] && [ -s "$CONFIG_FILE" ]; then
        echo "" >> "$CONFIG_FILE"
    fi
    
    cat >> "$CONFIG_FILE" << EOF
Host $HOST_ALIAS
    HostName $REMOTE_HOST
    User $REMOTE_USER
    Port 22
    ServerAliveInterval 60
    ServerAliveCountMax 3
    AddKeysToAgent yes
    UseKeychain yes
EOF
    
    chmod 600 "$CONFIG_FILE"
    echo "✅ SSH 配置已添加"
fi

# 4. 检查是否有 SSH 密钥
echo ""
if [ ! -f "$SSH_DIR/id_rsa" ] && [ ! -f "$SSH_DIR/id_ed25519" ]; then
    echo "未检测到 SSH 密钥，是否生成新密钥？(y/n)"
    read -r answer
    if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
        echo "生成 ED25519 密钥（更安全、更快）..."
        ssh-keygen -t ed25519 -C "$(whoami)@$(hostname)" -f "$SSH_DIR/id_ed25519"
        echo "✅ 密钥已生成"
        KEY_FILE="$SSH_DIR/id_ed25519"
    fi
else
    if [ -f "$SSH_DIR/id_ed25519" ]; then
        KEY_FILE="$SSH_DIR/id_ed25519"
    else
        KEY_FILE="$SSH_DIR/id_rsa"
    fi
    echo "✅ 检测到已有密钥: $KEY_FILE"
fi

# 5. 询问是否复制公钥到服务器
echo ""
echo "是否将公钥复制到远程服务器以实现免密登录？(y/n)"
read -r copy_key
if [ "$copy_key" = "y" ] || [ "$copy_key" = "Y" ]; then
    echo "正在复制公钥到 $REMOTE_USER@$REMOTE_HOST..."
    echo "（需要输入远程服务器密码）"
    ssh-copy-id -i "${KEY_FILE}.pub" "$REMOTE_USER@$REMOTE_HOST"
    echo "✅ 公钥已复制"
fi

# 6. 完成
echo ""
echo "=== 配置完成 ==="
echo ""
echo "现在你可以使用以下命令连接服务器："
echo ""
echo "    ssh $HOST_ALIAS"
echo ""
echo "其他常用命令："
echo "    scp 文件 $HOST_ALIAS:~/           # 上传文件到服务器"
echo "    scp $HOST_ALIAS:~/文件 ./         # 下载文件到本地"
echo "    ssh $HOST_ALIAS 'ls -la'          # 远程执行命令"
echo ""

# 7. 测试连接
echo "是否测试连接？(y/n)"
read -r test_conn
if [ "$test_conn" = "y" ] || [ "$test_conn" = "Y" ]; then
    echo "测试连接..."
    ssh -o ConnectTimeout=10 "$HOST_ALIAS" "echo '✅ 连接成功！当前服务器时间:' && date"
fi