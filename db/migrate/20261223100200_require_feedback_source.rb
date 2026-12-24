class RequireFeedbackSource < ActiveRecord::Migration[7.2]
  def change
    change_column_default :feedbacks, :source, "public_form"
    change_column_null :feedbacks, :source, false
  end
end
