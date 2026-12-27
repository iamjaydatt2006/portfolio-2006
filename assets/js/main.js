(function () {
  'use strict';

  document.documentElement.classList.add('js');

  // Shared polite live region for short status messages -----------------------
  var live = document.createElement('p');
  live.className = 'sr-only';
  live.setAttribute('role', 'status');
  live.setAttribute('aria-live', 'polite');
  document.body.appendChild(live);

  function announce(message) {
    live.textContent = '';
    window.setTimeout(function () { live.textContent = message; }, 30);
  }

  // Mobile navigation ---------------------------------------------------------
  var toggle = document.querySelector('.nav-toggle');
  var menu = document.getElementById('site-nav');
  var label = toggle && toggle.querySelector('.nav-toggle__label');
  var desktop = window.matchMedia('(min-width: 64em)');

  function setMenu(open) {
    menu.classList.toggle('is-open', open);
    toggle.setAttribute('aria-expanded', String(open));
    if (label) label.textContent = open ? 'Close' : 'Menu';
  }

  if (toggle && menu) {
    toggle.hidden = false;

    toggle.addEventListener('click', function () {
      setMenu(toggle.getAttribute('aria-expanded') !== 'true');
    });

    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape' && toggle.getAttribute('aria-expanded') === 'true') {
        setMenu(false);
        toggle.focus();
      }
    });

    menu.addEventListener('click', function (event) {
      if (event.target.closest('a')) setMenu(false);
    });

    var onChange = function () { if (desktop.matches) setMenu(false); };
    if (desktop.addEventListener) desktop.addEventListener('change', onChange);
    else desktop.addListener(onChange);
  }

  // Copy buttons (email address, article link) -------------------------------
  var canCopy = navigator.clipboard && window.isSecureContext;

  function copyText(text, done) {
    navigator.clipboard.writeText(text).then(function () { done(true); }, function () { done(false); });
  }

  if (canCopy) {
    document.querySelectorAll('[data-copy]').forEach(function (button) {
      var target = button.querySelector('[data-copy-label]') || button;
      var original = target.textContent;
      var visible = document.querySelector('[data-copy-visible]');
      var timer;

      button.hidden = false;
      button.addEventListener('click', function () {
        copyText(button.getAttribute('data-copy'), function (ok) {
          var message = ok ? 'Copied to clipboard.' : 'Copy failed. Select the text and copy it manually.';
          target.textContent = ok ? 'Copied' : 'Copy failed';
          announce(message);
          if (visible && button.closest('.contact-actions, .actions')) visible.textContent = message;
          clearTimeout(timer);
          timer = setTimeout(function () {
            target.textContent = original;
            if (visible) visible.textContent = '';
          }, 2500);
        });
      });
    });

    // Copy buttons for code blocks inside articles.
    document.querySelectorAll('[data-article-body] div.highlighter-rouge').forEach(function (block) {
      var pre = block.querySelector('pre');
      if (!pre) return;
      var button = document.createElement('button');
      button.type = 'button';
      button.className = 'code-copy';
      button.textContent = 'Copy';
      button.setAttribute('aria-label', 'Copy code to clipboard');
      block.appendChild(button);
      button.addEventListener('click', function () {
        copyText(pre.innerText.replace(/\n$/, ''), function (ok) {
          button.textContent = ok ? 'Copied' : 'Failed';
          announce(ok ? 'Code copied to clipboard.' : 'Copy failed.');
          setTimeout(function () { button.textContent = 'Copy'; }, 2000);
        });
      });
    });
  }

  // Listing search and filters (projects, products) --------------------------
  var filter = document.querySelector('[data-filter]');
  var list = document.querySelector('[data-filter-items]');
  if (filter && list) {
    var items = Array.prototype.slice.call(list.querySelectorAll(':scope > li'));
    var search = filter.querySelector('[data-filter-search]');
    var select = filter.querySelector('[data-filter-select="tech"]');
    var buttons = filter.querySelectorAll('[data-filter-value]');
    var status = filter.querySelector('[data-filter-status]');
    var empty = document.querySelector('[data-filter-empty]');
    var noun = filter.getAttribute('data-filter-noun') || 'items';
    var state = { q: '', category: '', tech: '' };
    filter.hidden = false;

    var apply = function () {
      var terms = state.q.toLowerCase().split(/\s+/).filter(Boolean);
      var shown = 0;
      items.forEach(function (item) {
        var text = (item.getAttribute('data-text') || '') + ' ' + (item.getAttribute('data-tech') || '').replace(/\|/g, ' ');
        var matchText = terms.every(function (t) { return text.indexOf(t) !== -1; });
        var matchCategory = !state.category || item.getAttribute('data-category') === state.category;
        var techs = (item.getAttribute('data-tech') || '').split('|');
        var matchTech = !state.tech || techs.indexOf(state.tech) !== -1;
        var match = matchText && matchCategory && matchTech;
        item.hidden = !match;
        if (match) shown++;
      });
      var singular = noun.replace(/s$/, '');
      if (status) status.textContent = shown + ' ' + (shown === 1 ? singular : noun) + ' shown';
      if (empty) empty.hidden = shown !== 0;
    };

    if (search) search.addEventListener('input', function () { state.q = search.value; apply(); });
    if (select) select.addEventListener('change', function () { state.tech = select.value; apply(); });
    buttons.forEach(function (button) {
      button.addEventListener('click', function () {
        state.category = button.getAttribute('data-filter-value');
        buttons.forEach(function (b) { b.setAttribute('aria-pressed', String(b === button)); });
        apply();
      });
    });
  }
})();
