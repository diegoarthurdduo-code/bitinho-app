/* Abertura do Bitinho: splash animado, mascote e apresentação curta antes do login. */
(function () {
  var jaVista = false;
  var slides = [
    ['Oi, eu sou o Bitinho!', 'Vou aprender com você, um pouquinho todo dia.'],
    ['Lições curtas', 'Programação, informática e IA sem complicação.'],
    ['Evolua e personalize', 'Conclua capítulos e libere novos visuais para mim.']
  ];

  /* Splash: o Bitinho cai, gira, pulsa, abre espaço para o nome e inunda a tela de roxo. */
  function splash(el, fim) {
    var camada = el.querySelector('.intro-splash'), bit = camada.querySelector('.splash-bit');
    var nome = camada.querySelector('.splash-nome'), onda = camada.querySelector('.splash-onda');
    var r = bit.getBoundingClientRect(), base = camada.getBoundingClientRect();
    var x = r.left + r.width / 2 - base.left, y = r.top + r.height / 2 - base.top;
    var dx = base.width / 2 - x, meio = 'translate(' + dx + 'px,0) ';
    function anim(alvo, quadros, ms, atraso) {
      alvo.animate(quadros, { duration: ms, delay: atraso || 0, fill: 'both', easing: 'cubic-bezier(.4,0,.2,1)' });
    }
    var n = nome.getBoundingClientRect(), centro = base.width / 2 - (n.left + n.width / 2 - base.left);
    onda.style.left = x + 'px';
    onda.style.top = y + 'px';
    anim(bit, [
      { offset: 0, opacity: 0, transform: 'translate(' + dx + 'px,-200px) scale(1)' },
      { offset: .2, opacity: 1, transform: meio + 'scale(1.5)' },
      { offset: .38, transform: meio + 'scale(1.3) rotate(0deg)' },
      { offset: .62, transform: meio + 'scale(1.3) rotate(360deg)' },
      { offset: .8, transform: meio + 'scale(1.9) rotate(360deg)' },
      { offset: 1, opacity: 1, transform: 'translate(0,0) scale(1) rotate(360deg)' }
    ], 2700);
    anim(nome, [{ opacity: 0, transform: 'translateX(30px)' }, { opacity: 1, transform: 'none' }], 400, 2350);
    anim(onda, [{ opacity: 0, transform: 'translate(-50%,-50%) scale(0) rotate(0deg)' }, { opacity: 1, offset: .1 }, { opacity: 1, transform: 'translate(-50%,-50%) scale(' + Math.hypot(base.width, base.height) / 20 + ') rotate(90deg)' }], 800, 3100);
    nome.animate([{ color: getComputedStyle(nome).color, transform: 'none' }, { color: '#fff', transform: 'translateX(' + centro + 'px) scale(1.15)' }], { duration: 500, delay: 3400, fill: 'forwards' });
    anim(bit, [{ opacity: 1 }, { opacity: 0 }], 200, 3150);
    setTimeout(fim, 4600);
  }

  window.BITINHO_INTRO = function (mascoteSvg, festaSvg) {
    if (jaVista) return;
    jaVista = true;
    var app = document.getElementById('app'), i = 0, pronta = false;
    var el = document.createElement('div');
    el.className = 'intro';
    el.setAttribute('role', 'dialog');
    el.setAttribute('aria-modal', 'true');
    el.setAttribute('aria-label', 'Apresentação do Bitinho');
    el.innerHTML = '<div class="intro-splash" aria-hidden="true"><i class="splash-onda"></i><div class="splash-linha"><span class="splash-nome">Bitinho</span><span class="splash-bit">' + mascoteSvg + '</span></div><img class="splash-logo" src="assets/codexa-logo.png" alt="Codexa"></div><button type="button" class="intro-pular">Pular</button>' +
      '<div class="intro-palco"><span class="intro-balao" aria-live="polite"></span><button type="button" class="intro-mascote" aria-label="Tocar no Bitinho">' + mascoteSvg + '</button>' +
      '<div class="intro-texto" aria-live="polite"><h1></h1><p></p></div></div>' +
      '<div class="intro-rodape"><div class="intro-pontos" aria-hidden="true"><i></i><i></i><i></i></div>' +
      '<button type="button" class="intro-avancar">Próximo</button>' +
      '<span class="intro-credito">Desenvolvido por <img src="assets/codexa-logo.png" alt="Codexa"></span></div>';
    document.body.appendChild(el);
    app.inert = true;

    var titulo = el.querySelector('h1'), texto = el.querySelector('p'), avancar = el.querySelector('.intro-avancar');
    var bit = el.querySelector('.intro-mascote'), calmo = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var falas = ['Oi! 👋', 'Faz cócegas!', 'Bora aprender?', 'Uhuu! 🎉'], toques = 0, volta, inicioX = null;
    function animar(alvo, quadros, ms) {
      if (!calmo && alvo.animate) alvo.animate(quadros, { duration: ms, easing: 'cubic-bezier(.3,.7,.4,1)' });
    }
    function faiscas(x, y, n) {
      if (calmo || !el.animate) return;
      var cores = ['#8d6bff', '#ff8fc0', '#f2b01e', '#8fe3b3', '#4cc9ff'];
      for (var k = 0; k < n; k++) {
        var f = document.createElement('span'), ang = Math.PI * 2 * k / n, d = 35 + Math.random() * 50;
        f.className = 'intro-faisca';
        f.style.cssText = 'left:' + x + 'px;top:' + y + 'px;background:' + cores[k % cores.length];
        el.appendChild(f);
        f.animate([{ transform: 'translate(-50%,-50%) scale(1)', opacity: 1 }, { transform: 'translate(' + Math.cos(ang) * d + 'px,' + Math.sin(ang) * d + 'px) scale(0)', opacity: 0 }], { duration: 650, easing: 'ease-out' }).onfinish = f.remove.bind(f);
      }
    }
    function olhar(e) {
      var c = bit.getBoundingClientRect(), dx = e.clientX - c.left - c.width / 2, dy = e.clientY - c.top - c.height / 2, d = Math.hypot(dx, dy) || 1;
      Array.prototype.forEach.call(bit.querySelectorAll('circle[r="2.3"]'), function (olho) { olho.style.transform = 'translate(' + dx / d * 2 + 'px,' + dy / d * 2.4 + 'px)'; });
    }
    el.addEventListener('pointermove', olhar);
    el.addEventListener('pointerdown', function (e) {
      inicioX = e.clientX;
      if (pronta) { olhar(e); faiscas(e.clientX, e.clientY, 8); }
    });
    el.addEventListener('pointerup', function (e) {
      var dx = inicioX === null ? 0 : e.clientX - inicioX;
      inicioX = null;
      if (!pronta || Math.abs(dx) < 50) return;
      var novo = Math.min(Math.max(i + (dx < 0 ? 1 : -1), 0), slides.length - 1);
      if (novo !== i) { i = novo; mostrar(); }
    });
    bit.onclick = function () {
      if (!pronta) return;
      var balao = el.querySelector('.intro-balao'), c = bit.getBoundingClientRect();
      balao.textContent = falas[toques % falas.length];
      balao.classList.add('visivel');
      bit.innerHTML = festaSvg;
      animar(bit, toques % 4 === 3
        ? [{ transform: 'rotate(0)' }, { transform: 'translateY(-40px) rotate(180deg)' }, { transform: 'rotate(360deg)' }]
        : [{ transform: 'scale(1)' }, { transform: 'scale(1.2,.8)' }, { transform: 'translateY(-34px) scale(.92,1.1)' }, { transform: 'scale(1)' }], 700);
      faiscas(c.left + c.width / 2, c.top + c.height / 2, 18);
      toques++;
      clearTimeout(volta);
      volta = setTimeout(function () { bit.innerHTML = mascoteSvg; balao.classList.remove('visivel'); }, 1300);
    };
    function mostrar() {
      if (pronta) {
        animar(el.querySelector('.intro-texto'), [{ opacity: 0, transform: 'translateX(40px)' }, { opacity: 1, transform: 'none' }], 400);
        animar(bit, [{ transform: 'rotate(0)' }, { transform: 'rotate(-12deg)' }, { transform: 'rotate(10deg)' }, { transform: 'rotate(0)' }], 550);
      }
      titulo.textContent = slides[i][0];
      texto.textContent = slides[i][1];
      avancar.textContent = i === slides.length - 1 ? 'Começar' : 'Próximo';
      Array.prototype.forEach.call(el.querySelectorAll('.intro-pontos i'), function (p, n) { p.className = n === i ? 'ativo' : ''; });
    }
    function revelar() {
      if (pronta) return;
      pronta = true;
      el.classList.add('pronta');
      animar(bit, [{ transform: 'translateY(0) scale(1)' }, { transform: 'translateY(-55px) scale(.9,1.15)' }, { transform: 'translateY(0) scale(1.22,.78)' }, { transform: 'translateY(-16px) scale(.96,1.05)' }, { transform: 'none' }], 1000);
      var c = bit.getBoundingClientRect();
      faiscas(c.left + c.width / 2, c.top + c.height / 2, 24);
      avancar.focus({ preventScroll: true });
    }
    function sair() {
      app.inert = false;
      animar(bit, [{ transform: 'none' }, { transform: 'scale(1.15,.85)' }, { transform: 'translateY(-70vh) scale(.6)' }], 450);
      el.classList.add('saindo');
      setTimeout(function () { el.remove(); }, 450);
    }
    el.querySelector('.intro-pular').onclick = sair;
    avancar.onclick = function () { if (i < slides.length - 1) { i++; mostrar(); } else sair(); };
    el.querySelector('.intro-splash').onclick = revelar;
    mostrar();
    if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches || !el.animate) {
      el.classList.add('calma');
      setTimeout(revelar, 2200);
    }
    else splash(el, revelar);
  };
})();