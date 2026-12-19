(function () {
  var shots = Array.prototype.slice.call(document.querySelectorAll('.shot'));
  var lb = document.getElementById('lb');
  if (!shots.length || !lb) return;
  var stage = document.getElementById('stage'), cap = document.getElementById('cap');
  var lbImg = document.getElementById('lbImg'), lbCap = document.getElementById('lbCap');
  var i = 0, timer = null, stopped = false;

  function show(n) {
    i = (n + shots.length) % shots.length;
    var s = shots[i];
    stage.src = lbImg.src = s.dataset.src;
    stage.alt = lbImg.alt = s.dataset.cap;
    cap.textContent = lbCap.textContent = s.dataset.cap;
    shots.forEach(function (b, k) {
      b.classList.toggle('on', k === i);
      b.setAttribute('aria-current', k === i ? 'true' : 'false');
    });
  }
  function pause() { if (timer) { clearInterval(timer); timer = null; } }
  function play() {
    if (stopped || timer || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    timer = setInterval(function () { show(i + 1); }, 5000);
  }
  function userMove(n) { stopped = true; pause(); show(n); }

  shots.forEach(function (b, k) { b.addEventListener('click', function () { userMove(k); }); });
  document.getElementById('prev').onclick = function () { userMove(i - 1); };
  document.getElementById('next').onclick = function () { userMove(i + 1); };

  var wrap = document.querySelector('.stage-wrap');
  wrap.addEventListener('mouseenter', pause);
  wrap.addEventListener('mouseleave', play);
  wrap.addEventListener('focusin', pause);
  wrap.addEventListener('focusout', play);

  document.getElementById('open').onclick = function () {
    if (typeof lb.showModal !== 'function') return;
    stopped = true; pause();
    lb.showModal();
  };
  document.getElementById('lbPrev').onclick = function () { show(i - 1); };
  document.getElementById('lbNext').onclick = function () { show(i + 1); };
  document.getElementById('lbClose').onclick = function () { lb.close(); };
  lb.addEventListener('click', function (e) { if (e.target === lb) lb.close(); });
  document.addEventListener('keydown', function (e) {
    if (!lb.open) return;
    if (e.key === 'ArrowLeft') show(i - 1);
    if (e.key === 'ArrowRight') show(i + 1);
  });

  show(0);
  play();
})();
