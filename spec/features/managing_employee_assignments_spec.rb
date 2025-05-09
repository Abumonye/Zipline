require "rails_helper"

describe "Managing Employee Assignments" do
  let!(:role) { create(:role, name: "Architect", hourly_rate: 75)}
  let!(:employee1) { create(:user, access: "employee") }
  let!(:employee2) { create(:user, access: "employee", roles_id: role.id, available_hours: 40) }
  let!(:employee3) { create(:user, access: "employee", available_hours: 0) }
  let!(:employee4) { create(:user, access: "employee") }
  let!(:manager) { create(:user, access: "manager") }
  let!(:client) { create(:client, name: "client") }
  let!(:project) { create(:ziipline_project, project_name: "Project", manager: manager, client: client, project_status: "planned")}
  let!(:employee_in_project) {  create(:employee_in_project, user: employee2, ziipline_project: project, assignment_hours: 13) }
  let!(:employee_in_project2) {  create(:employee_in_project, user: employee4, ziipline_project: project, assignment_hours: 10, end_date: (Date.today - 5)) }
  let!(:placeholder_in_project) {  create(:placeholder_in_project, role: role, ziipline_project: project, assignment_hours: 10) }

  context "As an employee" do

    before { login_as employee1}

    specify "I can see the employees assigned to a project" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      expect(page).to have_content employee2.email
    end

    specify "I can't assign an employee" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      expect(page).to_not have_button "Assign Employee"
    end

    specify "I can't edit an employee" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      expect(page).to_not have_button "Edit"
    end

    specify "I can't remove an employee" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      expect(page).to_not have_button "Remove"
    end

  end

  context "As a manager" do

    before { login_as manager}

    specify "I can assign an employee with no end date" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      select employee1.id, from: "Select Employee"
      fill_in 'Assignment Hours', with: 15
      fill_in "Assignment Level (Small Text Summary)", with: "Part Time"
      choose 'no_end'
      click_on "Save"

      expect(page).to have_content "Employee was successfully assigned."
      expect(page).to have_content employee1.email
    end

    specify "I can assign an employee with an end date" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      select employee1.id, from: "Select Employee"
      fill_in 'Assignment Hours', with: 15
      fill_in "Assignment Level (Small Text Summary)", with: "Part Time"
      choose(option: "set_end")
      click_on "Save"

      expect(page).to have_content "Employee was successfully assigned."
      expect(page).to have_content employee1.email
      expect(page).to have_content Date.today
    end

    specify "I cannot assign an already assigned employee to the same project" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      # Checks the assigned employee isn't listed as an option
      expect(page).to_not have_content employee2.first_name
    end

    specify "I cannot assign an employee without assignment hours or assignment level" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      select employee1.id, from: "Select Employee"
      choose 'no_end'
      click_on "Save"

      expect(page).to have_content "Failure - Form incomplete."
      expect(page).to_not have_content employee1.email
    end

    specify "I can see an employee removed after end date" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      # Checks if the flash message for date removal has been shown
      flash_message = "Removed " + employee4.first_name + " " + employee4.last_name + " because their end date has passed"
      expect(page).to have_content flash_message
      expect(page).to_not have_content employee4.email
    end

    specify "I cannot assign an employee with no availability" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      # Checks the unavailable employee isn't an option
      expect(page).to_not have_content employee3.first_name
    end

    specify "I can edit an employee assignment" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#employee_in_project_#{employee_in_project.id}") { click_on 'Edit' }

      fill_in 'Assignment Hours', with: 16
      click_on "Save"

      expect(page).to have_content "Employee was successfully edited and placeholder changed accordingly."
      within(:css, "#employee_in_project_#{employee_in_project.id}") { expect(page).to have_content "16"}
    end

    specify "I can remove an employee assignment" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#employee_in_project_#{employee_in_project.id}") { click_on 'Unassign' }

      expect(page).to have_content "Employee unassigned from project."
      expect(page).to_not have_content employee2.first_name
    end

    specify "I can see the changed role availability on the role index" do
      visit "/roles"
      # Checks the current available hours for role is displayed
      within(:css, "#role_#{role.id}") { expect(page).to have_content "7" }
    end

    specify "I cannot assign an employee for more than their availability" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Employee"

      select employee1.id, from: "Select Employee"
      fill_in 'Assignment Hours', with: 45
      fill_in "Assignment Level (Small Text Summary)", with: "Part Time"
      choose 'no_end'
      click_on "Save"

      expect(page).to have_content "Failure - More hours than available were assigned."
      expect(page).to_not have_content employee1.email
    end

    specify "I cannot edit an employee assignment for more than their availability" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#employee_in_project_#{employee_in_project.id}") { click_on 'Edit' }

      fill_in 'Assignment Hours', with: 50
      click_on "Save"

      expect(page).to have_content "Failure - More hours assigned than available."
      # Checks the original hours is preserved
      within(:css, "#employee_in_project_#{employee_in_project.id}") { expect(page).to have_content "13"}
    end

    specify "I can see the updated placeholder when an assignment of same role is created/edited (placeholder hours > employee hours)" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#employee_in_project_#{employee_in_project.id}") { click_on 'Edit' }

      fill_in 'Assignment Hours', with: 16
      click_on "Save"

      expect(page).to have_content "Employee was successfully edited and placeholder changed accordingly."
      # Correctly displayed new placeholder hours (original_placeholder_hours - employee_hours_change)
      within(:css, "#placeholder_in_project_#{placeholder_in_project.id}") { expect(page).to have_content "7"}
    end

    specify "I can see the updated placeholder when an assignment of same role is created/edited (placeholder hours < employee hours)" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#employee_in_project_#{employee_in_project.id}") { click_on 'Edit' }

      fill_in 'Assignment Hours', with: 25
      click_on "Save"

      # When placeholder hours <= 0, removes the placeholder
      expect(page).to have_content "Employee was successfully edited and placeholder changed accordingly."
      # Checks there isn't a placeholder able to be removed
      expect(page).to_not have_button "Remove"
    end

  end

end