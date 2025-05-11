require "rails_helper"

describe "Managing roles" do
  let!(:manager) { create(:user, access: "manager") }
  let!(:admin) { create(:user, access: "admin") }
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 75)}
  let!(:role2) { create(:role, name: "Developer", hourly_rate: 50)}
  let!(:employee) { create(:user, access: "employee", role: role1) }
  let!(:client) { create(:client, name: "client") }
  let!(:project) { create(:ziipline_project, project_name: "Project", manager: manager, client: client, project_status: "planned")}
  let!(:employee_in_project) {  create(:employee_in_project, user: employee, ziipline_project: project, assignment_hours: 15) }

  context "As a manager" do

    before { login_as manager}

    specify "I can view a list of roles, including name, hourly rate and employment metrics" do
      visit "/roles"

      expect(page).to have_content 'Architect'
      expect(page).to have_content 'Developer'
      # Checks hourly rate is visible
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "£75.0" }
      # Checks No of Employees is visible
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "1" }
      # Checks Total Employee Hours is visible
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "20" }
      # Checks Available Employee Hours is visible
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "5" }
      # Checks Assigned Placeholder Hours is visible
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "0" }
    end

    specify "I can edit a role" do
      visit "/roles"
      within(:css, "#role_#{role1.id}") { click_on "Edit" }

      fill_in "Hourly Rate (£)", with: 10
      click_on "Save"

      expect(page).to have_content "Role was successfully updated."

      click_on "Back"

      within(:css, "#role_#{role1.id}") { expect(page).to have_content "£10" }
    end

    specify "I can't create a new role" do
      visit "/roles"

      expect(page).to_not have_button "New Role"
    end

  end

  context "As an admin" do

    before { login_as admin}
    
    specify "I can create a role" do
      visit "/roles"
      click_on "New Role"

      fill_in "Name", with: "RoleExample"
      fill_in "Hourly Rate (£)", with: 20
      click_on "Save"

      expect(page).to have_content "Role was successfully created."
      
      click_on "Back"

      expect(page).to have_content "RoleExample"
    end

    specify "I can't create a role without name and/or hourly rate" do
      visit "/roles"
      click_on "New Role"
      click_on "Save"

      expect(page).to have_content "Name can't be blank"
      expect(page).to have_content "Hourly rate can't be blank and Hourly rate is not a number"
    end

  end
end