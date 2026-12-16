# 项目总仓库

每个项目单独放在 `projects/项目名/`，共用根目录的 Git 历史。请在仓库根目录执行以下命令，并替换示例路径和提交号。

## 私有协作

仅邀请可信成员。个人私有仓库的协作者能访问全部项目。当前套餐无法强制保护 main。新克隆可检查并复制 `.githooks/pre-push` 到 `.git/hooks/pre-push`，保留执行权限，已有钩子请手动整合。本地钩子只能防误操作。

## 开始新任务或回退

确认工作区干净，替换示例分支名，每项任务使用新分支。

```sh
git fetch origin
git switch --no-track -c feature/demo origin/main
```

## 保存进度

先运行 `git status` 检查改动，再按项目提交。

```sh
git add -- projects/demo
git diff --cached
git commit -m "demo：保存可运行版本"
```

## 恢复文件

先保存当前改动，避免覆盖未提交的内容。用第一条命令找到目标版本，再从该版本恢复文件并提交。

```sh
git log --oneline -- projects/demo/file.txt
git restore --source=提交号 -- projects/demo/file.txt
git diff
git add -- projects/demo/file.txt
git commit -m "demo：恢复文件"
```

撤销一次普通提交时，先确认工作区干净，用 `git show 提交号` 核对范围，再执行 `git revert --no-edit 提交号`。这会保留原历史。

Git 只能恢复已经保存的版本。数据库写入、部署、外部服务操作需要单独备份或准备相应的撤销步骤。

## 推送并申请合并

完成测试后推送当前工作分支，核对以下两条查询返回的提交号。

```sh
git push -u origin HEAD
git rev-parse HEAD
git ls-remote origin "refs/heads/$(git branch --show-current)"
```

提交号一致后运行 `gh pr create --base main` 或在 GitHub 网页创建拉取请求。后续推送到同一分支会更新已有 PR。由仓库所有者检查最新差异并确认后再合并。作者无法在 GitHub 上批准自己的 PR，启用强制审批后需要另一位有写权限的审核者。
