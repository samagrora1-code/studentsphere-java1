(function () {
  var el = document.getElementById('pickmap');
  if (!el || !window.L) return;
  var latEl = document.getElementById('newLat'), lngEl = document.getElementById('newLng');
  var msg = document.getElementById('pickmsg'), marker;
  var map = L.map('pickmap').setView([12.925, 77.625], 12);
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '\u00a9 OpenStreetMap contributors', maxZoom: 19
  }).addTo(map);

  function setPoint(lat, lng, zoom) {
    latEl.value = lat;
    lngEl.value = lng;
    if (marker) marker.setLatLng([lat, lng]); else marker = L.marker([lat, lng]).addTo(map);
    msg.textContent = 'Location selected. Click the map to move it.';
    if (zoom) map.setView([lat, lng], 16);
  }
  map.on('click', function (e) { setPoint(e.latlng.lat, e.latlng.lng, false); });
  if (latEl.value && lngEl.value) setPoint(Number(latEl.value), Number(lngEl.value), true);

  var link = document.getElementById('maplink');
  if (link && window.Geo) {
    link.addEventListener('input', function () {
      var text = link.value.trim();
      if (!text) return;
      var c = Geo.parseMapsLink(text);
      if (c) setPoint(c.lat, c.lng, true);
      else msg.textContent = 'No location found in this link. Use a full Google Maps link, or click the map.';
    });
  }
  document.getElementById('here').onclick = function () {
    msg.textContent = 'Finding you\u2026';
    navigator.geolocation.getCurrentPosition(function (p) {
      setPoint(p.coords.latitude, p.coords.longitude, true);
    }, function () {
      msg.textContent = 'Location unavailable. Click the map instead.';
    });
  };
  var clear = document.getElementById('clearpin');
  if (clear) clear.onclick = function () {
    latEl.value = ''; lngEl.value = '';
    if (marker) { map.removeLayer(marker); marker = null; }
    msg.textContent = 'Location cleared. Click the map to mark it again.';
  };
  var pg = document.getElementById('pgform');   // only the PG form requires a location
  if (pg) pg.addEventListener('submit', function (e) {
    if (!latEl.value) { e.preventDefault(); msg.textContent = 'Click the map to mark the PG location first.'; el.scrollIntoView(); }
  });
})();
