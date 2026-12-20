(function () {
  var MAX_PHOTOS = 4, MAX_BYTES = 250000;

  // Shrinks one photo to a JPEG data URL under MAX_BYTES.
  function shrink(file) {
    return new Promise(function (ok, fail) {
      var url = URL.createObjectURL(file), img = new Image();
      img.onload = function () {
        URL.revokeObjectURL(url);
        var sides = [800, 600, 400];
        for (var s = 0; s < sides.length; s++) {
          var scale = Math.min(1, sides[s] / Math.max(img.width, img.height));
          var c = document.createElement('canvas');
          c.width = Math.max(1, Math.round(img.width * scale));
          c.height = Math.max(1, Math.round(img.height * scale));
          var ctx = c.getContext('2d');
          ctx.fillStyle = '#fff';
          ctx.fillRect(0, 0, c.width, c.height);
          ctx.drawImage(img, 0, 0, c.width, c.height);
          for (var q = 0.85; q >= 0.35; q -= 0.1) {
            var data = c.toDataURL('image/jpeg', q);
            if (data.length * 0.75 <= MAX_BYTES) { ok(data); return; }
          }
        }
        fail('"' + file.name + '" is too large. Try a smaller photo.');
      };
      img.onerror = function () {
        URL.revokeObjectURL(url);
        fail('Could not read "' + file.name + '". Try a JPG or PNG.');
      };
      img.src = url;
    });
  }

  document.querySelectorAll('input[type=file][data-photos]').forEach(function (input) {
    var form = input.form, box = form.querySelector('.previews'), hint = form.querySelector('.hint'), photos = [];

    function render() {
      box.textContent = '';
      form.querySelectorAll('input.photo-data').forEach(function (n) { n.remove(); });
      photos.forEach(function (data, i) {
        var wrap = document.createElement('span');
        wrap.className = 'pv';
        var im = document.createElement('img');
        im.src = data;
        im.alt = 'Photo ' + (i + 1);
        var x = document.createElement('button');
        x.type = 'button';
        x.textContent = '\u00d7';
        x.setAttribute('aria-label', 'Remove photo ' + (i + 1));
        x.onclick = function () { photos.splice(i, 1); render(); };
        wrap.appendChild(im);
        wrap.appendChild(x);
        box.appendChild(wrap);
        var h = document.createElement('input');
        h.type = 'hidden';
        h.name = 'image';
        h.className = 'photo-data';
        h.value = data;
        form.appendChild(h);
      });
      hint.textContent = photos.length + ' of ' + MAX_PHOTOS + ' photos';
      input.disabled = photos.length >= MAX_PHOTOS;
    }

    input.addEventListener('change', function () {
      var room = MAX_PHOTOS - photos.length;
      var files = Array.prototype.slice.call(input.files, 0, room);
      var skipped = input.files.length > files.length;
      input.value = '';
      files.reduce(function (p, f) {
        return p.then(function () {
          return shrink(f).then(function (d) { photos.push(d); }, function (msg) { alert(msg); });
        });
      }, Promise.resolve()).then(function () {
        render();
        if (skipped) alert('You can add up to ' + MAX_PHOTOS + ' photos.');
      });
    });
    render();
  });
})();
