(function () {
  var el = document.getElementById('map');
  if (!el || !window.L) return;
  var map = L.map('map').setView([12.925, 77.625], 12);
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '\u00a9 OpenStreetMap contributors', maxZoom: 19
  }).addTo(map);

  var points = [];
  document.querySelectorAll('.stay').forEach(function (card) {
    var ll = [Number(card.dataset.lat), Number(card.dataset.lng)];
    var label = document.createElement('div');
    label.textContent = card.dataset.name; // textContent keeps names safe
    L.marker(ll).addTo(map).bindPopup(label);
    points.push(ll);
  });

  var lat = document.getElementById('lat'), lng = document.getElementById('lng');
  if (lat.value && lng.value) {
    var me = [Number(lat.value), Number(lng.value)];
    L.circleMarker(me, { color: 'red' }).addTo(map).bindPopup('You are here');
    points.push(me);
  }
  if (points.length) map.fitBounds(points, { padding: [30, 30], maxZoom: 15 });

  var msg = document.getElementById('msg');
  document.getElementById('locate').onclick = function () {
    msg.textContent = 'Finding you\u2026';
    navigator.geolocation.getCurrentPosition(function (p) {
      lat.value = p.coords.latitude;
      lng.value = p.coords.longitude;
      document.getElementById('filter').submit();
    }, function () {
      msg.textContent = 'Location unavailable. Allow access or search by area.';
    });
  };

  var newLat = document.getElementById('newLat'), newLng = document.getElementById('newLng'), pin;
  if (newLat) {
    map.on('click', function (e) {
      newLat.value = e.latlng.lat;
      newLng.value = e.latlng.lng;
      if (pin) pin.setLatLng(e.latlng); else pin = L.circleMarker(e.latlng, { color: 'green' }).addTo(map);
      msg.textContent = 'Location selected for the new accommodation';
    });
    document.getElementById('addStay').onsubmit = function (e) {
      if (!newLat.value) { e.preventDefault(); msg.textContent = 'Click the map to set the location first.'; el.scrollIntoView(); }
    };
  }
})();
