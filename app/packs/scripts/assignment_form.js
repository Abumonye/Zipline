document.addEventListener("DOMContentLoaded", () => {
  const NO_END_RADIO = document.getElementById("no_end");
  const SET_END_RADIO = document.getElementById("set_end");
  const NO_END_FIELDS = document.getElementById("no_end_fields");
  const SET_END_FIELDS = document.getElementById("set_end_fields");
  
  function checkRadio(){
      if (NO_END_RADIO == null){

      }
      else if (NO_END_RADIO.checked){

        NO_END_FIELDS.style.display = "block";
        SET_END_FIELDS.style.display = "none";

      } else if (SET_END_RADIO.checked) {
        NO_END_FIELDS.style.display = "none";
        SET_END_FIELDS.style.display = "block";
      }
  }

  checkRadio();
  
  if (NO_END_RADIO != null){
    NO_END_RADIO.addEventListener("change", checkRadio);
    SET_END_RADIO.addEventListener("change", checkRadio);
  }
});