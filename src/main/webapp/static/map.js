(function () {
  var el = document.getElementById('map');
  if (!el || !window.L) return;
  var map = L.map('map').setView([12.925, 77.625], 12);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { attribution: '&copy; OpenStreetMap contributors', maxZoom: 19 }).addTo(map);
  var points = [];
  document.querySelectorAll('.stay').forEach(function (card) {
    var lat = Number(card.dataset.lat), lng = Number(card.dataset.lng);
    if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) return;
    var point = [lat, lng], popup = document.createElement('div'), title = document.createElement('strong'), link = document.createElement('a');
    title.textContent = card.dataset.name || 'PG'; link.href = card.dataset.url || '#'; link.textContent = 'View details'; link.style.display = 'block';
    popup.appendChild(title); popup.appendChild(link); L.marker(point).addTo(map).bindPopup(popup); points.push(point);
  });
  var latInput = document.getElementById('lat'), lngInput = document.getElementById('lng');
  if (latInput && lngInput && latInput.value && lngInput.value) {
    var me = [Number(latInput.value), Number(lngInput.value)];
    if (Number.isFinite(me[0]) && Number.isFinite(me[1])) { L.circleMarker(me, { color: '#D9534F' }).addTo(map).bindPopup('Your location'); points.push(me); }
  }
  if (points.length) map.fitBounds(points, { padding: [30, 30], maxZoom: 15 });
  window.studentSphereFinderMap = map;
})();
