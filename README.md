# Agent Map Plus — Custom Frontend for T3 Code

基于 [tzachbon/t3code-custom-frontends](https://github.com/tzachbon/t3code-custom-frontends)（Agent Map）与 [pingdotgg/t3code](https://github.com/pingdotgg/t3code) 的个人增强版 T3 Code 自定义前端，采用**分层 TS/TSX 源码补丁**维护，支持本地编译和 GitHub Actions 自动发版。

## 补丁结构

- [patches/01-upstream-agent-map.patch](patches/01-upstream-agent-map.patch)：上游 `@tzachbon/agent-map`（`v0.1.18`）原版补丁（原样保留，便于后续直接替换升级）。
- [patches/02-enhancements.patch](patches/02-enhancements.patch)：全部个人增强的干净 TS/TSX/CSS diff：
  1. **去掉顶部 `unofficial` 标识**（`SidebarChrome.tsx`、`standalone-page.tsx`）。
  2. **支线对话「搞定」自动关闭右侧面板标签**（`useThreadActions.ts`）：在左侧或右侧对支线对话点搞定后，自动关掉右侧对应的面板标签；若是最后一个标签则自动收起面板。
  3. **右侧支线对话顶栏增强**（`SideThreadPane.tsx`）：在「Add to chat」与「删除」之间新增 **复制链接** 与 **搞定（✓）** 快捷按钮。
  4. **侧边栏视觉层级优化**（`SidebarNestedSubagents.tsx`、`index.css`）：
     - 树形缩进引导竖线（`.am-tree` / `.am-tree-settled`）；
     - 区分「主视图选中态」与「右侧面板已打开态」（`.am-beside` 右侧 2px 强调条）；
     - 拉开主对话 / 支线对话（13px + 柔和强调色图标）/ 子 Agent（12px 弱化色）三层视觉差异，并在支线与子 Agent 之间加细分隔线；
     - 折叠态箭头显示未搞定数量提示（tooltip）及运行中 / 待确认微点。
  5. **左侧支线/子 Agent 右键菜单**（`SidebarNestedSubagents.tsx`）：支持 **复制链接**、**在主视图中打开**、**搞定/取消搞定**、**折叠其他对话**、**删除…**（带确认弹窗并同步关闭右侧面板）。
  6. **项目文件夹内嵌套会话分组**（`Sidebar.tsx`、`SidebarThreadGroup.tsx`、`SidebarThreadRow.tsx`、`index.css`）：同时开启「按项目文件夹显示（`boringSidebarEnabled`）」与「会话分组（`threadGroupsEnabled`）」时，在每个项目文件夹内部按分组折叠/着色渲染，并完整遵循设置中的 `boringSidebarMultilineRows` 单/多行配置。

## 本地构建与安装

前置要求：Node.js 22+、`pnpm`、`git`。

```bash
# 构建并生成 dist/agent-map-plus.tar.gz（同时输出 SHA-256）
./scripts/build.sh --tag v0.1.18

# 构建并直接安装到 ~/.t3-extensions/active
./scripts/build.sh --tag v0.1.18 --install
```

首次使用时在 T3 Code 中执行：
**View → Use Custom Frontend…** → 粘贴 `~/.t3-extensions/active` → 点击 **Trust and Use**。

随时可在菜单 **View → Restore Bundled Frontend** 切回官方内置界面。

## 推送到 GitHub 并自动发布（供 `npx t3extensions install` 使用）

1. 在 GitHub 创建新仓库并推送本仓库：
   ```bash
   git remote add origin https://github.com/<你的用户名>/<你的仓库名>.git
   git push -u origin main
   ```
2. 打版本标签触发 GitHub Actions（`.github/workflows/release.yml`）自动编译并发布 Release：
   ```bash
   git tag agent-map-plus-0.1.18-1
   git push origin agent-map-plus-0.1.18-1
   ```
3. 把 Release 页面输出的 `agent-map-plus.tar.gz` 链接与 SHA-256 填入 [t3/agent-map-plus.json](t3/agent-map-plus.json) 并提交推送；之后你和他人都可以一键安装：
   ```bash
   npx t3extensions install https://raw.githubusercontent.com/<你的用户名>/<你的仓库名>/main/t3/agent-map-plus.json
   ```

## T3 Code 升级后如何同步

1. 当上游 `tzachbon/t3code-custom-frontends` 更新到新版本（例如 `v0.1.19`）时，用新版补丁替换 `patches/01-upstream-agent-map.patch`；
2. 运行 `./scripts/build.sh --tag v0.1.19 --keep-work` 测试 `patches/02-enhancements.patch` 是否干净应用（如有小冲突在 `.build/t3code` 中解决后重新 `git diff > patches/02-enhancements.patch`）；
3. 提交并打新 tag 发布。

## License

[MIT](LICENSE)。原始代码版权归 T3 Tools Inc. 与 Zach (@tzachbon) 所有。
