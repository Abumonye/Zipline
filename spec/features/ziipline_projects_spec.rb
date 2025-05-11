require 'rails_helper'

RSpec.feature "ZiiplineProjects", type: :feature do
  let!(:user) { create(:user, access: "manager") }

  before do
    login_as(user, scope: :user) 
  end

  scenario "User views the list of projects" do
    create(:ziipline_project, project_name: "Test Project A")
    create(:ziipline_project, project_name: "Test Project B")

    visit ziipline_projects_path

    expect(page).to have_content("Listing All Projects").or have_content("Listing My Current Projects")
    expect(page).to have_content("Test Project A")
    expect(page).to have_content("Test Project B")
  end

  scenario "User creates a new project" do
    visit new_ziipline_project_path

    fill_in "Project name", with: "New Project"
    fill_in "Budget Available (£)", with: 1000
    fill_in "Budget Used (£)", with: 500
    click_button "Save"

    expect(page).to have_content("Project was successfully created").or have_content("New Project")
    expect(page).to have_content("New Project")
  end

  scenario "User views a project" do
    project = create(:ziipline_project, project_name: "Visible Project")

    visit ziipline_project_path(project)

    expect(page).to have_content("Visible Project")
    expect(page).to have_content("Budget Total (£)")
  end

  scenario "User edits a project" do
    project = create(:ziipline_project, project_name: "Old Name")

    visit edit_ziipline_project_path(project)
    fill_in "Project name", with: "Updated Name"
    click_button "Save"

    expect(page).to have_content("Project was successfully updated").or have_content("Updated Name")
    expect(page).to have_content("Updated Name")
  end

  scenario 'User hides a project' do
    project = create(:ziipline_project, project_name: 'Temp Project')
  
    visit ziipline_projects_path
    expect(page).to have_content('Temp Project')
  
    click_link('Hide', match: :first)
  
    expect(page).to have_content('Hidden Projects')
  end  

  scenario "User views a project" do
    project = create(:ziipline_project, project_name: "Project X")
    visit ziipline_projects_path
  
    expect(page).to have_link("Show")
    click_link "Show", match: :first
  
    expect(page).to have_content("Project X")
  end
  
  scenario "User sees validation errors when form is incomplete" do
    visit new_ziipline_project_path
    click_button "Save"
    expect(page).to have_content("There were some errors")
    expect(page).to have_content("Project name can't be blank")
  end

  scenario "User sees budget used percentage on project list" do
    project = create(:ziipline_project, budget_available: 1000, budget_used: 250)
  
    visit ziipline_projects_path
  
    expect(page).to have_content("25.0%")
  end

  scenario "User cancels creating a project" do
    visit new_ziipline_project_path
    click_link "Back To Project List"
    expect(current_path).to eq(ziipline_projects_path)
  end

  scenario "User filters to view only their current projects" do
    visit ziipline_projects_path
    click_link "View My Current Projects"
    expect(page).to have_content("Listing My Current Projects")
  end
  
end
