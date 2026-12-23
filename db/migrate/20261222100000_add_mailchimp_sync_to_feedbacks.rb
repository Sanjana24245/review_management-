class AddMailchimpSyncToFeedbacks < ActiveRecord::Migration[7.2]
  def change
    add_column :feedbacks, :mailchimp_sync_status, :string, null: false, default: "skipped"
    add_column :feedbacks, :mailchimp_sync_error, :string
    add_column :feedbacks, :mailchimp_synced_at, :datetime
    add_index :feedbacks, :mailchimp_sync_status
  end
end
