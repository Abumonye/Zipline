# == Schema Information
#
# Table name: employee_in_projects
#
#  id                  :bigint           not null, primary key
#  assignment_hours    :integer
#  assignment_level    :string
#  end_date            :date
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  user_id             :bigint
#  ziipline_project_id :bigint
#
# Indexes
#
#  index_employee_in_projects_on_user_id              (user_id)
#  index_employee_in_projects_on_ziipline_project_id  (ziipline_project_id)
#
require 'rails_helper'

RSpec.describe EmployeeInProject, type: :model do
  let!(:client1) { create(:client) }
  let!(:manager) { FactoryBot.create(:user, access: "manager") }

  describe "#list_of_available_employees_and_hours" do
    context "Multiple employees, some already assigned to project, some with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "user", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "user", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "user", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 10)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
        employee2_in_project2 = create(:employee_in_project, user: employee2, ziipline_project: project2, assignment_hours: 20)
        employee3_in_project3 = create(:employee_in_project, user: employee3, ziipline_project: project3, assignment_hours: 10)
      end
      it "returns array of length 1" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(10).count).to eq 1
      end
      it "returns employee3" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(10)[0][0].first_name).to eq "employee3"
      end
      it "returns hours value of 10" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(10)[0][1]).to eq "10"
      end
    end
    context "Multiple employees, some with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "user", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "user", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "user", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 10)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project2 = create(:employee_in_project, user: employee1, ziipline_project: project2, assignment_hours: 20)
        employee2_in_project2 = create(:employee_in_project, user: employee2, ziipline_project: project2, assignment_hours: 20)
      end
      it "returns 1 employee" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(10).count).to eq 1
      end
    end
    context "Multiple employees, some already assigned to project" do
      before do
        employee1 = FactoryBot.create(:user, access: "user", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "user", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "user", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 30)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
      end
      it "returns 2 employees" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(30).count).to eq 2
      end
    end
    context "1 employee, already assigned to project" do
      before do
        employee1 = FactoryBot.create(:user, access: "user", first_name: "employee1")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 30)
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
      end
      it "returns 0 employees" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(30).count).to eq 0
      end
    end
    context "1 employee, with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "user", first_name: "employee1")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 30)
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1, assignment_hours: 20)
      end
      it "returns 0 employees" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(30).count).to eq 0
      end
    end
    context "No employees, 1 manager" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 30)
      end
      it "returns 0 employees" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(30).count).to eq 0
      end
    end
  end
end
