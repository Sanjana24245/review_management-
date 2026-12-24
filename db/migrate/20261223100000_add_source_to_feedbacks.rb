class AddSourceToFeedbacks < ActiveRecord::Migration[7.2]
  def change
    add_column :feedbacks, :source, :string
  end
end
