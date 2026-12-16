# 项目总仓库

每个项目单独放在 `projects/项目名/`，共用根目录的 Git 历史。请在仓库根目录执行以下命令，并替换示例路径和提交号。

## 保存进度

先运行 `git status` 检查改动，再按项目提交。

```sh
git add -- projects/demo
git diff --cached
git commit -m "demo：保存可运行版本"
git push
```

## 恢复文件

先保存当前改动，避免覆盖未提交的内容。用第一条命令找到目标版本，再从该版本恢复文件并提交。

```sh
git log --oneline -- projects/demo/file.txt
git restore --source=提交号 -- projects/demo/file.txt
git diff
git add -- projects/demo/file.txt
git commit -m "demo：恢复文件"
git push
```

撤销一次普通提交时，先确认工作区干净，用 `git show 提交号` 核对范围，再执行 `git revert --no-edit 提交号` 和 `git push`。这会保留原历史。

Git 只能恢复已经保存的版本。数据库写入、部署、外部服务操作需要单独备份或准备相应的撤销步骤。
