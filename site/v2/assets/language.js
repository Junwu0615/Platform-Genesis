const languageLinks = document.querySelectorAll('.languages a');
const header = document.querySelector('.site-header');

function adjustHeaderOffset() {
  document.documentElement.style.setProperty('--header-height', `${header.offsetHeight}px`);
}

function revealAnchor() {
  const target = document.getElementById(location.hash.slice(1));
  for (const link of languageLinks) {
    link.hash = target ? location.hash : '';
  }

  if (target?.matches('details[data-evidence-note]')) {
    target.open = true;
    requestAnimationFrame(() => target.scrollIntoView());
  }
}

adjustHeaderOffset();
new ResizeObserver(adjustHeaderOffset).observe(header);
revealAnchor();
window.addEventListener('hashchange', revealAnchor);

// A second click on the current fragment does not emit hashchange.
document.addEventListener('click', event => {
  const link = event.target.closest('a[href^="#"]');
  if (link && link.hash === location.hash) {
    revealAnchor();
  }
});
