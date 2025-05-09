# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  access                 :string           default("employee")
#  active                 :boolean          default(TRUE)
#  available_hours        :integer
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string
#  last_name              :string
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  sign_in_count          :integer          default(0), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  roles_id               :bigint
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_roles_id              (roles_id)
#
# Foreign Keys
#
#  fk_rails_...  (roles_id => roles.id)
#
require 'rails_helper'

RSpec.describe User, type: :model do
  let!(:client1) { create(:client) }
  let!(:client2) { create(:client) }
  let!(:manager) { FactoryBot.create(:user, access: "manager") }
  let!(:employee) { FactoryBot.create(:user, access: "user") }

  describe '#list_projects' do
    # Lists assigned projects
    # Argument of true is for non-"completed" projects
    # Argument of false is for all assigned projects
    context "with both a current and completed project" do
      # Check managers and employees separately as they search for projects differently
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        employee_in_project1 = create(:employee_in_project, user: employee, ziipline_project: project1)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee_in_project2 = create(:employee_in_project, user: employee, ziipline_project: project2)
      end
      it 'returns list of current projects for manager' do
        expect(manager.list_projects(true).count).to eq 1
      end
      it 'returns list of all projects for manager' do
        expect(manager.list_projects(false).count).to eq 2
      end
      it 'returns list of current projects for employee' do
        expect(employee.list_projects(true).count).to eq 1
      end
      it 'returns list of all projects for employee' do
        expect(employee.list_projects(false).count).to eq 2
      end
    end
    context "with a completed project but no current projects" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        employee_in_project1 = create(:employee_in_project, user: employee, ziipline_project: project1)
      end
      it 'returns empty list of current for manager' do
        expect(manager.list_projects(true).count).to eq 0
      end
      it 'returns full list of all for manager' do
        expect(manager.list_projects(false).count).to eq 1
      end
      it 'returns empty list of current for employee' do
        expect(employee.list_projects(true).count).to eq 0
      end
      it 'returns full list of all for employee' do
        expect(employee.list_projects(false).count).to eq 1
      end
    end
    context "with no completed projects and no current projects" do
      it 'returns empty list of current for manager' do
        expect(manager.list_projects(true).count).to eq 0
      end
      it 'returns full list of all for manager' do
        expect(manager.list_projects(false).count).to eq 0
      end
      it 'returns empty list of current for employee' do
        expect(employee.list_projects(true).count).to eq 0
      end
      it 'returns full list of all for employee' do
        expect(employee.list_projects(false).count).to eq 0
      end
    end
  end

  describe '#list_clients' do
    # Argument of true is for non-"completed" projects
    # Argument of false is for all assigned projects
    context "2 clients with current projects" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project2 = create(:ziipline_project, client: client2, manager: manager, project_status: "planned")
      end
      it "returns list of all clients" do
        expect(manager.list_clients(false).count).to eq 2
      end
      it "returns list of current clients" do
        expect(manager.list_clients(true).count).to eq 2
      end
    end
    context "1 client with current project, 1 with complete" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        project2 = create(:ziipline_project, client: client2, manager: manager, project_status: "complete")
      end
      it "returns list of all clients" do
        expect(manager.list_clients(false).count).to eq 2
      end
      it "returns list of current clients" do
        expect(manager.list_clients(true).count).to eq 1
      end
    end
    context "2 clients with no current projects" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        project2 = create(:ziipline_project, client: client2, manager: manager, project_status: "complete")
      end
      it "returns list of all clients" do
        expect(manager.list_clients(false).count).to eq 2
      end
      it "returns list of current clients" do
        expect(manager.list_clients(true).count).to eq 0
      end
    end
  end

  describe "#availability" do
    context "employee with no availability from 2 assignments" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        employee_in_project1 = create(:employee_in_project, user: employee, ziipline_project: project1, assignment_hours: 10)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee_in_project2 = create(:employee_in_project, user: employee, ziipline_project: project2, assignment_hours: 10)
      end
      it "returns 0" do
        expect(employee.availability).to eq 0
      end
    end
    context "employee with partial availability from 2 assignments" do
      before do
        project1 = create(:ziipline_project, client: client1, manager: manager, project_status: "complete")
        employee_in_project1 = create(:employee_in_project, user: employee, ziipline_project: project1)
        project2 = create(:ziipline_project, client: client1, manager: manager, project_status: "planned")
        employee_in_project2 = create(:employee_in_project, user: employee, ziipline_project: project2)
      end
      it "returns correct subtraction" do
        expect(employee.availability).to eq (employee.available_hours - 4)
      end
    end
    context "employee with full availability" do
      it "returns full available hours" do
        expect(employee.availability).to eq employee.available_hours
      end
    end
  end
end
