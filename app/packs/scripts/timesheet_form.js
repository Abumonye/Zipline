document.addEventListener("DOMContentLoaded", () => {
    const TASK_RADIO = document.getElementById("task");
    const PROJECT_RADIO = document.getElementById("project");
    const TASK_FIELDS = document.getElementById("task-fields");
    const PROJECT_FIELDS = document.getElementById("project-fields");
    
    function checkRadio(){
        if (TASK_RADIO.checked){

            TASK_FIELDS.style.display = "block";
            PROJECT_FIELDS.style.display = "none";

        } else if (PROJECT_RADIO.checked) {
            TASK_FIELDS.style.display = "none";
            PROJECT_FIELDS.style.display = "block";
        }
    }

    checkRadio();

    TASK_RADIO.addEventListener("change", checkRadio);
    PROJECT_RADIO.addEventListener("change", checkRadio);
});