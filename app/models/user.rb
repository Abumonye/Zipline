# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  access                 :string           default("user")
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
  devise :database_authenticatable, :registerable,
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
end
