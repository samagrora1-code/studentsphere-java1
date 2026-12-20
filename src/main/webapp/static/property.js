(function () {
  var mapEl = document.getElementById('propertyMap');
  if (mapEl && window.L) {
    var lat = Number(mapEl.dataset.lat), lng = Number(mapEl.dataset.lng);
    if (Number.isFinite(lat) && Number.isFinite(lng) && Math.abs(lat) <= 90 && Math.abs(lng) <= 180) {
      var map = L.map(mapEl).setView([lat, lng], 15);
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19, attribution: '&copy; OpenStreetMap contributors'
      }).addTo(map);
      L.marker([lat, lng]).addTo(map).bindPopup(mapEl.dataset.name || 'PG location').openPopup();
      // Nearby points are retrieved from OpenStreetMap data; if the public service is unavailable,
      // the Google Maps category search shortcuts below remain available.
      var nearbyStatus = document.getElementById('nearbyStatus');
      var overpass = '[out:json][timeout:12];(node[\"amenity\"~\"^(university|college|hospital)\"](around:2500,' + lat + ',' + lng + ');way[\"amenity\"~\"^(university|college|hospital)\"](around:2500,' + lat + ',' + lng + ');node[\"highway\"=\"bus_stop\"](around:2500,' + lat + ',' + lng + ');node[\"railway\"=\"station\"](around:2500,' + lat + ',' + lng + ');node[\"public_transport\"=\"platform\"](around:2500,' + lat + ',' + lng + '););out center tags;';
      fetch('https://overpass-api.de/api/interpreter?data=' + encodeURIComponent(overpass), { headers: { 'Accept': 'application/json' } })
        .then(function (response) { if (!response.ok) throw new Error('Nearby map service unavailable'); return response.json(); })
        .then(function (data) {
          var count = 0;
          (data.elements || []).forEach(function (place) {
            var tags = place.tags || {}, pointLat = place.lat || (place.center && place.center.lat), pointLng = place.lon || (place.center && place.center.lon);
            if (!Number.isFinite(pointLat) || !Number.isFinite(pointLng)) return;
            var name = tags.name || tags.amenity || tags.highway || tags.railway || 'Nearby place';
            var category = tags.amenity === 'hospital' ? 'Hospital' : (tags.amenity === 'college' || tags.amenity === 'university' ? 'College' : (tags.highway === 'bus_stop' ? 'Bus stop' : 'Transit stop'));
            var popup = document.createElement('div'), title = document.createElement('strong'), kind = document.createElement('div');
            title.textContent = name; kind.textContent = category; popup.appendChild(title); popup.appendChild(kind);
            L.circleMarker([pointLat, pointLng], { radius: 6, color: '#2476C5', fillColor: '#EAF3FC', fillOpacity: .95, weight: 2 }).addTo(map).bindPopup(popup);
            count++;
          });
          if (nearbyStatus) nearbyStatus.textContent = count ? count + ' nearby places found within approximately 2.5 km. OpenStreetMap data may be incomplete.' : 'No nearby places were returned by OpenStreetMap for this area.';
        }).catch(function () { if (nearbyStatus) nearbyStatus.textContent = 'Nearby map data is temporarily unavailable. Use the category search links below.'; });
      var locate = document.getElementById('propertyLocate');
      var msg = document.getElementById('propertyMapMsg');
      if (locate) locate.addEventListener('click', function () {
        if (!navigator.geolocation) { msg.textContent = 'Location is not supported by this browser.'; return; }
        msg.textContent = 'Finding your location…';
        navigator.geolocation.getCurrentPosition(function (position) {
          var userPoint = [position.coords.latitude, position.coords.longitude];
          L.circleMarker(userPoint, { radius: 8, color: '#2476C5', fillColor: '#2476C5', fillOpacity: .85 }).addTo(map).bindPopup('Your location');
          map.fitBounds([[lat, lng], userPoint], { padding: [35, 35] });
          var directions = document.getElementById('directionsLink');
          directions.href = 'https://www.google.com/maps/dir/?api=1&origin=' + encodeURIComponent(userPoint.join(',')) + '&destination=' + encodeURIComponent(lat + ',' + lng) + '&travelmode=driving';
          var r = 6371, rad = Math.PI / 180;
          var dLat = (lat - userPoint[0]) * rad, dLng = (lng - userPoint[1]) * rad;
          var a = Math.sin(dLat / 2) ** 2 + Math.cos(userPoint[0] * rad) * Math.cos(lat * rad) * Math.sin(dLng / 2) ** 2;
          var km = 2 * r * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
          msg.textContent = 'Approximately ' + km.toFixed(1) + ' km away (straight-line distance).';
        }, function () { msg.textContent = 'Location unavailable. You can still open directions to the PG.'; }, { enableHighAccuracy: true, timeout: 10000 });
      });
    } else { mapEl.textContent = 'A verified map location has not been provided for this PG.'; }
  }
  var main = document.querySelector('[data-gallery-main]');
  document.querySelectorAll('[data-photo-src]').forEach(function (button) {
    button.addEventListener('click', function () { if (main) main.src = button.dataset.photoSrc; });
  });
  var dialog = document.getElementById('photoDialog');
  var open = document.getElementById('viewAllPhotos'), close = document.getElementById('closePhotos');
  if (open && dialog) open.addEventListener('click', function () { if (dialog.showModal) dialog.showModal(); });
  if (close && dialog) close.addEventListener('click', function () { dialog.close(); });
})();
