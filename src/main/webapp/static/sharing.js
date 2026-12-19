(function () {
  document.querySelectorAll('input[name=sharing]').forEach(function (cb) {
    var box = document.getElementById('room-' + cb.value);
    function sync() { box.hidden = !cb.checked; box.disabled = !cb.checked; }
    cb.addEventListener('change', sync);
    sync();
  });
})();
