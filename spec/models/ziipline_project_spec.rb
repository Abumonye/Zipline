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
