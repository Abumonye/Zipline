// app/packs/scripts/employee_fields.js
document.addEventListener("DOMContentLoaded", () => {
    const container = document.querySelector("#employee-fields")
    const addButton = document.querySelector("#add-employee-button")

    if (!addButton || !container) return

    let index = Date.now()

    addButton.addEventListener("click", (e) => {
        e.preventDefault()

        const newFieldHTML = `
        <div class="nested-fields border rounded p-3 mb-3 bg-light">
          <label for="ziipline_project_employee_in_projects_attributes_${index}_employee_name">Employee Name</label>
          <input type="text" name="ziipline_project[employee_in_projects_attributes][${index}][employee_name]" id="ziipline_project_employee_in_projects_attributes_${index}_employee_name" class="mb-2 form-control">
  
          <label for="ziipline_project_employee_in_projects_attributes_${index}_assignment_level">Assignment Level</label>
          <select name="ziipline_project[employee_in_projects_attributes][${index}][assignment_level]" id="ziipline_project_employee_in_projects_attributes_${index}_assignment_level" class="mb-2 form-control">
            <option value="">Select Assignment Level</option>
            <option value="Full-time">Full-time</option>
            <option value="Part-time">Part-time</option>
          </select>
  
          <label for="ziipline_project_employee_in_projects_attributes_${index}_role_on_project">Project Role</label>
          <input type="text" name="ziipline_project[employee_in_projects_attributes][${index}][role_on_project]" id="ziipline_project_employee_in_projects_attributes_${index}_role_on_project" class="mb-2 form-control">
  
          <input type="hidden" name="ziipline_project[employee_in_projects_attributes][${index}][_destroy]" value="false" />
          <a href="#" class="btn btn-sm btn-danger remove-employee">❌ Remove</a>
        </div>
      `

        container.insertAdjacentHTML("beforeend", newFieldHTML)
        index++
    })

    container.addEventListener("click", (e) => {
        if (e.target.classList.contains("remove-employee")) {
            e.preventDefault()
            e.target.closest(".nested-fields").remove()
        }
    })
})