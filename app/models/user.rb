class User < ApplicationRecord
  has_secure_password
  validates :username, uniqueness: { case_sensitive: false }
  has_one :setting
  has_one :dailychecklist
  has_many :tasks, through: :dailychecklist
  has_many :user_collectables
  has_many :collectables, through: :user_collectables
end
