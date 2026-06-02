class CreateIntegrityLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :integrity_logs do |t|
      t.references :user, null: false, foreign_key: true, type: :integer
      t.uuid :idfa
      t.string :ban_status
      t.string :ip
      t.boolean :rooted_device
      t.string :country
      t.boolean :proxy
      t.boolean :vpn

      t.timestamps
    end
  end
end
