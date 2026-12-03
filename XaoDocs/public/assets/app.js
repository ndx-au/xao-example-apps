(function () {
  var toggleBtn = document.getElementById('toggle-all-modules');
  if (toggleBtn) {
    toggleBtn.addEventListener('click', function () {
      var modules = document.querySelectorAll('details.console-module');
      var expanded = toggleBtn.getAttribute('data-expanded') === 'true';
      var next = !expanded;
      modules.forEach(function (el) {
        if (next) {
          el.setAttribute('open', 'open');
        } else {
          el.removeAttribute('open');
        }
      });
      toggleBtn.setAttribute('data-expanded', next ? 'true' : 'false');
      toggleBtn.textContent = next ? 'Collapse all modules' : 'Expand all modules';
    });
  }
})();
