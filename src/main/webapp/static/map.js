(function () {
  var el = document.getElementById('map');
  if (!el || !window.L) return;
  var form = document.getElementById('filter'), lat = document.getElementById('lat'), lng = document.getElementById('lng');
  var msg = document.getElementById('msg'), listView = document.getElementById('listView'), mapView = document.getElementById('mapView');
  var bList = document.getElementById('vlist'), bMap = document.getElementById('vmap'), map = null;

  function build() {
    map = L.map('map').setView([12.925, 77.625], 12);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '\u00a9 OpenStreetMap contributors', maxZoom: 19
    }).addTo(map);
    var points = [];
    document.querySelectorAll('.stay').forEach(function (card) {
      var ll = [Number(card.dataset.lat), Number(card.dataset.lng)];
      var box = document.createElement('div');
      var title = document.createElement('b');
      title.textContent = card.dataset.name; // textContent keeps names safe
      var link = document.createElement('a');
      link.href = card.dataset.href;
      link.textContent = 'View details';
      box.appendChild(title);
      box.appendChild(document.createElement('br'));
      box.appendChild(link);
      L.marker(ll).addTo(map).bindPopup(box);
      points.push(ll);
    });
    if (lat.value && lng.value) {
      var me = [Number(lat.value), Number(lng.value)];
      L.circleMarker(me, { color: 'red' }).addTo(map).bindPopup('Your location');
      points.push(me);
    }
    if (points.length) map.fitBounds(points, { padding: [30, 30], maxZoom: 15 });
  }
  function show(mapOn) {
    listView.hidden = mapOn;
    mapView.hidden = !mapOn;
    bMap.classList.toggle('alt', !mapOn);
    bList.classList.toggle('alt', mapOn);
    if (mapOn) { if (!map) build(); else map.invalidateSize(); }
  }
  bList.onclick = function () { show(false); };
  bMap.onclick = function () { show(true); };

  document.getElementById('locate').onclick = function () {
    msg.textContent = 'Finding you\u2026';
    navigator.geolocation.getCurrentPosition(function (p) {
      lat.value = p.coords.latitude;
      lng.value = p.coords.longitude;
      form.submit();
    }, function () {
      msg.textContent = 'Location permission was denied. Type your area or college below and click "Set location".';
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
        lat.value = a[0].lat;
        lng.value = a[0].lon;
        form.submit();
      })
      .catch(function () { msg.textContent = 'Place search is unavailable right now. Try again later.'; });
  };
})();
