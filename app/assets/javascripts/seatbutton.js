document.addEventListener('DOMContentLoaded', () => {
  const checkboxes = document.querySelectorAll('.seat-check:not([disabled])');
  const submitBtn = document.getElementById('submit-btn');

  const updateButtonState = () => {
    
    const isAnyChecked = Array.from(checkboxes).some(cb => cb.checked);

    submitBtn.disabled = !isAnyChecked;
    
    if (isAnyChecked) {
      submitBtn.classList.remove('is-disabled');
    } else {
      submitBtn.classList.add('is-disabled');
    }
  };

  checkboxes.forEach(cb => {
    cb.addEventListener('change', updateButtonState);
  });
});