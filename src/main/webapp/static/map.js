(function () {
  var el = document.getElementById('map');
  if (!el || !window.L) return;
  var form = document.getElementById('filter');
  var lat = document.getElementById('lat'), lng = document.getElementById('lng');
  var msg = document.getElementById('msg');
  var listView = document.getElementById('listView'), mapView = document.getElementById('mapView');
  var layout = document.getElementById('resultsLayout');
  var bList = document.getElementById('vlist'), bMap = document.getElementById('vmap');
  var bBoth = document.getElementById('vboth'), map = null;

  function build() {
    if (map || !el.offsetWidth) return;
    map = L.map('map', { scrollWheelZoom: false }).setView([12.9716, 77.5946], 12);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors', maxZoom: 19
    }).addTo(map);
    var points = [];
    document.querySelectorAll('.stay').forEach(function (card) {
      var rawLat = card.dataset.lat, rawLng = card.dataset.lng;
      if (!rawLat || !rawLng) return;
      var point = [Number(rawLat), Number(rawLng)];
      if (!Number.isFinite(point[0]) || !Number.isFinite(point[1]) ||
          Math.abs(point[0]) > 90 || Math.abs(point[1]) > 180 ||
          (point[0] === 0 && point[1] === 0)) return;
      var box = document.createElement('div');
      var title = document.createElement('b');
      title.textContent = card.dataset.name || 'PG listing';
      var link = document.createElement('a');
      link.href = card.dataset.href;
      link.textContent = 'View details';
      box.appendChild(title);
      box.appendChild(document.createElement('br'));
      box.appendChild(link);
      L.marker(point).addTo(map).bindPopup(box);
      points.push(point);
    });
    if (lat && lng && lat.value && lng.value) {
      var me = [Number(lat.value), Number(lng.value)];
      if (Number.isFinite(me[0]) && Number.isFinite(me[1])) {
        L.circleMarker(me, { color: '#d94848', radius: 7 }).addTo(map).bindPopup('Your location');
        points.push(me);
      }
    }
    if (points.length) map.fitBounds(points, { padding: [28, 28], maxZoom: 14 });
  }

  function setMode(mode) {
    layout.classList.remove('mode-split', 'mode-list', 'mode-map');
    layout.classList.add('mode-' + mode);
    [bBoth, bList, bMap].forEach(function (button) {
      var active = (button === bBoth && mode === 'split') ||
                   (button === bList && mode === 'list') ||
                   (button === bMap && mode === 'map');
      button.classList.toggle('alt', !active);
      button.setAttribute('aria-pressed', active ? 'true' : 'false');
    });
    if (mode !== 'list') {
      build();
      if (map) setTimeout(function () { map.invalidateSize(); }, 80);
    }
  }

  bBoth.onclick = function () { setMode('split'); };
  bList.onclick = function () { setMode('list'); };
  bMap.onclick = function () { setMode('map'); };
  setMode('split');

  document.getElementById('locate').onclick = function () {
    msg.textContent = 'Finding your location…';
    if (!navigator.geolocation) {
      msg.textContent = 'Location is unavailable. Enter your area or college below.';
      return;
    }
    navigator.geolocation.getCurrentPosition(function (p) {
      lat.value = p.coords.latitude;
      lng.value = p.coords.longitude;
      form.submit();
    }, function () {
      msg.textContent = 'Location permission was denied. Enter your area or college below.';
    });
  };
  document.getElementById('manualGo').onclick = function () {
    var q = document.getElementById('manual').value.trim();
    if (!q) { msg.textContent = 'Type an area or college name first.'; return; }
    msg.textContent = 'Searching…';
    fetch('https://nominatim.openstreetmap.org/search?format=json&limit=1&countrycodes=in&q=' + encodeURIComponent(q))
      .then(function (r) { return r.json(); })
      .then(function (a) {
        if (!a.length) { msg.textContent = 'That place was not found. Try a more specific name.'; return; }
        lat.value = a[0].lat;
        lng.value = a[0].lon;
        form.submit();
      })
      .catch(function () { msg.textContent = 'Place search is unavailable right now. Try again later.'; });
  };
})();