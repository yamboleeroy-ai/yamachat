(() => {
  document.addEventListener('click', event => {
    const button = event.target.closest('[data-account="profile-modal"]');
    if (!button) return;
    const dialog = document.querySelector('#account-dialog');
    const profile = window.YamaAccountUI?.profilePage?.();
    if (!dialog || !profile) return;
    dialog.classList.remove('account-menu-dialog');
    dialog.classList.add('account-profile-dialog');
    dialog.innerHTML = '<button class="close" data-account="close" aria-label="Zavřít">×</button>' + profile;
    dialog.showModal();
  });
  document.querySelector('#account-dialog')?.addEventListener('close', event => {
    event.currentTarget.classList.remove('account-profile-dialog');
  });
})();
