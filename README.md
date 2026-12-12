# 魔符的随笔

魔符sigil 的个人博客，用 Typst 记录算法竞赛、C++ 网络编程、分布式系统与 AI 系统的学习和实践。

## 本地运行

需要 Node.js 24 和 Typst 0.15.1（启用 HTML 导出）。当前工作区已在被 Git 忽略的 `.tools/` 中准备本地 Typst；新环境可安装 `typst`，或通过 `TYPST_BIN` 指定可执行文件。Typst 包缓存保存在 `.tools/typst-packages/`。

```sh
npm ci
npm run build
npm run check
npm run preview
```

预览地址是 `http://127.0.0.1:4173`，可用 `PORT` 修改端口。修改源码后重新运行构建并刷新浏览器即可。

## 内容维护

站名、作者、站点简介和域名放在 `site.config.json`。导航、页脚、文章列表及奖项保存在 `config.typ`。首页转盘和关于页会同时读取 `awards`，调整顺序时第一项会成为默认展示的奖项。

- 在 `posts/<slug>/index.typ` 写文章，填写标题、摘要、日期、分类和标签。
- 在 `pages/index.typ` 调整首页和文章索引。首页展示最近六篇，同一天的文章共用日期。
- 在 `pages/about/index.typ` 和 `pages/projects/index.typ` 维护个人介绍、教育和项目经历。
- 构建时会生成 `search.json`。点击放大镜或按 `/`、`Ctrl+K`、`⌘K` 搜索标题、摘要、分类和标签。搜索只在本地浏览器中进行。

### 外观与交互

`assets/custom.css` 定义日夜配色和响应式布局。`assets/sky/` 存放横屏和竖屏的日景、夜景 WebP 插画。宽度不超过 600 像素时使用竖图。换图时需要一起调整 `.cat` 的位置，点黑猫会从首页文章里随机推荐一篇。

`pages/dial.typ` 绘制星盘和奖章。`assets/sky.js` 控制滚动、傅里叶绘字和奖项切换，支持触摸滑动和键盘方向键。开启系统的减少动态效果设置后，星盘和绘字会静止。

头像原图保存在 `assets/sigil-logo.png`，页面使用压缩版 `assets/portrait.webp`。星形站标为 `assets/sigil.svg`。标题字体 `assets/fonts/sigil-ming.woff2` 是思源宋体的精简子集，遵循同目录中的 `OFL.txt`。新标题中缺少的字会自动使用系统字体。

原模板文章已替换为四篇根据个人经历整理的初稿，分别介绍博客、RPC 项目、算法竞赛与 AI 系统学习方向。文章日期为整理日期，项目和实习时间在正文中单独标注。

重新构建后，分类、标签、归档与前后篇导航会自动更新。

`npm run check` 检查构建后的作者元数据、本地链接、搜索索引与文章的对应关系、原模板账号与追踪器残留，以及私密文档、手机号、邮箱和证件号码。它不能代替发布前对新增文字的人工检查。

## GitHub Pages 发布

本站的目标网址为 `https://mofusigil.github.io/mofusigil-blog/`。源码保存在 `main` 分支，编译后的网页保存在 `gh-pages` 分支。

首次发布前运行：

```sh
npm run publish:pages
```

此命令编译 Typst，生成 `_site-pages/`，适配 `/mofusigil-blog/` 下的页面、图片、CSS、标签图标和导航，检查所有本地链接，再将静态产物推送到 `origin` 的 `gh-pages` 分支。它不会修改 `main` 工作区，也不会强制覆盖远程历史；发布提交使用公开昵称与 GitHub noreply 邮箱。

首次启用：

1. 打开仓库 **Settings → Pages**。
2. 在 **Build and deployment → Source** 选择 **Deploy from a branch**。
3. 选择 **gh-pages** 分支和 **/(root)**，点击 **Save**。
4. 部署完成后，打开 `https://mofusigil.github.io/mofusigil-blog/`。

以后修改文章或页面后，再运行 `npm run publish:pages` 即可更新。只上传 `main` 源码不会更新网页。

如果只想生成静态文件而不推送，运行 `npm run build:pages`。`_site/` 仍用于普通本地预览，`_site-pages/` 用于 GitHub 项目网站。后者包含 `.nojekyll`，避免 GitHub 再用 Jekyll 处理已经编译好的文件。

`site.config.json` 中的 `siteUrl` 控制 canonical 链接、RSS 与 GitHub Pages 项目路径；更换域名或仓库名后需要更新并重新发布。自动构建配置仍保存在 `ci/github-actions-build.example.yml`，是未启用的模板。当前的静态分支发布方式无需凭据拥有修改 Actions 工作流的权限。

## 来源

使用 [Carbon Typst Blog](https://github.com/tiger2005/carbon-typst-blog) 的 Typst HTML 生成框架，保留通用排版和路由能力。原作者的个人文章与身份内容不属于本站作者。
