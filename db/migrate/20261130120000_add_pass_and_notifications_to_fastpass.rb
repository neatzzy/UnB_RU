class AddPassAndNotificationsToFastpass < ActiveRecord::Migration[8.1]
  def change
    add_reference :fast_pass_enrollments, :restaurant, foreign_key: true
    add_column :fast_pass_enrollments, :date, :date
    add_column :fast_pass_enrollments, :qr_code, :string
    add_index :fast_pass_enrollments, :qr_code, unique: true

    create_table :notifications do |t|
      t.references :fast_pass_enrollment, null: false, foreign_key: true
      t.string :message, null: false
      t.datetime :sent_at
      t.timestamps
    end
  end
end
