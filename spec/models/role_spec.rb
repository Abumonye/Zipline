# == Schema Information
#
# Table name: roles
#
#  id          :bigint           not null, primary key
#  hourly_rate :decimal(5, 2)
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
require 'rails_helper'

RSpec.describe Role, type: :model do
  let!(:role1) { create(:role) }
  let!(:client1) { create(:client) }
  let!(:manager) { FactoryBot.create(:user, access: "manager") }

  describe "#employee_metrics" do
    context "with multiple employees with multiple assignments" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", role: role1)
        employee2 = FactoryBot.create(:user, access: "employee", role: role1)
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
        employee2_in_project1 = create(:employee_in_project, user: employee2, ziipline_project: project1)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project2 = create(:employee_in_project, user: employee1, ziipline_project: project2)
        employee2_in_project2 = create(:employee_in_project, user: employee2, ziipline_project: project2)
      end
      it "returns 2 for employee number" do
        expect(role1.employee_metrics[0]).to eq 2
      end
      it "returns 40 for total hours" do
        expect(role1.employee_metrics[1]).to eq 40
      end
      it "returns 32 for available hours" do
        expect(role1.employee_metrics[2]).to eq 32
      end
    end
    context "with multiple employees with no assignments" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", role: role1)
        employee2 = FactoryBot.create(:user, access: "employee", role: role1)
      end
      it "returns 2 for employee number" do
        expect(role1.employee_metrics[0]).to eq 2
      end
      it "returns 40 for total hours" do
        expect(role1.employee_metrics[1]).to eq 40
      end
      it "returns 0 for available hours" do
        expect(role1.employee_metrics[2]).to eq 40
      end
    end
    context "with no employees" do
      it "returns 0 for employee number" do
        expect(role1.employee_metrics[0]).to eq 0
      end
      it "returns 0 for total hours" do
        expect(role1.employee_metrics[1]).to eq 0
      end
      it "returns 0 for available hours" do
        expect(role1.employee_metrics[2]).to eq 0
      end
    end
  end

  describe "#placeholder_hours" do
    context "Multiple placeholders assigned" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        placeholder1 = FactoryBot.create(:placeholder_in_project, role: role1, ziipline_project: project1)
        placeholder2 = FactoryBot.create(:placeholder_in_project, role: role1, ziipline_project: project2)
      end
      it "returns 4 for sum hours" do
        expect(role1.placeholder_hours).to eq 4
      end
    end
    context "1 placeholder assigned" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        placeholder1 = FactoryBot.create(:placeholder_in_project, role: role1, ziipline_project: project1)
      end
      it "returns 2 for sum hours" do
        expect(role1.placeholder_hours).to eq 2
      end
    end
    context "No placeholders assigned" do
      it "returns 0 for sum hours" do
        expect(role1.placeholder_hours).to eq 0
      end
    end
  end
end
