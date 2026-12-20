(function () {
  // ---- Read more
  var about = document.getElementById('about'), more = document.getElementById('more');
  if (about && more) {
    if (about.scrollHeight > about.clientHeight + 4) more.hidden = false; else about.classList.remove('clamp');
    more.onclick = function () {
      var open = about.classList.toggle('clamp');
      more.textContent = open ? 'Read more' : 'Read less';
    };
  }

  // ---- Photo viewer ("View all")
  var gal = document.querySelector('.gal'), dlg = document.getElementById('gdlg');
  if (gal && dlg && typeof dlg.showModal === 'function') {
    var ids = gal.dataset.ids.split(','), base = gal.dataset.base, i = 0;
    var img = document.getElementById('gimg'), count = document.getElementById('gcount');
    var show = function (n) {
      i = (n + ids.length) % ids.length;
      img.src = base + ids[i];
      count.textContent = 'Photo ' + (i + 1) + ' of ' + ids.length;
    };
    gal.querySelectorAll('[data-i]').forEach(function (b) {
      b.addEventListener('click', function () { show(Number(b.dataset.i)); dlg.showModal(); });
    });
    document.getElementById('gprev').onclick = function () { show(i - 1); };
    document.getElementById('gnext').onclick = function () { show(i + 1); };
    document.getElementById('gclose').onclick = function () { dlg.close(); };
    dlg.addEventListener('click', function (e) { if (e.target === dlg) dlg.close(); });
    document.addEventListener('keydown', function (e) {
      if (!dlg.open) return;
      if (e.key === 'ArrowLeft') show(i - 1);
      if (e.key === 'ArrowRight') show(i + 1);
    });
  }

  // ---- Map tabs, distance and nearby places
  var el = document.getElementById('vmap');
  if (!el || !window.Geo) return;
  var lat = Number(el.dataset.lat), lng = Number(el.dataset.lng);
  var gmap = document.getElementById('gmap'), nmap = document.getElementById('nmap');
  var tG = document.getElementById('tGoogle'), tN = document.getElementById('tNear');
  var msg = document.getElementById('distmsg');
  var map = null, meLL = null, meLayer = null, places = [];

  function drawMe() {
    if (!map || !meLL) return;
    if (meLayer) map.removeLayer(meLayer);
    meLayer = L.circleMarker(meLL, { color: 'red' }).addTo(map).bindPopup('You are here');
    map.fitBounds([[lat, lng], meLL], { padding: [40, 40], maxZoom: 15 });
  }
  function drawPlaces() {
    if (!map) return;
    places.forEach(function (p) {
      L.circleMarker([p.lat, p.lng], { radius: 5, color: '#164477', weight: 1, fillOpacity: 0.7 }).addTo(map).bindTooltip(p.name);
    });
    places = [];
  }
  function ensureMap() {
    if (map || !window.L) return;
    map = L.map('vmap').setView([lat, lng], 15);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '\u00a9 OpenStreetMap contributors', maxZoom: 19
    }).addTo(map);
    var pin = document.createElement('b');
    pin.textContent = el.dataset.name;
    L.marker([lat, lng]).addTo(map).bindPopup(pin);
    drawMe();
    drawPlaces();
  }
  tG.onclick = function () { gmap.hidden = false; nmap.hidden = true; tG.classList.remove('alt'); tN.classList.add('alt'); };
  tN.onclick = function () {
    gmap.hidden = true; nmap.hidden = false; tN.classList.remove('alt'); tG.classList.add('alt');
    ensureMap();
    if (map) map.invalidateSize();
  };

  function setMe(la, lo) {
    meLL = [la, lo];
    msg.textContent = 'About ' + Geo.km(la, lo, lat, lng).toFixed(1) + ' km from you in a straight line.';
    drawMe();
  }
  document.getElementById('myloc').onclick = function () {
    msg.textContent = 'Finding you\u2026';
    navigator.geolocation.getCurrentPosition(function (p) {
      setMe(p.coords.latitude, p.coords.longitude);
    }, function () {
      msg.textContent = 'Location permission was denied. Type your area or college below instead.';
    });
  };
  document.getElementById('manualGo').onclick = function () {
    var q = document.getElementById('manual').value.trim();
    if (!q) { msg.textContent = 'Type an area or college name first.'; return; }
    msg.textContent = 'Searching\u2026';
    fetch('https://nominatim.openstreetmap.org/search?format=json&limit=1&countrycodes=in&q=' + encodeURIComponent(q))
      .then(function (r) { return r.json(); })
      .then(function (a) {
        if (!a.length) { msg.textContent = 'That place was not found. Try a more specific name.'; return; }
        setMe(Number(a[0].lat), Number(a[0].lon));
      })
      .catch(function () { msg.textContent = 'Place search is unavailable right now. Try again later.'; });
  };

  // Nearby places from OpenStreetMap (real data, shown with straight-line distances)
  function fill(id, list) {
    var ul = document.getElementById(id);
    ul.textContent = '';
    if (!list.length) { var none = document.createElement('li'); none.textContent = 'None found nearby.'; ul.appendChild(none); return; }
    list.forEach(function (p) {
      var li = document.createElement('li');
      li.textContent = p.name + ' \u2013 ' + p.km.toFixed(1) + ' km';
      ul.appendChild(li);
      places.push(p);
    });
  }
  fetch('https://overpass-api.de/api/interpreter', { method: 'POST', body: new URLSearchParams({ data: Geo.query(lat, lng) }) })
    .then(function (r) { if (!r.ok) throw new Error('bad status'); return r.json(); })
    .then(function (data) {
      var g = Geo.group(data.elements || [], lat, lng, 5);
      fill('n-colleges', g.colleges); fill('n-bus', g.bus); fill('n-metro', g.metro); fill('n-hospitals', g.hospitals);
      drawPlaces();
    })
    .catch(function () {
      ['n-colleges', 'n-bus', 'n-metro', 'n-hospitals'].forEach(function (id) {
        document.getElementById(id).innerHTML = '<li>Could not load nearby places right now.</li>';
      });
    });
})();
