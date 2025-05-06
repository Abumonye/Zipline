# == Schema Information
#
# Table name: clients
#
#  id          :bigint           not null, primary key
#  active      :boolean          default(TRUE)
#  description :text
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
require 'rails_helper'

RSpec.describe Client, type: :model do
  let!(:client) { create(:client) }
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 50) }
  let!(:role2) { create(:role, name: "Person", hourly_rate: 40) }
  let!(:user1) { create(:user, role: role1) }
  let!(:user2) { create(:user, role: role2) }
  let(:timeframe) { 1.month.ago.midnight }

  describe "#billable_hours" do
    context "with timesheets in timeframe" do
      before do
        project1 = create(:ziipline_project, client: client)
        project2 = create(:ziipline_project, client: client)
        
        # Project 1 timesheets
        create(:timesheet, ziipline_project: project1, user: user1, time_spent: 5, date: 1.week.ago)
        create(:timesheet, ziipline_project: project1, user: user2, time_spent: 3, date: 2.weeks.ago)
        
        # Project 2 timesheets
        create(:timesheet, ziipline_project: project2, user: user1, time_spent: 4, date: 1.week.ago)
        
        # Outside timeframe (excluded)
        create(:timesheet, ziipline_project: project1, user: user1, time_spent: 2, date: 2.months.ago)
      end

      it "returns sum of hours within timeframe" do
        expect(client.billable_hours(timeframe: timeframe)).to eq(12) # 5 + 3 + 4
      end
    end

    context "with no timesheets" do
      it "returns 0" do
        expect(client.billable_hours).to eq(0)
      end
    end
  end

  describe "#billable_value" do
    before do
      project1 = create(:ziipline_project, client: client)
      project2 = create(:ziipline_project, client: client)
      
      # Project 1: 5*50 + 3*40 = 250 + 120 = 370
      create(:timesheet, ziipline_project: project1, user: user1, time_spent: 5, date: 1.week.ago)
      create(:timesheet, ziipline_project: project1, user: user2, time_spent: 3, date: 2.weeks.ago)
      
      # Project 2: 4*50 = 200
      create(:timesheet, ziipline_project: project2, user: user1, time_spent: 4, date: 1.week.ago)
    end

    it "calculates correct value" do
      expect(client.billable_value(timeframe: timeframe)).to eq(570) # 370 + 200
    end

    context "with no billable hours" do
      it "returns 0" do
        new_client = create(:client)
        expect(new_client.billable_value).to eq(0)
      end
    end
  end
end
