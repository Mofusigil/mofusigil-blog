const reduce = matchMedia('(prefers-reduced-motion: reduce)');
const cover = document.querySelector('.cover');
let requested = false;
function updateSky() {
  requested = false;
  const phase = reduce.matches ? 0 : Math.max(0, Math.min(1, scrollY / cover.offsetHeight));
  cover.style.setProperty('--phase', phase.toFixed(4));
}
function schedule() {
  if (!requested) requestAnimationFrame(updateSky);
  requested = true;
}
window.addEventListener('scroll', schedule, { passive: true });
window.addEventListener('resize', schedule);
reduce.addEventListener('change', schedule);
updateSky();

function installPrizes(section) {
  if (!section) return;
  const prizes = [...section.querySelectorAll('.prize')];
  const stops = [...section.querySelectorAll('.stop')];
  const wheel = section.querySelector('.wheel');
  const n = prizes.length;
  let step = 0;
  function turn(delta) {
    step += delta;
    const current = ((step % n) + n) % n;
    prizes.forEach((prize, i) => {
      prize.hidden = i !== current;
      stops[i].setAttribute('aria-current', String(i === current));
    });
    section.classList.toggle('copper', !!prizes[current].querySelector('.bronze'));
    wheel.style.transform = 'rotate(' + (-360 * step / n) + 'deg)';
  }
  section.querySelector('.previous').onclick = () => turn(-1);
  section.querySelector('.next').onclick = () => turn(1);
  stops.forEach((stop,i) => {
    stop.onclick = () => {
      const delta = (i - step % n + n) % n;
      turn(delta > n / 2 ? delta - n : delta);
    };
  });
  section.addEventListener('keydown', event => {
    if (!['ArrowLeft', 'ArrowRight'].includes(event.key)) return;
    event.preventDefault();
    turn(event.key === 'ArrowRight' ? 1 : -1);
    if (event.target.matches('.stop')) stops[(step % n + n) % n].focus();
  });
  let start;
  section.addEventListener('touchstart', event => { start = event.touches[0]; }, {passive:true});
  section.addEventListener('touchend', event => {
    if (!start || event.touches.length) return;
    const end = event.changedTouches[0];
    const dx = end.clientX - start.clientX;
    if (Math.abs(dx) > Math.max(40, 1.5 * Math.abs(end.clientY))) turn(dx > 0 ? -1 : 1);
  });
  turn(0);
  if (n > 1) section.classList.add('interactive');
}
installPrizes(document.querySelector('.prizes'));

// The drawing follows the second hand. Cache a single turn of the Fourier
// series in normalized coordinates, independent of pixel density or theme.
function drawWriting(canvas) {
  const ctx = canvas?.getContext('2d');
  if (!ctx) return;
  const terms = JSON.parse(document.getElementById('glyph-data').textContent);
  const tau = Math.PI * 2;
  function point(phase, pen) {
    let x = 0, y = 0;
    for (const [freq, real, imag] of terms) {
      const angle = tau * phase * freq;
      const c = Math.cos(angle), s = Math.sin(angle);
      const u = x + real * c - imag * s;
      const v = y + real * s + imag * c;
      if (pen && Math.hypot(real, imag) > .023) pen(x, y, u, v);
      x = u;
      y = v;
    }
    return [x, y];
  }
  const count = 1536;
  const contour = Array.from({length:count}, (_,i) => point(i / count));
  let visible = false, frame, last = 0;
  function paint() {
    const size = canvas.width;
    const style = getComputedStyle(canvas);
    const ink = style.color, blue = style.getPropertyValue('--accent');
    const phase = reduce.matches ? .73 : Date.now() % 60000 / 60000;
    ctx.setTransform(size * .395, 0, 0, size * .395, size / 2, size / 2);
    ctx.clearRect(-2,-2,4,4);
    ctx.lineWidth = canvas.clientWidth < 100 ? .042 : .018;
    ctx.lineJoin = 'round';
    ctx.strokeStyle = ink;
    const offset = Math.floor(phase * count);
    for (let i = 0; i < count; i += 32) {
      ctx.globalAlpha = .34 + .66 * (i / count) ** 1.6;
      ctx.beginPath();
      ctx.moveTo(...contour[(offset + i) % count]);
      for (let j = 1; j <= 32; j++) ctx.lineTo(...contour[(offset + i + j) % count]);
      ctx.stroke();
    }
    ctx.strokeStyle = blue;
    const [x,y] = point(phase, (x,y,u,v) => {
      ctx.beginPath();
      ctx.lineWidth = canvas.clientWidth < 100 ? .02 : .009;
      ctx.globalAlpha = .28;
      ctx.arc(x,y,Math.hypot(u-x,v-y),0,tau);
      ctx.stroke();
      ctx.beginPath();
      ctx.globalAlpha = .72;
      ctx.moveTo(x,y);
      ctx.lineTo(u,v);
      ctx.stroke();
    });
    ctx.fillStyle = blue;
    ctx.globalAlpha = 1;
    ctx.beginPath();
    ctx.arc(x, y, .047, 0, tau);
    ctx.fill();
  }
  function tick(time) {
    if (time - last > 32) { paint(); last = time; }
    frame = requestAnimationFrame(tick);
  }
  function sync() {
    cancelAnimationFrame(frame);
    if (!visible || document.hidden) return;
    paint();
    if (!reduce.matches) frame = requestAnimationFrame(tick);
  }
  new IntersectionObserver(([entry]) => { visible = entry.isIntersecting; sync(); }).observe(canvas);
  new ResizeObserver(() => {
    canvas.height = canvas.width = Math.round(canvas.clientWidth * Math.min(3, devicePixelRatio));
    sync();
  }).observe(canvas);
  new MutationObserver(sync).observe(document.documentElement, { attributeFilter: ['data-theme'] });
  reduce.addEventListener('change', sync);
  document.addEventListener('visibilitychange', sync);
}
drawWriting(document.querySelector('.glyph-canvas'));

// A small reading suggestion on the cliff. Use built links to respect subpaths.
const cat = document.querySelector('.cat button');
if (cat) {
  const pick = document.querySelector('#cat-pick');
  const stories = [...document.querySelectorAll('.entry')];
  const close = () => {
    pick.hidden = true;
    cat.setAttribute('aria-expanded', 'false');
  };
  cat.addEventListener('click', () => {
    if (!pick.hidden) return close();
    const choices = stories.length === 1 ? stories : stories.filter(story => story.href !== pick.href);
    const story = choices[Math.floor(Math.random() * choices.length)];
    pick.href = story.href;
    pick.textContent = story.querySelector('h3').textContent;
    pick.hidden = false;
    cat.setAttribute('aria-expanded', 'true');
    pick.focus({ preventScroll: true });
  });
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape' && !pick.hidden) { close(); cat.focus({ preventScroll: true }); }
  });
  for (const type of ['pointerdown', 'focusin']) {
    document.addEventListener(type, event => {
      if (!pick.hidden && !event.target.closest('.cat')) close();
    });
  }
}
