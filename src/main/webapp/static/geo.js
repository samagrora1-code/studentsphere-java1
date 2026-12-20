(function (root) {
  function km(a, b, c, d) {
    var r = Math.PI / 180;
    var h = Math.pow(Math.sin((c - a) * r / 2), 2) + Math.cos(a * r) * Math.cos(c * r) * Math.pow(Math.sin((d - b) * r / 2), 2);
    return 12742 * Math.asin(Math.sqrt(h));
  }
  function classify(tags) {
    if (!tags) return null;
    if (tags.amenity === 'college' || tags.amenity === 'university') return 'colleges';
    if (tags.highway === 'bus_stop') return 'bus';
    if (tags.railway === 'station' && tags.station === 'subway') return 'metro';
    if (tags.amenity === 'hospital') return 'hospitals';
    return null;
  }
  // Groups OpenStreetMap elements by type, nearest first, one entry per name.
  function group(elements, lat, lng, limit) {
    var out = { colleges: [], bus: [], metro: [], hospitals: [] };
    elements.forEach(function (e) {
      var kind = classify(e.tags), name = e.tags && e.tags.name;
      var la = e.lat != null ? e.lat : (e.center && e.center.lat);
      var lo = e.lon != null ? e.lon : (e.center && e.center.lon);
      if (!kind || !name || la == null || lo == null) return;
      out[kind].push({ name: name, lat: la, lng: lo, km: km(lat, lng, la, lo) });
    });
    Object.keys(out).forEach(function (k) {
      out[k].sort(function (x, y) { return x.km - y.km; });
      var seen = {};
      out[k] = out[k].filter(function (p) { var key = p.name.toLowerCase(); if (seen[key]) return false; seen[key] = 1; return true; }).slice(0, limit);
    });
    return out;
  }
  function query(lat, lng) {
    var at = ',' + lat + ',' + lng + ')';
    return '[out:json][timeout:25];(' +
      'nwr(around:3000' + at + '["amenity"~"^(college|university)$"]["name"];' +
      'nwr(around:1000' + at + '["highway"="bus_stop"]["name"];' +
      'nwr(around:3500' + at + '["railway"="station"]["station"="subway"]["name"];' +
      'nwr(around:3500' + at + '["amenity"="hospital"]["name"];' +
      ');out center tags 200;';
  }
  // Reads the pin from a full Google Maps link (short links such as maps.app.goo.gl carry no coordinates).
  function parseMapsLink(url) {
    var text;
    try { text = decodeURIComponent(url); } catch (e) { text = url; }
    var n = '(-?\\d+(?:\\.\\d+)?)';
    var patterns = [new RegExp('!3d' + n + '!4d' + n), new RegExp('@' + n + ',' + n),
                    new RegExp('[?&](?:q|ll|query|destination|center)=' + n + ',' + n)];
    for (var i = 0; i < patterns.length; i++) {
      var m = patterns[i].exec(text);
      if (m) {
        var la = parseFloat(m[1]), lo = parseFloat(m[2]);
        if (Math.abs(la) <= 90 && Math.abs(lo) <= 180) return { lat: la, lng: lo };
      }
    }
    return null;
  }
  var api = { km: km, classify: classify, group: group, query: query, parseMapsLink: parseMapsLink };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Geo = api;
})(typeof window !== 'undefined' ? window : this);
