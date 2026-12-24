class BackfillFeedbackSources < ActiveRecord::Migration[7.2]
  def up
    Feedback.unscoped.in_batches(of: 500) do |batch|
      batch.where(source: nil).update_all(source: "legacy")
    end
  end

  def down
  end
end
