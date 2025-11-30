# SSH 快捷连接配置工具

一个用于快速配置 SSH 连接别名的 Bash 脚本，让你可以通过简单的命令（如 `ssh name`）连接到远程服务器，而无需每次都输入完整的服务器地址和用户名。

## 功能特性

- ✅ 自动配置 SSH config 文件，添加服务器别名
- ✅ 自动检测或生成 SSH 密钥（支持 ED25519 和 RSA）
- ✅ 一键复制公钥到远程服务器，实现免密登录
- ✅ 智能检测已存在的配置，避免重复添加
- ✅ 连接测试功能，验证配置是否成功
- ✅ 支持 macOS Keychain 集成

## 使用方法

### 1. 配置脚本

在使用前，请先编辑 `ssh_tool.sh` 文件，修改以下变量：

```bash
HOST_ALIAS="name"              # SSH 连接别名（如：my-server）
REMOTE_HOST="xxx.xxx.xxx.xxx"  # 远程服务器 IP 或域名
REMOTE_USER="xxx"              # 远程服务器用户名
```

### 2. 运行脚本

```bash
chmod +x ssh_tool.sh
./ssh_tool.sh
```

### 3. 使用配置好的连接

配置完成后，你可以使用以下方式连接服务器：

```bash
# 基本连接
ssh name

# 上传文件到服务器
scp 文件 name:~/

# 从服务器下载文件
scp name:~/文件 ./

# 远程执行命令
ssh name 'ls -la'
```

## 脚本工作流程

1. **检查并创建 .ssh 目录**：确保 `~/.ssh` 目录存在且权限正确
2. **检查现有配置**：避免重复添加相同的 Host 配置
3. **添加 SSH 配置**：在 `~/.ssh/config` 文件中添加服务器配置
4. **密钥管理**：
   - 检测是否已有 SSH 密钥
   - 如果没有，可选择生成新的 ED25519 密钥
5. **公钥复制**：可选择将公钥复制到远程服务器，实现免密登录
6. **连接测试**：可选择测试连接是否成功

## 配置说明

脚本会在 `~/.ssh/config` 文件中添加如下配置：

```
Host name
    HostName xxx.xxx.xxx.xxx
    User xxx
    Port 22
    ServerAliveInterval 60
    ServerAliveCountMax 3
    AddKeysToAgent yes
    UseKeychain yes
```

### 配置项说明

- `ServerAliveInterval 60`：每 60 秒发送一次保活信号
- `ServerAliveCountMax 3`：最多发送 3 次保活信号后断开连接
- `AddKeysToAgent yes`：自动将密钥添加到 SSH agent
- `UseKeychain yes`：在 macOS 上使用 Keychain 存储密钥密码

## 系统要求

- macOS 或 Linux 系统
- Bash shell
- SSH 客户端（通常系统自带）

## 注意事项

- 首次连接服务器时，如果使用 `ssh-copy-id`，需要输入远程服务器的密码
- 确保远程服务器已启用 SSH 服务
- 如果修改了默认 SSH 端口（22），请在脚本中相应修改 `Port` 配置
- 脚本会自动设置正确的文件权限（`~/.ssh` 为 700，`config` 为 600）

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！

