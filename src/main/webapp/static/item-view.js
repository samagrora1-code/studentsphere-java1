(function () {
  var el = document.getElementById('imap');
  if (!el || !window.L) return;
  var lat = Number(el.dataset.lat), lng = Number(el.dataset.lng);
  if (!isFinite(lat) || !isFinite(lng)) return;
  var map = L.map(el).setView([lat, lng], 15);
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '\u00a9 OpenStreetMap contributors', maxZoom: 19
  }).addTo(map);
  var label = document.createElement('b');
  label.textContent = el.dataset.name; // textContent keeps names safe
  L.marker([lat, lng]).addTo(map).bindPopup(label);
  setTimeout(function () { map.invalidateSize(); }, 0);
})();
