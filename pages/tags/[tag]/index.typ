#import "../../../config.typ": * 
#let posts = query-posts()
#let current = query-route-tag()
#let route-page = query-route-page()
#let route-page-size = query-route-page-size(default: 10)

#show: template-page.with(
  title: if current == "" { "标签详情" } else { "标签：" + current },
  description: "标签详情页面",
)

#render-page-breadcrumb(
  items: (("/", "首页"), ("/tags/", "标签")),
)

#html.h1(current)

#let matched = posts.filter(post => post.tags.any(tag => tag == current))
#let bounds = query-page-bounds(matched.len(), page: route-page, page-size: route-page-size)
#let current-page = int(bounds.at("page", default: 1))
#let total-pages = int(bounds.at("total-pages", default: 1))
#render-post-list(matched, bounds)
#if total-pages > 1 {
  render-pagination-nav(
    "/tags/" + query-tag-slug-of(current) + "/",
    current-page,
    total-pages,
    aria-label: "标签分页",
  )
}
