class AddOwnerAlertSentAtToFeedbacks < ActiveRecord::Migration[7.2]
  def change
    add_column :feedbacks, :owner_alert_sent_at, :datetime
  end
end
