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
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable,
         :trackable, :omniauthable, omniauth_providers: [:google_oauth2]

  belongs_to :role, optional: true, foreign_key: :roles_id
  delegate :hourly_rate, to: :role

  has_many :timesheets
  
  #validates :first_name, presence: true
  #validates :last_name, presence: true
  validates :email, presence: true
  validates :email, uniqueness: true
  #validates :manager, inclusion: { in: [true, false] }   
  
  has_many :employee_in_project
  has_many :ziipline_projects, through: :employee_in_project

  def self.from_omniauth(auth)
    data = auth.info
    return User.find_by(email: data['email'])
  end

  def active_for_authentication?
    super && active?
  end
  
  def inactive_message
    active? ? super : :inactive
  end

  def admin?
    access == "admin"
  end

  def manager?
    access == "manager"
  end

  def employee?
    access == "employee"
  end

  def executive?
    access == "executive"
  end

  def list_projects(current_projects)
    if access == "manager"
      projects = ZiiplineProject.where(manager_id: id)
      if current_projects
        projects = projects.where.not(project_status: "complete")
      end
    elsif (access == "user") || (access == "employee")
      assignments = EmployeeInProject.where(user_id: id)
      projects = []
      assignments.each do |assignment|
        unless (assignment.ziipline_project.project_status == "complete") && current_projects
          projects.push(assignment.ziipline_project)
        end
      end
    end
    return projects
  end

  def list_clients(current_projects)
    projects = list_projects(current_projects)
    clients = []
    projects.each do |project|
      # Adds client to list unless the project has no client, or the client is already included
      clients.push(project.client) unless (clients.include?(project.client)) || (project.client == nil)
    end
    return clients
  end

  def availability
    assignments = EmployeeInProject.where(user_id: id)
    total_assigned = 0
    assignments.each do |assignment|
      total_assigned += assignment.assignment_hours
    end
    return available_hours - total_assigned
  end

  def utilisation()
    timeframe = 1.month.ago.midnight

    # 8 hours a day in a month
    # This may not be ideal
    # It's how employees_controller does it too and its ok for now
    working_hours = 20 * 8

    billable_hours = timesheets
      .where('date >= ?', timeframe)
      .sum { |t| t.time_spent }

    return (billable_hours / working_hours) * 100
  end

  def to_label
    "#{first_name} #{last_name} (#{email})"
  end

end
