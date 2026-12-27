class Dailychecklist < ApplicationRecord
  STARTING_TASKS = {
    "Hit Rocks" => 6,
    "Excavate Fossils" => 4,
    "Plant/Harvest Money Tree" => 2,
    "Find Recipe Bottle on Beach" => 1,
    "Furniture From Trees" => 2,
    "Wasps From Trees" => 5,
    "Coins From Trees" => 10
  }.freeze

  belongs_to :user
  has_many :tasks

  # checked_statuses holds one group per task and one value per box, in task
  # order: "[false,false][false]".
  def self.create_for(user)
    statuses = STARTING_TASKS.values.map { |boxes| "[#{Array.new(boxes, false).join(",")}]" }.join
    transaction do
      create!(user: user, checked_statuses: statuses).tap do |checklist|
        STARTING_TASKS.each { |name, boxes| checklist.tasks.create!(name: name, num_of_boxes: boxes) }
      end
    end
  end
end
