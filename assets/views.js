// Keep the full set of plates and their links usable before the search index loads.
(() => {
  const layout = document.querySelector('.se-layout');
  const bar = layout.querySelector('.se-bar');
  const gallery = layout.querySelector('.gallery');
  const field = bar.querySelector('[name=q]');
  const sort = bar.querySelector('select');
  const clear = bar.querySelector('.clear-search');
  const chips = layout.querySelector('.selections');
  const filters = document.getElementById('plate-filters');
  const languages = layout.querySelector('.versions');
  const url = new URL(location.href);
  const groups = {
    type: 'Subject type', area: 'Area', subject: 'Subject', artist: 'Draughtsman', engraver: 'Engraver',
    contributor: 'Author', director: 'Engraving director', printer: 'Printer'
  };
  const normalize = s => s.normalize('NFD').toLowerCase().replace(/\p{M}/gu, '').replace(/ß/g, 'ss')
    .replace(/[’‘]/g, "'");
  const make = (tag, text) => {
    const el = document.createElement(tag);
    if (text) el.textContent = text;
    return el;
  };

  function setup(index) {
    const records = index.map(({id, facets, title, title_de, text}) => {
      const el = document.getElementById('plate-' + id);
      return {id, el, facets, titles: {en: title, de: title_de},
        search: normalize([id, title, title_de, text, ...Object.values(facets).flat()].join(' '))};
    });
    const german = new Map(index.flatMap(record => Object.entries(record.labels_de || {})));
    const options = [];
    for (const [name, title] of Object.entries(groups)) {
      const values = new Set(records.flatMap(record => record.facets[name]));
      const section = make('details');
      section.open = name === 'type' || url.searchParams.has(name);
      section.append(make('summary', title));
      const list = make('div');
      list.className = 'filter-list';
      for (const value of [...values].sort((a,b) => a.localeCompare(b, 'de'))) {
        const input = make('input'), count = make('small'), label = make('label');
        input.type = 'checkbox';
        input.name = name;
        input.value = value;
        input.checked = url.searchParams.getAll(name).includes(value);
        const caption = make('span', value);
        label.append(input, caption, count);
        list.append(label);
        options.push({name, value, input, count, caption});
      }
      section.append(list);
      filters.append(section);
    }

    function draw(update = true) {
      const lang = languages.querySelector('input:checked').value;
      const label = value => lang === 'de' ? german.get(value) || value : value;
      const terms = normalize(field.value.trim()).split(/\s+/);
      const selected = options.filter(option => option.input.checked);
      const active = Object.keys(groups).map(name => ({
        name, values: selected.filter(o => o.name === name).map(o => o.value)
      })).filter(group => group.values.length);
      const results = records.filter(record => terms.every(term => record.search.includes(term)));
      const matches = (record, skip) => active.every(({name, values}) =>
        skip === name || values.some(value => record.facets[name].includes(value)));
      for (const option of options) {
        const count = results.filter(r => r.facets[option.name].includes(option.value) && matches(r, option.name)).length;
        const text = label(option.value);
        if (option.caption.textContent !== text) option.caption.textContent = text;
        option.input.disabled = !count && !option.input.checked;
        option.count.textContent = count;
      }
      const visible = new Set(results.filter(r => matches(r)));
      for (const r of records) {
        r.el.hidden = !visible.has(r);
        const link = r.el.firstElementChild;
        if (link.getAttribute('href') !== link.dataset[lang]) {
          link.href = link.dataset[lang];
          for (const title of link.querySelectorAll('.plate-title')) title.hidden = title.lang !== lang;
        }
      }
      const order = sort.value === 'title'
        ? [...records].sort((a,b) => a.titles[lang].localeCompare(b.titles[lang], lang))
        : records;
      if (gallery.dataset.order !== sort.value + lang) {
        gallery.append(...order.map(r => r.el));
        gallery.dataset.order = sort.value + lang;
      }
      chips.replaceChildren();
      for (const {input, value} of selected) {
        const button = make('button', label(value));
        button.type = 'button';
        button.className = 'selection';
        button.setAttribute('aria-label', 'Remove ' + label(value));
        button.onclick = () => { input.checked = false; draw(); field.focus({preventScroll: true}); };
        chips.append(button);
      }
      chips.hidden = selected.length === 0;
      clear.hidden = chips.hidden && !field.value;
      bar.querySelector('.selection-count').textContent = selected.length ? ' (' + selected.length + ')' : '';
      bar.querySelector('.result-count').textContent = visible.size + (visible.size === 1 ? ' plate' : ' plates');
      layout.querySelector('.no-results').hidden = visible.size > 0;
      if (!update) return;

      const next = new URL(location.href);
      next.hash = '';
      for (const key of ['q', 'lang', 'sort', ...Object.keys(groups)]) next.searchParams.delete(key);
      if (field.value.trim()) next.searchParams.set('q', field.value.trim());
      if (lang === 'de') next.searchParams.set('lang', lang);
      if (sort.value === 'title') next.searchParams.set('sort', sort.value);
      for (const {name, value} of selected) next.searchParams.append(name, value);
      history.replaceState(history.state, '', next);
      if (layout.getBoundingClientRect().top < parseFloat(getComputedStyle(bar).top)) layout.scrollIntoView();
    }

    field.value = url.searchParams.get('q') || '';
    if (url.searchParams.get('lang') === 'de') languages.querySelector('[value=de]').checked = true;
    if (url.searchParams.get('sort') === 'title') sort.value = 'title';
    field.addEventListener('input', () => draw());
    for (const el of [sort, languages, filters]) el.addEventListener('change', () => draw());
    clear.onclick = () => {
      for (const {input} of options) input.checked = false;
      field.value = '';
      draw();
      field.focus({preventScroll: true});
    };
    bar.hidden = false;
    draw(false);
  }

  fetch(layout.dataset.index).then(response => response.json()).then(setup).catch(error => {
    console.warn('Plate search unavailable', error);
  });
})();
