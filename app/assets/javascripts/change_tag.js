const initPasswordToggle = () => {
  const passwordField = document.getElementById('password-field');
  const passwordToggle = document.getElementById('password-toggle');

  if (passwordToggle && passwordField) {
    passwordToggle.addEventListener('change', function() {
      passwordField.type = this.checked ? 'text' : 'password';
    });
  }
};

document.addEventListener('turbo:load', initPasswordToggle);
document.addEventListener('DOMContentLoaded', initPasswordToggle);