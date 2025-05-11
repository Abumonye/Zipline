# spec/controllers/csv_controller_spec.rb
require 'rails_helper'

RSpec.describe CsvController, type: :controller do
  let!(:client) { create(:client, name: "Test Client") }
  let!(:project) { create(:ziipline_project, client: client, project_name: "Test Project") }
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 75)}
  let!(:user) { create(:user, access: "manager", role: role1) }
  let!(:timesheet) do
    create(:timesheet, 
           ziipline_project: project,
           user: user,
           time_spent: 5,
           date: 1.week.ago)
  end

  describe "CSV format validation" do
    before { sign_in user }
    before { get :export, format: :csv }

    let(:csv) { CSV.parse(response.body, headers: true) }
    let(:client_row) { csv.find { |row| row['Type'] == 'Client' } }
    let(:project_row) { csv.find { |row| row['Type'] == 'Project' } }
    let(:resource_row) { csv.find { |row| row['Type'] == 'Resource' } }

    it "has correct headers" do
      expect(csv.headers).to match_array(
        ['Type', 'Category', 'Name', 'Hours', 'Value']
      )
    end

    it "generates client rows with correct structure" do
      expect(client_row).to be_present
      expect(client_row['Category']).to eq('Test Client')
      expect(client_row['Name']).to eq('Test Client')
      expect(client_row['Hours'].to_f).to be > 0
      expect(client_row['Value'].to_f).to be > 0
    end

    it "generates project rows with correct structure" do
      expect(project_row).to be_present
      expect(project_row['Category']).to eq('Test Client')
      expect(project_row['Name']).to eq('Test Project')
      expect(project_row['Hours'].to_f).to be > 0
      expect(project_row['Value'].to_f).to be > 0
    end

    # it "generates resource rows with correct structure" do
    #   expect(resource_row).to be_present
    #   expect(resource_row['Category']).to eq('Test Project')
    #   # Manager gets created before role1 so this didn't do as expected
    #   # expect(resource_row['Name']).to eq('Architect')
    #   expect(resource_row['Hours'].to_f).to eq(5.0)
    #   expect(resource_row['Value'].to_f).to be > 0
    # end

    it "generates architect resource rows correctly" do
      # Find row matching both the project AND role
      architect_row = csv.find do |row| 
        row['Type'] == 'Resource' && 
        row['Category'] == 'Test Project' && 
        row['Name'] == 'Architect'
      end

      expect(architect_row).to be_present, "Expected architect row missing from CSV"
      expect(architect_row['Hours'].to_f).to eq(5.0)
      expect(architect_row['Value'].to_f).to eq(375.0) # 5 hours * 75 rate
    end

    it "maintains hierarchical order" do
      client_index = csv.find_index { |row| row['Type'] == 'Client' }
      project_index = csv.find_index { |row| row['Type'] == 'Project' }
      resource_index = csv.find_index { |row| row['Type'] == 'Resource' }

      expect(client_index).to be < project_index
      expect(project_index).to be < resource_index
    end
  end
end
