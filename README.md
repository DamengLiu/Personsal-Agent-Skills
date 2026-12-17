# Personsal-Agent-Skills

个人通用 Agent Skills 仓库。当前收录 [document-craft](skills/document-craft/SKILL.md)，用于文档创作与知识沉淀。

## 安装与维护

在 skills 中维护源文件。PowerShell 从仓库根目录执行以下命令，安装副本位于用户主目录的 .agents/skills。

```powershell
./scripts/install.ps1 -Name document-craft
./scripts/verify.ps1 -Name document-craft
# 修改并验证源文件后
./scripts/update.ps1 -Name document-craft
```

新会话用 $document-craft 指定文档任务。不要直接改安装副本。更新保留上一版，恢复时先把当前安装目录移到扫描范围外，再将备份移回原位置。
