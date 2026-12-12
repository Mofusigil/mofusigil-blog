// The project can be served at / or at /mofusigil-blog/. Resolve against the
// actual home link so both the search index and its result URLs keep the prefix.
const dialog = document.querySelector('#search');
const home = document.querySelector('.brand').href;
const input = dialog.querySelector('input');
const results = dialog.querySelector('.find-results');
const status = dialog.querySelector('.find-status');
const normalize = text => text.normalize('NFKC').toLowerCase();
let index;

function renderResults() {
  if (!index) return;
  const query = normalize(input.value).trim().split(/\s+/);
  const matches = index.filter(post => query.every(term => post.key.includes(term)));
  status.textContent = matches.length ? '找到 ' + matches.length + ' 篇文章' : '没有匹配的文章，换个词试试。';
  results.replaceChildren();
  for (const post of matches) {
    const a = document.createElement('a');
    a.href = new URL(post.url.replace(/^\//, ''), home);
    const meta = document.createElement('span');
    meta.textContent = [post.date, post.category].filter(Boolean).join('  ·  ');
    a.append(meta, post.title);
    results.append(a);
  }
  results.scrollTop = 0;
}

async function openSearch() {
  if (dialog.open) return;
  dialog.showModal();
  input.value = '';
  input.focus();
  if (!index) {
    status.textContent = '正在读取文章目录…';
    try {
      const response = await fetch(new URL('search.json', home));
      if (!response.ok) throw new Error(String(response.status));
      const posts = await response.json();
      index = posts.reverse().map(post => ({
        ...post, key: normalize([post.title, post.category, post.description, ...post.tags].join(' ')),
      }));
    } catch {
      status.textContent = '文章目录暂时无法读取，请稍后再试。';
      return;
    }
  }
  renderResults();
}

document.querySelector('.search-open').addEventListener('click', openSearch);
dialog.querySelector('.close-search').addEventListener('click', () => dialog.close());
dialog.addEventListener('click', event => {
  if (event.target === dialog) dialog.close();
});
input.addEventListener('input', renderResults);
document.addEventListener('keydown', event => {
  if (event.isComposing) return;
  if (!dialog.open) {
    if ((event.key === '/' || ((event.metaKey || event.ctrlKey) && event.key === 'k'))
        && !event.target.closest('input,textarea,[contenteditable]')) {
      event.preventDefault();
      openSearch();
    }
    return;
  }
  if (event.key === 'Enter' && event.target === input) results.firstElementChild?.click();
  if (!['ArrowUp', 'ArrowDown'].includes(event.key)) return;
  event.preventDefault();
  const options = [input, ...results.children];
  const i = options.indexOf(document.activeElement);
  options[(i + options.length + (event.key === 'ArrowDown' ? 1 : -1)) % options.length].focus();
});
