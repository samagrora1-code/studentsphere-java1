(function () {
  var MAX_SIDE = 800, MAX_BYTES = 400000;
  document.querySelectorAll('input[type=file][data-target]').forEach(function (input) {
    var form = input.form, hidden = form.elements[input.dataset.target], prev = form.querySelector('.preview');
    input.addEventListener('change', function () {
      hidden.value = '';
      if (prev) prev.hidden = true;
      var file = input.files[0];
      if (!file) return;
      var url = URL.createObjectURL(file), img = new Image();
      img.onload = function () {
        var scale = Math.min(1, MAX_SIDE / Math.max(img.width, img.height));
        var c = document.createElement('canvas');
        c.width = Math.round(img.width * scale);
        c.height = Math.round(img.height * scale);
        var ctx = c.getContext('2d');
        ctx.fillStyle = '#fff';
        ctx.fillRect(0, 0, c.width, c.height);
        ctx.drawImage(img, 0, 0, c.width, c.height);
        URL.revokeObjectURL(url);
        var q = 0.85, data = c.toDataURL('image/jpeg', q);
        while (data.length * 0.75 > MAX_BYTES && q > 0.3) { q -= 0.1; data = c.toDataURL('image/jpeg', q); }
        if (data.length * 0.75 > MAX_BYTES) { alert('That photo is too large. Try a smaller one.'); input.value = ''; return; }
        hidden.value = data;
        if (prev) { prev.src = data; prev.hidden = false; }
      };
      img.onerror = function () {
        URL.revokeObjectURL(url);
        alert('Could not read that photo. Try a JPG or PNG.');
        input.value = '';
      };
      img.src = url;
    });
  });
})();
