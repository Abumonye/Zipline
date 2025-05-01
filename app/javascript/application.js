import $ from 'jquery'
import 'cocoon-js'

// Make jQuery available globally for Cocoon
window.$ = $
window.jQuery = $

document.addEventListener("DOMContentLoaded", () => {
    console.log("DOM loaded successfully");

    $(document).on('click', '.remove_fields', function(e) {
        e.preventDefault();
        console.log('Remove button clicked!');
    });
});

document.addEventListener("DOMContentLoaded", () => {
    console.log("DOM loaded successfully");

    // Log if add link is clicked
    $(document).on('click', '.add_fields', function(e) {
        console.log("➕ Add Employee button clicked!");
    });

    // Already here: log if remove clicked
    $(document).on('click', '.remove_fields', function(e) {
        console.log("❌ Remove Employee button clicked!");
    });
});