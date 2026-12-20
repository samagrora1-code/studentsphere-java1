(function () {
  // Location search for the finder: sorts results by distance (no map on this page).
  var form = document.getElementById('filter');
  if (!form) return;
  var lat = document.getElementById('lat'), lng = document.getElementById('lng'), msg = document.getElementById('msg');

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
