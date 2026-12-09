const languageLinks = document.querySelectorAll('.languages a');

function updateLanguageLinks() {
  const section = document.getElementById(location.hash.slice(1));
  for (const link of languageLinks) {
    link.hash = section ? location.hash : '';
  }
}

updateLanguageLinks();
window.addEventListener('hashchange', updateLanguageLinks);
