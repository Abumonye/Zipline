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
  let!(:role1) { create(:role, name: "Architect", hourly_rate: 75)}
  let!(:role2) { create(:role, name: "Developer", hourly_rate: 10)}
  let!(:project) { create(:ziipline_project, client: client1, manager: manager, project_status: "planned") }


  describe "#list_of_available_employees_and_hours" do
    context "Multiple employees, some already assigned to project, some with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "employee", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "employee", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
        employee2_in_project2 = create(:employee_in_project, user: employee2, ziipline_project: project2, assignment_hours: 20)
        employee3_in_project3 = create(:employee_in_project, user: employee3, ziipline_project: project3, assignment_hours: 10)
      end
      it "returns array of length 1 (amount of available employees)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 1
      end
      it "returns employee3 (name of the 1 available employee)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000)[0][0].first_name).to eq "employee3"
      end
      it "returns hours value of 10 (availability of the 1 available employee)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000)[0][1]).to eq "10"
      end
    end
    context "Multiple employees, some with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "employee", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "employee", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project2 = create(:employee_in_project, user: employee1, ziipline_project: project2, assignment_hours: 20)
        employee2_in_project2 = create(:employee_in_project, user: employee2, ziipline_project: project2, assignment_hours: 20)
      end
      it "returns 1 employee (the one with availability)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 1
      end
    end
    context "Multiple employees, some already assigned to project" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", first_name: "employee1")
        employee2 = FactoryBot.create(:user, access: "employee", first_name: "employee2")
        employee3 = FactoryBot.create(:user, access: "employee", first_name: "employee3")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project3 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
      end
      it "returns 2 employees (the ones not assigned to the project)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 2
      end
    end
    context "1 employee, already assigned to project" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", first_name: "employee1")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1)
      end
      it "returns 0 employees (as all are already assigned to current project)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 0
      end
    end
    context "1 employee, with no availability" do
      before do
        employee1 = FactoryBot.create(:user, access: "employee", first_name: "employee1")
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
        employee1_in_project1 = create(:employee_in_project, user: employee1, ziipline_project: project1, assignment_hours: 20)
      end
      it "returns 0 employees (no employees have available hours)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 0
      end
    end
    context "No employees, 1 manager" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete", id: 1000)
      end
      it "returns 0 employees (non-employees can't be assigned to projects)" do
        employee_in_project = EmployeeInProject.new()
        expect(employee_in_project.list_of_available_employees_and_hours(1000).count).to eq 0
      end
    end
  end

  describe "#update_placeholder" do
    context "new employee assigned with a placeholder of same role but more hours than employee already created" do
      it "returns true and decreases the hours of placeholder by employee assignment amount" do
        placeholder = PlaceholderInProject.create(role: role1, ziipline_project: project, assignment_hours: 20)
        employee = User.create(first_name: "1", last_name: "2", access: "employee", roles_id: role1.id)
        employee_assignment = EmployeeInProject.create(user: employee, ziipline_project: project, assignment_level: "Part Time", assignment_hours: 10)
        expect(employee_assignment.update_placeholder(employee_assignment.assignment_hours)).to eq true
        placeholder.reload
        # Checks placeholder has been updated (original_placeholder_hours - employee_hours)
        expect(placeholder.assignment_hours).to eq 10
      end

    end
    context "new employee assigned with a placeholder of same role but less hours than employee already created" do
      it "returns true and deletes the placeholder" do
        placeholder = PlaceholderInProject.create(role: role1, ziipline_project: project, assignment_hours: 5)
        employee = User.create(first_name: "1", last_name: "2", access: "employee", roles_id: role1.id)
        employee_assignment = EmployeeInProject.create(user: employee, ziipline_project: project, assignment_level: "Part Time", assignment_hours: 10)
        expect(employee_assignment.update_placeholder(employee_assignment.assignment_hours)).to eq true
        # Checks the placeholder has been deleted, as it would have been at negative assigned hours
        expect(PlaceholderInProject.all.count).to eq 0
      end
    end
    context "new employee assigned with a placeholder of different role already created" do
      it "returns false and the placeholder remains the same" do
        placeholder = PlaceholderInProject.create(role: role2, ziipline_project: project, assignment_hours: 20)
        employee = User.create(first_name: "1", last_name: "2", access: "employee", roles_id: role1.id)
        employee_assignment = EmployeeInProject.create(user: employee, ziipline_project: project, assignment_level: "Part Time", assignment_hours: 10)
        # Returns false as it hasn't needed to update a placeholder
        expect(employee_assignment.update_placeholder(employee_assignment.assignment_hours)).to eq false
        placeholder.reload
        expect(placeholder.assignment_hours).to eq 20
      end
    end
    context "employee assignment edited to decrease hours with a placeholder of same role already created" do
      it "returns true and increases placeholder assignment hours" do
        placeholder = PlaceholderInProject.create(role: role1, ziipline_project: project, assignment_hours: 20)
        employee = User.create(first_name: "1", last_name: "2", access: "employee", roles_id: role1.id)
        employee_assignment = EmployeeInProject.create(user: employee, ziipline_project: project, assignment_level: "Part Time", assignment_hours: 10)
        employee_assignment.update_placeholder(employee_assignment.assignment_hours)
        placeholder.reload
        difference = 5 - employee_assignment.assignment_hours
        employee_assignment.update(assignment_hours: 5)
        expect(employee_assignment.update_placeholder(difference)).to eq true
        placeholder.reload
        # Checks the placeholder has been correctly updated
        expect(placeholder.assignment_hours).to eq 15
      end
    end
    context "employee assignment edited to increase hours with a placeholder of same role already created" do
      it "returns true and decreases placeholder assignment hours" do
        placeholder = PlaceholderInProject.create(role: role1, ziipline_project: project, assignment_hours: 20)
        employee = User.create(first_name: "1", last_name: "2", access: "employee", roles_id: role1.id)
        employee_assignment = EmployeeInProject.create(user: employee, ziipline_project: project, assignment_level: "Part Time", assignment_hours: 10)
        employee_assignment.update_placeholder(employee_assignment.assignment_hours)
        placeholder.reload
        difference = 15 - employee_assignment.assignment_hours
        employee_assignment.update(assignment_hours: 15)
        expect(employee_assignment.update_placeholder(difference)).to eq true
        placeholder.reload
        expect(placeholder.assignment_hours).to eq 5
      end
    end
  end
end
