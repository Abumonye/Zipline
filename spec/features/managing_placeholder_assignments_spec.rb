require "rails_helper"

describe "Managing Placeholder Assignments" do
  let!(:employee) { create(:user, access: "employee") }
  let!(:manager) { create(:user, access: "manager") }
  let!(:client) { create(:client, name: "client") }
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 75)}
  let!(:role2) { create(:role, name: "Developer", hourly_rate: 50)}
  let!(:project) { create(:ziipline_project, project_name: "Project", manager: manager, client: client, project_status: "planned")}
  let!(:placeholder_in_project) {  create(:placeholder_in_project, role: role1, ziipline_project: project, assignment_hours: 10) }

  context "As an employee" do

    before { login_as employee}

    specify "I can see the placeholders assigned to a project" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 

      expect(page).to have_content 'Architect'
    end

    specify "I can't assign a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      expect(page).to_not have_button "Assign Placeholder"
    end

    specify "I can't edit a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      expect(page).to_not have_button "Edit"
    end

    specify "I can't remove a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      expect(page).to_not have_button "Remove"
    end

  end

  context "As a manager" do

    before { login_as manager}

    specify "I can assign a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Placeholder"

      select "Developer", from: "Select Role For Placeholder"
      fill_in 'Assignment Hours', with: 15
      click_on "Save"

      expect(page).to have_content "Placeholder was successfully assigned."
      expect(page).to have_content "Developer"
    end

    specify "I can't assign a placeholder without assignment hours" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Placeholder"

      select "Developer", from: "Select Role For Placeholder"
      click_on "Save"

      expect(page).to have_content "Failure - Invalid hours assigned."
    end

    specify "I cannot assign a second placeholder of the same role to 1 project" do
      visit "/ziipline_projects"
      click_on "Employee Assignments" 
      click_on "Assign Placeholder"

      # Checks the drop down list for choices doesn't contain "Architect"
      expect(page).to_not have_content "Architect"
    end

    specify "I can edit a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#placeholder_in_project_#{placeholder_in_project.id}") { click_on 'Edit' }

      fill_in 'Assignment Hours', with: 20
      click_on "Save"

      expect(page).to have_content "Placeholder was successfully edited."
      within(:css, "#placeholder_in_project_#{placeholder_in_project.id}") { expect(page).to have_content "20"}
    end

    specify "I can remove a placeholder" do
      visit "/ziipline_projects"
      click_on "Employee Assignments"
      within(:css, "#placeholder_in_project_#{placeholder_in_project.id}") { click_on 'Remove' }

      expect(page).to have_content "Placeholder unassigned from project."
      expect(page).to_not have_content "Architect"
    end

    specify "An assigned placeholder is shown on the role index" do
      visit "/roles"
      
      # Checks the amount of placeholder assigned hours is shown
      within(:css, "#role_#{role1.id}") { expect(page).to have_content "10" }
    end

  end

end