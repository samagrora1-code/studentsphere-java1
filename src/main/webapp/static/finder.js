(function () {
  var list = document.getElementById('stayResults'), mapEl = document.getElementById('map');
  var listBtn = document.getElementById('listViewBtn'), mapBtn = document.getElementById('mapViewBtn');
  function showMap(show) {
    if (!list || !mapEl) return;
    list.hidden = show; mapEl.hidden = !show;
    listBtn.classList.toggle('active', !show); mapBtn.classList.toggle('active', show);
    if (show && window.studentSphereFinderMap) setTimeout(function () { window.studentSphereFinderMap.invalidateSize(); }, 80);
  }
  if (listBtn) listBtn.addEventListener('click', function () { showMap(false); });
  if (mapBtn) mapBtn.addEventListener('click', function () { showMap(true); });
  var form = document.getElementById('filter');
  if (form) form.addEventListener('submit', function (event) {
    var sort = form.querySelector('[name=sort]'), lat = document.getElementById('lat'), lng = document.getElementById('lng');
    if (sort && sort.value === 'distance' && (!lat.value || !lng.value) && navigator.geolocation) {
      event.preventDefault();
      var msg = document.getElementById('msg'); msg.textContent = 'Getting your location to sort by distance…';
      navigator.geolocation.getCurrentPosition(function (p) { lat.value = p.coords.latitude; lng.value = p.coords.longitude; form.submit(); }, function () { msg.textContent = 'Location unavailable. Use the location button or choose another sort order.'; }, { enableHighAccuracy: true, timeout: 10000 });
    }
  });
  var locate = document.getElementById('locate');
  if (locate) locate.addEventListener('click', function () {
    var msg = document.getElementById('msg'), lat = document.getElementById('lat'), lng = document.getElementById('lng');
    if (!navigator.geolocation) { msg.textContent = 'Location is not supported by this browser.'; return; }
    msg.textContent = 'Finding your location…';
    navigator.geolocation.getCurrentPosition(function (p) { lat.value = p.coords.latitude; lng.value = p.coords.longitude; document.getElementById('filter').submit(); }, function () { msg.textContent = 'Location unavailable. Search by area instead.'; }, { enableHighAccuracy: true, timeout: 10000 });
  });
})();
