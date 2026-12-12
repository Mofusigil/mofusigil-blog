#import "html-guard.typ": html-guard

#let make-nav(site-title, links, post-title: none) = if links != none {
  html.nav(class: "masthead", {
    html.a(class: "brand", href: "/", site-title)
    html.div(class: "sections", id: "nav-sections", {
      for (href, name) in links { html.a(href: href, name) }
    })
    if post-title != none {
      html.a(class: "current-title", href: "#article-title", post-title)
    }
    html.div(class: "tools", {
      html.elem("button", attrs: (class: "tool search-open", type: "button", "aria-label": "搜索文章", "aria-haspopup": "dialog", title: "搜索文章（/）"))
      html.a(class: "tool github", href: "https://github.com/Mofusigil", title: "GitHub", aria-label: "GitHub", [])
      html.elem("button", attrs: (class: "tool nav-theme-switch", type: "button", "aria-label": "切换主题"))
      html.elem("button", attrs: (class: "tool menu-open", type: "button", "aria-controls": "nav-sections", "aria-expanded": "false", "aria-label": "展开导航"))
    })
  })
}

#let make-header(links, site-title) = context {
  html-guard(() => {
    html.header(
      html.div(class: "site-header", {
        make-nav(site-title, links)
      })
    )
  })
}

#let make-post-header(links, site-title, title, date, category, category-path) = context {
  html-guard(() => {
    html.header({
      html.div(class: "site-header", {
        make-nav(site-title, links, post-title: title)
      })
    })

    html.div(class: "post-header", {
      html.div(class: "post-header-inner", {
        html.div(class: "byline", {
          html.a(href: "/page/1/", "文章")
          if category != "" { html.a(href: category-path, category) }
          html.span(date)
        })
        html.h1(id: "article-title", title)
      })
    })
  })
}

#let make-post-footer(previous-post: none, next-post: none, footer-content: none) = context {
  html-guard(() => {
    if previous-post != none or next-post != none [
      #html.div(class: "post-neighbors", {
        html.div(class: "post-neighbors-inner", {
          if previous-post != none {
            html.a(class: "post-neighbor", href: previous-post.url, {
              html.div(class: "post-neighbor-top", "上一篇")
              html.p(class: "post-neighbor-title", str(previous-post.title))
            })
          }
          if next-post != none {
            html.a(class: "post-neighbor", href: next-post.url, {
              html.div(class: "post-neighbor-top", "下一篇")
              html.p(class: "post-neighbor-title", str(next-post.title))
            })
          }
        })
      })
    ]

    html.footer({
      if footer-content != none {
        footer-content
      }
    })
  })
}

#let make-page-footer(footer-content: none) = context {
  html-guard(() => {
    html.elem("footer", attrs: (class: "page-footer"))[
      #if footer-content != none [#footer-content]
    ]
  })
}
