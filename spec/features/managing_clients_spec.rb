require "rails_helper"

describe "Managing clients" do
  let!(:employee) { create(:user, access: "employee") }
  let!(:manager) { create(:user, access: "manager") }
  let!(:client1) { create(:client, name: "client1", description: "description1") }
  let!(:client2) { create(:client, name: "client2") }
  let!(:client3) { create(:client, name: "client3", active: false) }

  
  let!(:project) { create(:ziipline_project, project_name: "Project1", manager: manager, client: client1, project_status: "planned")}
  let!(:employee_in_project) {  create(:employee_in_project, user: employee, ziipline_project: project) }


  context "As an employee" do

    before { login_as employee}

    specify "I can view a list of all active clients with project numbers" do
      visit "/clients"

      expect(page).to have_content 'client1'
      expect(page).to have_content 'client2'
      within(:css, "#client_#{client1.id}") { expect(page).to have_content "1" }
    end

    specify "I can filter the client list by clients with which I have current projects" do
      visit "/clients"
      click_on "View My Current Clients"

      expect(page).to have_content 'client1'
      expect(page).to_not have_content 'client2'
    end

    specify "I cannot see hidden clients" do
      visit "/clients"

      expect(page).to_not have_content 'client3'
    end

    specify "I can view a client's details" do
      visit "/clients"
      within(:css, "#client_#{client1.id}") { click_on 'Details' }

      expect(page).to have_content 'client1'
      expect(page).to have_content 'description1'
    end

    specify "I cannot edit a client" do
      visit "/clients"

      within(:css, "#client_#{client1.id}") { expect(page).to_not have_button "Edit" }
    end

    specify "I cannot hide a client" do
      visit "/clients"

      within(:css, "#client_#{client1.id}") { expect(page).to_not have_button "Hide" }
    end

    specify "I cannot create a client" do
      visit "/clients"

      expect(page).to_not have_button "New Client"
    end

    specify "I can view a client's project details" do
      visit "/clients"
      within(:css, "#client_#{client1.id}") { click_on 'Details' }
      # Clicks "Show" button for project listed on page
      click_on "Show"

      # Checks project details are shown
      expect(page).to have_content 'Project1'
      expect(page).to have_content 'client1'
      expect(page).to have_content 'planned'
    end

    specify "I can go back to the client list from the details page" do
      visit "/clients"
      within(:css, "#client_#{client1.id}") { click_on 'Details' }
      click_on "Back to Client List"

      expect(page).to have_content 'client1'
      expect(page).to have_content 'client2'
    end

  end

  context "As a manager" do

    before { login_as manager}

    specify "I can see all clients including hidden ones and project numbers" do
      visit "/clients"

      expect(page).to have_content 'client1'
      expect(page).to have_content 'client2'
      expect(page).to have_content 'client3'
      within(:css, "#client_#{client1.id}") { expect(page).to have_content "1" }
    end

    specify "I can filter the client list by clients with which I have current projects" do
      visit "/clients"
      click_on "View My Current Clients"
      
      expect(page).to have_content 'client1'
      expect(page).to_not have_content 'client2'
      expect(page).to_not have_content 'client3'
    end

    specify "I can create client" do
      visit "/clients"
      click_on "New Client"

      fill_in "Name", with: "client4"
      click_on "Save"

      expect(page).to have_content "Client was successfully created."
      
      click_on "Back to Client List"

      expect(page).to have_content "client4"
    end

    specify "I can't create a client without a name" do
      visit "/clients"
      click_on "New Client"
      click_on "Save"

      expect(page).to have_content "Name can't be blank"
    end

    specify "I can edit client" do
      visit "/clients"
      within(:css, "#client_#{client2.id}") { click_on 'Edit' }

      fill_in "Name", with: "client5"
      click_on "Save"

      expect(page).to have_content "Client was successfully updated."
      
      click_on "Back to Client List"

      expect(page).to have_content "client5"
    end

    specify "I can hide a client" do
      visit "/clients"
      within(:css, "#client_#{client2.id}") { click_on 'Hide' }
      
      expect(page).to have_content "Client has been hidden."
    end

    specify "I can un-hide a client" do
      visit "/clients"
      click_on 'Bring Back'
      
      expect(page).to have_content "Client has been brought back."
    end

    specify "I can create a project from a client's details page" do
      visit "/clients"
      within(:css, "#client_#{client1.id}") { click_on 'Details' }
      click_on "New Project"

      fill_in "Project name", with: "New Project"
      fill_in "Budget Available (£)", with: 1000
      fill_in "Budget Used (£)", with: 500
      click_button "Save"

      expect(page).to have_content("Ziipline project was successfully created")
    end
  end
end