class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.uuid :idfa, index: true, null: false
      t.string :ban_status, default: 'not_banned'

      t.timestamps
    end
  end
end
