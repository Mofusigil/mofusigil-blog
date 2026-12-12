#import "../../../config.typ": *
#let posts = query-posts()
#let current = query-route-category()
#let route-page = query-route-page()
#let route-page-size = query-route-page-size(default: 10)

#show: template-page.with(
  title: if current == "" { "分类详情" } else { "分类：" + current },
  description: "分类详情页面",
)

#render-page-breadcrumb(
  items: (("/", "首页"), ("/categories/", "分类")),
)

#html.h1(current)

#let matched = posts.filter(post => post.category == current)
#let bounds = query-page-bounds(matched.len(), page: route-page, page-size: route-page-size)
#let current-page = int(bounds.at("page", default: 1))
#let total-pages = int(bounds.at("total-pages", default: 1))
#render-post-list(matched, bounds)
#if total-pages > 1 {
  render-pagination-nav(
    "/categories/" + query-category-slug-of(current) + "/",
    current-page,
    total-pages,
    aria-label: "分类分页",
  )
}
