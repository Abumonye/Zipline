# == Schema Information
#
# Table name: ziipline_projects
#
#  id               :bigint           not null, primary key
#  budget_available :decimal(, )
#  budget_used      :decimal(, )
#  client_name      :string
#  description      :text
#  end_date         :date
#  manager_name     :string
#  project_name     :string
#  project_status   :string
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  client_id        :integer
#  manager_id       :integer
#
require 'rails_helper'

RSpec.describe ZiiplineProject, type: :model do
  let!(:client) { create(:client) }
  let!(:manager) { create(:user) }
  let!(:project) { create(:ziipline_project, client: client, manager: manager) }
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 50) }
  let!(:role2) { create(:role, name: "Person", hourly_rate: 40) }
  let!(:user1) { create(:user, role: role1) }
  let!(:user2) { create(:user, role: role2) }

  describe 'validations' do
    
    it 'is valid with valid attributes' do
      # Tests that a fully valid project is considered valid.
      project = build(:ziipline_project, project_name: "Project X", budget_available: 1000, budget_used: 500)
      expect(project).to be_valid
    end

    it 'is invalid without a project_name' do
      # Tests presence validation on project_name.
      project = build(:ziipline_project, project_name: nil)
      expect(project).not_to be_valid
      expect(project.errors[:project_name]).to include("can't be blank")
    end

    it 'is invalid when budget_available is negative' do
      # Tests numericality: budget_available must be ≥ 0.
      project = build(:ziipline_project, budget_available: -10)
      expect(project).not_to be_valid
      expect(project.errors[:budget_available]).to include("must be greater than or equal to 0")
    end

    it 'is invalid when budget_used is negative' do
      # Tests numericality: budget_used must be ≥ 0.
      project = build(:ziipline_project, budget_used: -5)
      expect(project).not_to be_valid
      expect(project.errors[:budget_used]).to include("must be greater than or equal to 0")
    end

    it 'is valid if budget_available and budget_used are nil' do
      # Tests that budget fields are allowed to be nil.
      project = build(:ziipline_project, budget_available: nil, budget_used: nil)
      expect(project).to be_valid
    end

    it 'is invalid when budget_used exceeds budget_available' do
      # Tests custom validation to prevent overspending.
      project = build(:ziipline_project, budget_available: 100, budget_used: 200)
      expect(project).not_to be_valid
      expect(project.errors[:budget_used]).to include("cannot be greater than budget available")
    end
    it 'is valid when budget_available and budget_used are both 0' do
      project = ZiiplineProject.new(project_name: "Zero Budget", budget_available: 0, budget_used: 0)
      expect(project).to be_valid
    end
  
    it 'is valid with large decimal budget values' do
      project = ZiiplineProject.new(
        project_name: "Big Project",
        budget_available: 1_000_000.99,
        budget_used: 999_999.99
      )
      expect(project).to be_valid
    end
  
    it 'is invalid when project_name is a blank string' do
      project = ZiiplineProject.new(project_name: "")
      expect(project).not_to be_valid
      expect(project.errors[:project_name]).to include("can't be blank")
    end  
  end
  
  describe 'associations' do
    it 'can optionally belong to a client' do
      client = Client.create!(name: "Test Client")
      project = ZiiplineProject.new(project_name: "Project A", client: client)
      expect(project.client).to eq(client)
    end
  
    it 'can optionally belong to a manager (User)' do
      manager = User.create!(first_name: "Jane", last_name: "Doe", email: "jane@example.com", password: "Password1234")
      project = ZiiplineProject.new(project_name: "Project A", manager: manager)
      expect(project.manager).to eq(manager)
    end
  
    it 'has many employee_in_projects that are destroyed when the project is destroyed' do
      project = ZiiplineProject.create!(project_name: "Project A")
      user = User.create!(first_name: "John", last_name: "Smith", email: "john@example.com", password: "Password1234")
      
      project.employee_in_projects.create!(assignment_level: "Full-Time", assignment_hours: 10, user: user)
  
      expect { project.destroy }.to change { EmployeeInProject.count }.by(-1)
    end
  
    it 'accepts nested attributes for employee_in_projects' do
      user = User.create!(first_name: "Nested", last_name: "User", email: "nested@example.com", password: "Password1234")
  
      project = ZiiplineProject.new(
        project_name: "Nested Project",
        employee_in_projects_attributes: [
          { assignment_level: "Part-Time", assignment_hours: 5, user_id: user.id }
        ]
      )
  
      expect(project.employee_in_projects.size).to eq(1)
      expect(project.employee_in_projects.first.assignment_level).to eq("Part-Time")
    end
    it 'has many project_in_timesheets' do
      project = ZiiplineProject.create!(project_name: "Time Project")
      timesheet = Timesheet.create!(date: Date.today, time_spent: 4, user: User.create!(first_name: "U", last_name: "S", email: "ts@example.com", password: "Password1234"))
      project_in_timesheet = ProjectInTimesheet.create!(ziipline_project: project, timesheet: timesheet)

      expect(project.project_in_timesheets).to include(project_in_timesheet)
    end

    it 'has many timesheets through project_in_timesheets' do
      project = ZiiplineProject.create!(project_name: "Through Project")
      user = User.create!(first_name: "T", last_name: "H", email: "through@example.com", password: "Password1234")
      timesheet = Timesheet.create!(date: Date.today, time_spent: 2, user: user)
      project.project_in_timesheets.create!(timesheet: timesheet)

      expect(project.timesheets).to include(timesheet)
    end
  end

    
  
  describe "#billable_hours" do
    context "with timesheets in timeframe" do
      before do
        create(:timesheet, ziipline_project: project, user: user1, time_spent: 5, date: 1.week.ago)
        create(:timesheet, ziipline_project: project, user: user2, time_spent: 3, date: 2.weeks.ago)
        create(:timesheet, ziipline_project: project, user: user1, time_spent: 2, date: 2.months.ago) # Outside timeframe
      end

      it "returns sum of hours within timeframe" do
        expect(project.billable_hours(timeframe: 1.month.ago)).to eq(8)
      end
    end

    context "with no timesheets" do
      it "returns 0" do
        expect(project.billable_hours).to eq(0)
      end
    end
  end

  describe "#billable_value" do
    before do
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 5, date: 1.week.ago) # 5 * 50 = 250
      create(:timesheet, ziipline_project: project, user: user2, time_spent: 3, date: 2.weeks.ago) # 3 * 40 = 120
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 2, date: 2.months.ago) # Excluded
    end

    it "calculates correct value" do
      expect(project.billable_value(timeframe: 1.month.ago)).to eq(370) # 250 + 120
    end
  end

  describe "#billable_hours_by_role" do
    before do
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 5, date: 1.week.ago)
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 3, date: 2.weeks.ago)
      create(:timesheet, ziipline_project: project, user: user2, time_spent: 4, date: 1.week.ago)
    end

    it "returns hours for specific role" do
      expect(project.billable_hours_by_role(role1)).to eq(8) # 5 + 3
      expect(project.billable_hours_by_role(role2)).to eq(4)
    end
  end

  describe "#billable_value_by_role" do
    before do
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 5, date: 1.week.ago) # 5 * 50 = 250
      create(:timesheet, ziipline_project: project, user: user1, time_spent: 3, date: 2.weeks.ago) # 3 * 50 = 150
      create(:timesheet, ziipline_project: project, user: user2, time_spent: 4, date: 1.week.ago) # 4 * 40 = 160
    end

    it "calculates value for specific role" do
      expect(project.billable_value_by_role(role1)).to eq(400) # 250 + 150
      expect(project.billable_value_by_role(role2)).to eq(160)
    end

    it "returns 0 for non-existent role" do
      expect(project.billable_value_by_role("NonExistent")).to eq(0)
    end
  end
end
