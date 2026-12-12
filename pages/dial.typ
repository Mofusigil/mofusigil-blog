#import "../lib/typ2html/pieces.typ": svg-num

// The sky dial and the medals share the same four-point compass rose.
#let star(x, y, size, class: "spark") = html.elem("path", attrs: (
  class: class, d: "M0 -1 Q.11 -.12 .82 0 Q.11 .12 0 1 Q-.11 .12 -.82 0 Q-.11 -.12 0 -1Z",
  fill: "currentColor", stroke: "none",
  transform: "translate(" + svg-num(x) + " " + svg-num(y) + ") scale(" + svg-num(size) + ")",
))
#let circle(r, attrs: (:)) = html.elem("circle", attrs: (r: str(r), ..attrs))
#let path(d, attrs: (:)) = html.elem("path", attrs: (d: d, ..attrs))
#let dial() = html.elem("svg", attrs: (
  class: "dial", viewBox: "-360 -166 720 332", "aria-hidden": "true",
  fill: "none", stroke: "currentColor", "stroke-width": "0.8",
), {
  html.elem("g", attrs: (class: "meridians"), {
    circle(127, attrs: (opacity: ".37"))
    circle(117, attrs: (opacity: ".24"))
    circle(139, attrs: ("stroke-dasharray": "1 5.65", opacity: ".57"))
    // Graduations of a 60-division ring.
    html.elem("g", attrs: (class: "minutes"), {
      circle(123, attrs: (pathLength: "60", "stroke-dasharray": ".07 .93", "stroke-width": "4", opacity: ".62"))
      for i in range(12) {
        let turn = "rotate(" + str(30 * i) + ")"
        path("M0 -133V-120", attrs: (transform: turn, opacity: ".75"))
        path("M-2.5 -127L0 -132L2.5 -127L0 -122Z", attrs: (transform: turn, fill: "currentColor", stroke: "none"))
      }
    })
    html.elem("g", attrs: (class: "satellites"), {
      for i in range(4) {
        html.elem("g", attrs: (transform: "rotate(" + str(45 + 90 * i) + ")"), {
          circle(4, attrs: (cy: "-139"))
          star(0,-139,2.6)
        })
      }
      circle(3, attrs: (cx: "117", fill: "currentColor"))
      circle(2.3, attrs: (cx: "-117", fill: "currentColor"))
    })
  })
  html.elem("g", attrs: (class: "ecliptic"), {
    path("M-295 36Q-150 80 82 19T302 -47 M-302 47Q-153 96 88 25T285 -54", attrs: (opacity: ".32"))
    star(-254,45,5)
    star(262,-50,6)
  })
  html.elem("g", attrs: (class: "pole"), {
    path("M0 -155V-82M-24 -127H24M-11 -138L11 -116M-11 -116L11 -138")
    star(0,-127,21)
    circle(11,attrs: (cy: "-127"))
    path("M0 111V156M-6 127 0 115 6 127 0 139Z")
    star(0,127,7)
  })
  for (x,y,r) in ((-194,-56,8),(-178,-68,2),(-241,-35,2),(-291,18,3),(-115,78,5),(213,-8,3),(176,36,8),(190,26,2),(143,-84,6),(241,63,3),(56,-84,3),(-72,-59,3)) {
    star(x,y,r)
  }
})

#let medal-dial(awards) = html.elem("svg", attrs: (
  class: "medal-dial", viewBox: "-110 -110 220 220", "aria-hidden": "true",
  fill: "none", stroke: "currentColor",
), {
  circle(98, attrs: (opacity: ".4", "stroke-dasharray": "1 5.4"))
  circle(87, attrs: (opacity: ".4"))
  circle(76, attrs: (opacity: ".6", pathLength: "84", "stroke-dasharray": ".17 .83", "stroke-width": "5"))
  path("M-5 -103L0 -96L5 -103Z", attrs: (fill: "currentColor"))
  html.elem("g",attrs: (class: "wheel"), {
    for (i,item) in awards.enumerate() {
      html.elem("g",attrs: (
        transform: "rotate(" + str(calc.round(i * 360 / awards.len(),digits: 3)) + ")",
        class: "pin " + if item.medal == "金奖" {"gold"} else {"bronze"},
      ), {
        circle(7,attrs: (cy: "-87", fill: "var(--background)"))
        star(0,-87,5)
      })
    }
  })
  path("M-27 12L-41 63L-22 54L-10 68L0 29 10 68 22 54 41 63 27 12Z",attrs: (fill: "currentColor", opacity: ".35"))
  path("M-26 17L-38 59L-21 50L-12 63L0 24 12 63 21 50 38 59 26 17",attrs: ("stroke-width": "1.3"))
  html.elem("g",attrs: (transform: "translate(0 -11)"), {
    circle(43,attrs: (fill: "var(--background)", "stroke-width": "2"))
    circle(38,attrs: (fill: "currentColor", opacity: ".12"))
    circle(35,attrs: ("stroke-dasharray": "1 3"))
    path("M-19 -19L0 -8 19 -19 8 0 19 19 0 8 -19 19 -8 0Z")
    star(0,0,29)
    circle(5,attrs: (fill: "var(--background)"))
  })
  star(-53,17,6)
  star(49,-38,6)
  star(54,-28,3)
})
