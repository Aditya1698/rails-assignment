class CreateRequests < ActiveRecord::Migration[7.2]
  def change
    create_table :requests do |t|
      t.string :external_id
      t.integer :status
      t.json :payload
      t.string :error_message

      t.timestamps
    end
    add_index :requests, :external_id, unique: true
  end
end
