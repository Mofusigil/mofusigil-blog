#import "../config.typ": *
#import "../lib/typ2html/glyph-fourier.typ": glyph-vectors
#import "dial.typ": dial, medal-dial

#let is-home = query-input("route-page", default: none) == none
#let posts = query-posts()
#show: template-page.with(
  title: if is-home { "魔符的随笔" } else { "所有文章" },
  description: site.description,
)

#let section-head(title, href, label) = html.div(class: "section-head", {
  html.h2(title)
  html.a(class: "more", href: href, label)
})

#if is-home {
  html.elem("section", attrs: (class: "cover", "aria-label": "魔符的随笔"), {
    html.div(class: "landscape")
    html.div(class: "constellation", {
      dial()
      html.h1({ "魔符"; html.span("的"); "随笔" })
      html.div(class: "wordmark", "Mofusigil")
    })
    if posts.len() > 0 {
      html.div(class: "cat", {
        html.elem("button", attrs: (type: "button", "aria-label": "让小猫推荐一篇文章", "aria-controls": "cat-pick", "aria-expanded": "false", title: "让小猫推荐一篇文章"))
        html.elem("a", attrs: (id: "cat-pick", hidden: ""))
      })
    }
    html.elem("a", attrs: (class: "descend", href: "#writing", "aria-label": "跳到最近文章"))
  })

  html.elem("section", attrs: (id: "writing", class: "chapter writing"), {
    html.div(class: "illustration glyph", {
      let vectors = glyph-vectors.map(v => "[" + v.map(x => str(x)).join(",") + "]").join(",")
      html.elem("script", attrs: (type: "application/json", id: "glyph-data"),
        ("[" + vectors + "]").replace("\u{2212}", "-"))
      html.elem("canvas", attrs: (class: "glyph-canvas", "aria-hidden": "true"))
    })
    html.div(class: "chapter-body", {
      section-head("最近文章", "/page/1/", "全部文章")
      let recent = posts.rev().slice(0, calc.min(6, posts.len()))
      if recent.len() == 0 { html.p("暂无文章") }
      html.div(class: "stream", {
        for (i, post) in recent.enumerate() {
          let show-day = i == 0 or recent.at(i - 1).date != post.date
          html.a(class: "entry" + if i == 0 { " newest" } else { "" }, href: post.url, {
            html.elem("time", attrs: (datetime: post.date), if show-day { post.date })
            html.div({
              html.h3(post.title)
              if i == 0 { html.p(post.description) }
            })
            html.span(class: "subject", post.category)
          })
        }
      })
    })
  })

  if awards.len() > 0 {
    html.elem("section", attrs: (class: "chapter prizes", "aria-label": "竞赛足迹"), {
      html.div(class: "illustration medals", medal-dial(awards))
      html.div(class: "chapter-body", {
        section-head("竞赛足迹", "/about/#awards", "所有奖项")
        html.div(class: "award-list", aria-live: "polite", {
          for item in awards {
            html.div(class: "prize", {
              html.h3(item.name)
              html.span(class: "distinction " + if item.medal == "金奖" {"gold"} else {"bronze"}, item.medal)
            })
          }
        })
        html.div(class: "award-nav", {
          html.elem("button", attrs: (type: "button", class: "previous", "aria-label": "上一个奖项"))
          for (i,item) in awards.enumerate() {
            html.elem("button", attrs: (type: "button", class: "stop", "aria-label": "查看" + item.name))
          }
          html.elem("button", attrs: (type: "button", class: "next", "aria-label": "下一个奖项"))
        })
      })
    })
  }
  html.script(type: "module", src: "/assets/sky.js")
} else {
  let bounds = query-page-bounds(posts.len(), page: query-route-page(), page-size: query-route-page-size())
  html.div(class: "list-heading", {
    html.h1("所有文章")
    html.div({
      html.a(href: "/categories/", "分类")
      html.a(href: "/tags/", "标签")
      html.a(href: "/archive/", "按年份")
    })
  })
  render-post-list(posts, bounds)
  if bounds.total-pages > 1 {
    render-pagination-nav("/", int(bounds.page), int(bounds.total-pages), aria-label: "文章列表分页", always-paged: true)
  }
}
