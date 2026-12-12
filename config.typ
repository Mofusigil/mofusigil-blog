#import "lib/typ2html/typ2html.typ": *
#import "lib/typ2html/sys-input.typ": query-input

// This file and site.config.json contain public information only.
#let site = json("site.config.json")
#let feed-enabled = site.siteUrl != ""

#let footer-content = html-guard(() => {
  html.div(class: "colophon", {
    html.div(class: "signature", {
      html.a(href: "/about/", {
        html.elem("img", attrs: (src: "/assets/portrait.webp", alt: "", width: "42", height: "42", loading: "lazy"))
        site.author
      })
      html.span("© " + datetime.today().display("[year]") + " · 用 Typst 写作")
    })
    html.div(class: "elsewhere", {
      html.a(href: "/about/", "关于我")
      html.a(href: "https://github.com/Mofusigil", "GitHub")
      if feed-enabled { html.a(class: "rss", href: "/rss.xml", "RSS") }
    })
  })
  html.elem("dialog", attrs: (id: "search", "aria-label": "站内搜索"), {
    html.div(class: "find-bar", {
      html.elem("input", attrs: (type: "search", "aria-label": "搜索文章", placeholder: "搜索标题、摘要、分类或标签", autocomplete: "off"))
      html.elem("button", attrs: (type: "button", class: "close-search", "aria-label": "关闭搜索"), "×")
    })
    html.div(class: "find-status", role: "status")
    html.div(class: "find-results")
  })
})

#let tag-options = (
  "C++": ("preset": "blue", "icon": "/assets/icons/array--strings.svg"),
  "分布式系统": ("preset": "cyan", "icon": "/assets/icons/app-connectivity.svg"),
  "网络编程": ("preset": "blue", "icon": "/assets/icons/flow--modeler--reference.svg"),
  "算法竞赛": ("preset": "cyan", "icon": "/assets/icons/concept.svg"),
  "后端开发": ("preset": "blue", "icon": "/assets/icons/data-bin.svg"),
  "AI 系统": ("preset": "blue", "icon": "/assets/icons/matrix.svg"),
  "随笔": ("preset": "cool-gray", "icon": "/assets/icons/pen.svg"),
)

#let render-tag-link = render-tag-link.with(tag-options: tag-options)
#let render-tag-card = render-tag-card.with(tag-options: tag-options)

#let templates = make-templates(
  site-title: site.siteTitle,
  title: site.siteTitle,
  description: site.description,
  author: site.author,
  lang: "zh",
  header-links: (
    "/": "首页",
    "/page/1/": "文章",
    "/projects/": "项目",
    "/archive/": "归档",
    "/about/": "关于",
  ),
  footer-content: footer-content,
  tag-options: tag-options,
  giscus-config: none,
  feed-enabled: feed-enabled,
  post-scripts: (
    "/assets/core/theme.js",
    "/assets/core/post-nav-switch.js",
    "/assets/code-copy.js",
  ),
  custom-css: ("/assets/custom.css",),
  custom-script: ("/assets/custom.js",),
)

#let template-page = templates.page
#let template-post(..args) = {
  set page(height: auto, width: 30cm)
  set text(16pt, font: ("Noto Sans CJK SC", "DejaVu Sans"), lang: "zh")
  show raw: text.with(font: ("DejaVu Sans Mono", "Noto Sans CJK SC"))
  set table(inset: 8pt)
  (templates.post)(..args)
}

// The same seven results appear on the front page and in the biography.
#let awards = (
  (name: "2024 CCPC 全国邀请赛（山东）", medal: "金奖"),
  (name: "第 21 届湖南省大学生程序设计竞赛", medal: "金奖"),
  (name: "第 49 届 ICPC 亚洲区域赛（沈阳）", medal: "铜奖"),
  (name: "第 50 届 ICPC 亚洲区域赛（上海）", medal: "铜奖"),
  (name: "第 50 届 ICPC 亚洲区域赛（成都）", medal: "铜奖"),
  (name: "第 10 届 CCPC 中国大学生程序设计竞赛（哈尔滨）", medal: "铜奖"),
  (name: "2025 CCF 大学生计算机系统与程序设计竞赛决赛（CCSP）", medal: "铜奖"),
)

#let render-post-list(posts, bounds) = {
  if posts.len() == 0 { html.p("暂无文章") } else {
    html.div(class: "posts-grid", {
      for i in range(int(bounds.end-index), int(bounds.start-index) - 1, step: -1) {
        let post = posts.at(i)
        html.elem("div", attrs: (class: "post-card", "data-post-url": post.url), {
          html.div(class: "byline", {
            html.span(post.date)
            if post.category != "" {
              html.a(href: "/categories/" + query-category-slug-of(post.category) + "/", post.category)
            }
          })
          html.h2(class: "post-title", html.a(class: "post-card-link", href: post.url, post.title))
          html.p(class: "post-description", post.description)
          if post.tags.len() > 0 {
            html.div(class: "post-card-tags", {
              for tag in post.tags { render-tag-link(tag, href: "/tags/" + query-tag-slug-of(tag) + "/") }
            })
          }
        })
      }
    })
  }
}
