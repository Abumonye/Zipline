<<<<<<< app/packs/entrypoints/application.js
import "jquery";
import "cocoon-js";
import "chartkick/chart.js"

import "../scripts/employee_fields"; // 👈 This is CORRECT in your case

import Rails from "@rails/ujs";
Rails.start();

window.$ = $
window.jQuery = $
