#import "../../config.typ": *
#show: template-page.with(title: "项目与实践", description: "全双工语音对话模型推理优化、C++ 分布式 RPC 系统与后端开发实习。")

#let project(id, type, period, name, body) = html.elem("section", attrs: (class: "project", id: id), {
  html.div(class: "project-info", { html.strong(type); html.span(period) })
  html.div(class: "project-content", { html.h2(name); body })
})

#html.h1("项目与实践")
#project("graduation-project", "本科毕业设计", "进行中", "全双工语音对话模型推理优化", {
  html.p("全双工对话里，模型说话的时候，用户也可以开口。我的毕设关注两路语音同时流动时，怎样提高模型推理效率、缩短响应延迟。")
  html.div(class: "waves", {
    for (i, label) in ("听", "说").enumerate() {
      html.div({
        html.span(label)
        html.elem("svg", attrs: (viewBox: "0 0 480 46", "aria-hidden": "true", preserveAspectRatio: "none"), {
          let lines = range(120).map(k => {
            let t = float(k) + i * 42
            let volume = calc.max(0, calc.sin(t * .121) * .72 + calc.cos(t * .071) * .42 + .28)
            let v = calc.round(1 + volume * (8 + 6 * calc.sin(t * 1.94)) + 2 * calc.abs(calc.sin(t * .774)),digits: 1)
            "M" + str(4 * k + 2) + " " + str(23 - v) + "V" + str(23 + v)
          })
          html.elem("path", attrs: (d: lines.join(""), stroke: "currentColor", "stroke-linecap": "round", "stroke-width": "1.8"))
        })
      })
    }
  })
})

#project("meituan-internship", "后端开发实习", "2026.05 — 08", "美团 · Keemart 商品定价", {
  html.p("我在北京参与了小象超市海外版 Keemart 的商品定价业务，独立负责价格尾数策略接口，从方案设计一直做到联调上线。")
  html.p("我先梳理商品定价流程和价格尾数优化规则，明确调用方需要传入哪些参数、拿到什么结果，再在现有 Java 微服务架构里把规则封装成服务。")
})

#project("rpc-system", "个人项目", "2026.02 — 03", "C++ 分布式 RPC 系统", {
  html.p("我用 C++ 实现了服务注册、发现与远程调用。客户端从 ZooKeeper 找到服务端的地址，再通过 TCP 发出请求。")
  html.elem("img", attrs: (class: "diagram", src: "/assets/rpc-flow.svg", alt: "客户端通过 TCP 与服务端通信，ZooKeeper 提供服务注册与发现", width: "640", height: "360", loading: "lazy"))
  html.p("网络层使用 Muduo 的 Reactor 模型，消息采用自定义协议和 Protobuf 编码。服务地址发生变化时，由 ZooKeeper Watcher 通知调用方。我用 Glog 记录调用过程，定位跨模块的问题。")
  html.a(class: "more", href: "/posts/rpc-system/", "跟着一次 RPC 调用读下去")
})
