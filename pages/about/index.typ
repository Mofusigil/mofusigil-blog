#import "../../config.typ": *
#show: template-page.with(title: "关于我", description: "魔符sigil，湖南大学 ACM 校队成员。现在在做全双工语音对话模型推理优化。")

#html.div(class: "about", {
  html.aside(class: "portrait", {
    html.elem("img", attrs: (src: "/assets/portrait.webp", alt: "魔符sigil 的头像", width: "168", height: "168"))
    html.strong(site.author)
    html.div(class: "profile-links", {
      html.a(href: "https://github.com/Mofusigil", "GitHub")
      if feed-enabled { html.a(href: "/rss.xml", "RSS") }
    })
  })
  html.div(class: "bio", {
    html.h1("你好，我是魔符sigil。")
    html.p({
      "我在湖南大学读计算机科学与技术（2023—2027，预计），也是 ACM 校队的一员。平时用 C++ 写得最多，这里放着我的"
      html.a(href: "/page/1/", "笔记和随笔")
      "。"
    })
    html.p({
      "写算法题的时候，我常常得想清楚一个边界条件。后来写分布式系统，遇到的边界变成了另一种问题。比如，TCP 传来一串字节，怎么知道"
      html.a(href: "/posts/rpc-system/", "一次 RPC 请求")
      "在哪里结束？"
    })
    html.p({
      "2026 年 5 月到 8 月，我在北京做"
      html.a(href: "/projects/#meituan-internship", "美团后端开发实习")
      "，为小象超市海外版 Keemart 独立交付了商品价格尾数策略接口。"
    })
    html.p({
      "我的本科毕设是"
      html.a(href: "/projects/#graduation-project", "全双工语音对话模型推理优化")
      "。人说话的时候可以同时听对方说话。我好奇的是，让模型也这样做，怎样才能尽快听到它的回应？"
    })
    html.p("我已获香港中文大学（深圳）人工智能理学硕士（MAI）项目智能体人工智能（Agent）方向录取。接下来想继续研究模型推理、强化学习和多模态交互。")
  })
})

#html.elem("section", attrs: (id: "awards", class: "honours"), {
  html.h2("竞赛足迹")
  html.div({
    for item in awards {
      html.div(class: "result-row", {
        html.span(item.name)
        html.strong(class: "distinction " + if item.medal == "金奖" {"gold"} else {"bronze"}, item.medal)
      })
    }
    html.a(class: "more", href: "/posts/algorithm-training/", "读校队训练笔记")
  })
})
