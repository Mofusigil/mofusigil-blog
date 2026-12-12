const header = document.querySelector('header');
const home = header.querySelector('.brand');
const sections = header.querySelector('.sections');
const menu = header.querySelector('.menu-open');
const currentPath = location.pathname.slice(new URL(home.href).pathname.length);
const section = /^(posts|tags|categories|page)\//.test(currentPath) ? 'page/1/' : currentPath;
for (const link of sections.querySelectorAll('a')) {
  if (link.href === new URL(section, home.href).href) link.setAttribute('aria-current', 'page');
}

function setMenu(open) {
  header.classList.toggle('expanded', open);
  menu.setAttribute('aria-expanded', String(open));
  menu.setAttribute('aria-label', open ? '收起导航' : '展开导航');
  if (open) sections.querySelector('a')?.focus({ preventScroll: true });
}
menu.addEventListener('click', () => setMenu(!header.classList.contains('expanded')));
document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape' && header.classList.contains('expanded')) {
    setMenu(false);
    menu.focus();
  }
});
for (const type of ['focusin', 'pointerdown']) {
  document.addEventListener(type, event => {
    if (!header.contains(event.target) && header.classList.contains('expanded')) setMenu(false);
  });
}
matchMedia('(min-width: 769px)').addEventListener('change', () => setMenu(false));

const post = document.querySelector('.post-header');
const topButton = document.createElement('button');
topButton.type = 'button';
topButton.className = 'back-to-top-button';
topButton.setAttribute('aria-label', '回到顶部');
topButton.hidden = true;
topButton.addEventListener('click', () => {
  home.focus({ preventScroll: true });
  window.scrollTo({ top: 0 });
});
document.body.append(topButton);

let highlight = () => {};
let pending = false;
function update() {
  pending = false;
  header.classList.toggle('scrolled', scrollY > 35);
  topButton.hidden = scrollY < (post ? 320 : innerHeight * .85);
  if (post) {
    const collapsed = post.getBoundingClientRect().bottom <= header.offsetHeight;
    header.classList.toggle('collapsed', collapsed);
    highlight();
    const max = Math.max(1, document.documentElement.scrollHeight - innerHeight);
    header.style.setProperty('--progress', Math.min(1, Math.max(0, scrollY / max)));
  }
}
function schedule() {
  if (!pending) requestAnimationFrame(update);
  pending = true;
}
window.addEventListener('scroll', schedule, { passive: true });
window.addEventListener('resize', schedule);
window.addEventListener('pageshow', schedule);
update();

// Build an in-page index from the actual headings, including articles written later.
if (post) {
  const article = document.querySelector('.page-shell > article');
  const headings = [...article.querySelectorAll('section > h2[id]')];
  if (headings.length > 1) {
    const aside = document.createElement('aside');
    aside.className = 'contents-holder';
    const nav = document.createElement('nav');
    nav.className = 'contents';
    nav.setAttribute('aria-label', '文章目录');
    const label = document.createElement('strong');
    label.textContent = '目录';
    nav.append(label);
    const links = headings.map(heading => {
      const link = document.createElement('a');
      const text = heading.cloneNode(true);
      text.querySelector('.heading-anchor')?.remove();
      link.textContent = text.textContent.trim();
      link.href = '#' + heading.id;
      nav.append(link);
      return link;
    });
    aside.append(nav);
    article.append(aside);
    let previous = -1;
    highlight = () => {
      if (!aside.offsetWidth) return;
      const pos = header.offsetHeight + 42;
      const active = headings.findLastIndex(heading => heading.getBoundingClientRect().top <= pos);
      if (previous === active) return;
      links[previous]?.removeAttribute('aria-current');
      if (active >= 0) {
        const link = links[active];
        link.setAttribute('aria-current', 'location');
        if (link.offsetTop < nav.scrollTop || link.offsetTop + link.offsetHeight > nav.scrollTop + nav.clientHeight) {
          nav.scrollTop = link.offsetTop - nav.clientHeight / 2;
        }
      }
      previous = active;
    };
    schedule();
  }
}
