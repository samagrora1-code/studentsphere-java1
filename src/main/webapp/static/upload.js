(function () {
  var MAX_BYTES = 250000;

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

  // Each .photo-field has its own file input, previews and hidden inputs named data-name (max data-max photos).
  document.querySelectorAll('.photo-field').forEach(function (field) {
    var name = field.dataset.name, total = Number(field.dataset.max) || 4;
    var input = field.querySelector('input[type=file]'), box = field.querySelector('.previews'), hint = field.querySelector('.hint');
    var photos = [];
    // Photos already saved (edit forms) use up part of the allowance unless they are ticked for removal.
    function cap() { return total - field.querySelectorAll('.existing input[type=checkbox]:not(:checked)').length; }

    function render() {
      box.textContent = '';
      field.querySelectorAll('input.photo-data').forEach(function (n) { n.remove(); });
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
        h.name = name;
        h.className = 'photo-data';
        h.value = data;
        field.appendChild(h);
      });
      hint.textContent = photos.length + ' new photo(s), room for ' + Math.max(0, cap()) + ' in total';
      input.disabled = photos.length >= cap();
    }

    input.addEventListener('change', function () {
      var files = Array.prototype.slice.call(input.files, 0, Math.max(0, cap() - photos.length));
      var skipped = input.files.length > files.length;
      input.value = '';
      files.reduce(function (p, f) {
        return p.then(function () {
          return shrink(f).then(function (d) { photos.push(d); }, function (msg) { alert(msg); });
        });
      }, Promise.resolve()).then(function () {
        render();
        if (skipped) alert('You can add up to ' + total + ' photos here. Tick Remove on saved photos to free space.');
      });
    });
    field.querySelectorAll('.existing input[type=checkbox]').forEach(function (cb) { cb.addEventListener('change', render); });
    render();
  });
})();
