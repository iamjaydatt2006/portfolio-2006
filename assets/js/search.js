(function () {
  'use strict';

  var root = document.querySelector('[data-search]');
  if (!root) return;

  var input = root.querySelector('[data-search-input]');
  var typeWrap = root.querySelector('[data-search-types]');
  var typeSelect = root.querySelector('[data-search-type]');
  var status = root.querySelector('[data-search-status]');
  var results = root.querySelector('[data-search-results]');
  var index = null;
  var loading = null;

  function tokens(value) {
    return value.toLowerCase().split(/[^a-z0-9+#.]+/).filter(Boolean);
  }

  function load() {
    if (loading) return loading;
    loading = fetch(root.getAttribute('data-index'), { credentials: 'same-origin' })
      .then(function (response) {
        if (!response.ok) throw new Error('HTTP ' + response.status);
        return response.json();
      })
      .then(function (data) {
        index = data.map(function (item) {
          item.fields = {
            t: item.t.toLowerCase(),
            x: (item.x || '').toLowerCase(),
            d: (item.d || '').toLowerCase(),
            b: (item.b || '').toLowerCase()
          };
          return item;
        });
        return index;
      });
    return loading;
  }

  function score(item, terms) {
    var total = 0;
    for (var i = 0; i < terms.length; i++) {
      var t = terms[i];
      var s = 0;
      if (item.fields.t.indexOf(t) !== -1) s += 5;
      if (item.fields.x.indexOf(t) !== -1) s += 3;
      if (item.fields.d.indexOf(t) !== -1) s += 2;
      if (item.fields.b.indexOf(t) !== -1) s += 1;
      if (s === 0) return 0;
      total += s;
    }
    return total;
  }

  function render(items, query) {
    results.textContent = '';
    items.forEach(function (item) {
      var li = document.createElement('li');
      li.className = 'search-result';

      var kind = document.createElement('p');
      kind.className = 'search-result__kind';
      kind.textContent = item.k;

      var heading = document.createElement('h2');
      heading.className = 'search-result__title';
      var link = document.createElement('a');
      link.href = item.u;
      link.textContent = item.t;
      heading.appendChild(link);

      var desc = document.createElement('p');
      desc.className = 'search-result__desc';
      desc.textContent = item.d;

      li.appendChild(kind);
      li.appendChild(heading);
      li.appendChild(desc);
      results.appendChild(li);
    });
    if (items.length === 0 && query) {
      status.textContent = 'No results for "' + query + '". Try fewer words, or browse the blog, projects or products.';
    } else if (query) {
      status.textContent = items.length + (items.length === 1 ? ' result' : ' results') + ' for "' + query + '"';
    } else {
      status.textContent = '';
    }
  }

  function run(updateUrl) {
    var query = input.value.trim();
    var terms = tokens(query);
    if (updateUrl && window.history.replaceState) {
      var url = new URL(window.location.href);
      if (query) url.searchParams.set('q', query); else url.searchParams.delete('q');
      window.history.replaceState(null, '', url);
    }
    if (terms.length === 0) { render([], ''); return; }
    status.textContent = 'Searching';
    load().then(function (data) {
      var wanted = typeSelect.value;
      var found = data
        .filter(function (item) { return !wanted || item.k === wanted; })
        .map(function (item) { return { item: item, s: score(item, terms) }; })
        .filter(function (entry) { return entry.s > 0; })
        .sort(function (a, b) { return b.s - a.s; })
        .map(function (entry) { return entry.item; });
      render(found, query);
    }, function () {
      status.textContent = 'Search is unavailable right now. Please browse the blog, projects or products instead.';
    });
  }

  typeWrap.hidden = false;
  var timer;
  input.addEventListener('input', function () {
    clearTimeout(timer);
    timer = setTimeout(function () { run(true); }, 150);
  });
  typeSelect.addEventListener('change', function () { run(false); });
  root.querySelector('form').addEventListener('submit', function (event) {
    event.preventDefault();
    run(true);
  });

  var initial = new URL(window.location.href).searchParams.get('q');
  if (initial) { input.value = initial; run(false); }
  input.addEventListener('focus', load, { once: true });
})();
