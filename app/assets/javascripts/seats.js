// app/javascript/seats.js

(function() {
  var initSeats = function() {
    console.log("Seats JS fired!");
    var container = document.querySelector(".car-detail-container");
    if (!container) return;

    var checkboxes = document.querySelectorAll(".seat-check");
    var badge = document.querySelector(".car-type-badge");
    var carTypeName = (badge && badge.textContent) ? badge.textContent.trim() : "指定席";
    var maxLimit = (carTypeName === "ファビュラスルーム") ? 1 : 6;

    checkboxes.forEach(function(checkbox) {
      checkbox.addEventListener("change", function() {
        var checkedCount = document.querySelectorAll(".seat-check:checked").length;

        // 制限チェック
        if (checkedCount > maxLimit) {
          checkbox.checked = false;
          alert(carTypeName + "は最大" + maxLimit + "席までしか選択できません。");
          return;
        }

        var currentChecked = document.querySelectorAll(".seat-check:checked").length;
        
        // 他の空席をグレーアウトさせる制御
        checkboxes.forEach(function(cb) {
          // 誰かが予約済みの席(js-reserved-input)は、JSでは一切触らない
          if (cb.classList.contains('js-reserved-input')) return;

          // 上限に達していて、かつ自分が選択されていなければ無効化（グレーアウト）
          if (!cb.checked) {
            cb.disabled = (currentChecked >= maxLimit);
          }
        });
      });
    });
  };

  document.addEventListener("DOMContentLoaded", initSeats);
  document.addEventListener("turbo:load", initSeats);
  document.addEventListener("turbolinks:load", initSeats);
})();