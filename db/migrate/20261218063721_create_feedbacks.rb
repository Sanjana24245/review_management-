class CreateFeedbacks < ActiveRecord::Migration[7.2]
  def change
    create_table :feedbacks do |t|
      t.references :business, null: false, foreign_key: true
      t.string :customer_name, null: false
      t.string :customer_email, null: false
      t.boolean :marketing_consent, null: false, default: false
      t.integer :rating, null: false
      t.text :comment, null: false
      t.string :status, null: false, default: "new"

      t.timestamps
    end

    add_index :feedbacks, :customer_email
    add_index :feedbacks, :status
    add_index :feedbacks, [:business_id, :created_at]
    add_check_constraint :feedbacks, "rating BETWEEN 1 AND 5", name: "feedbacks_rating_between_1_and_5"
    add_check_constraint :feedbacks, "status IN ('new', 'replied', 'closed')", name: "feedbacks_status_is_valid"
  end
end
