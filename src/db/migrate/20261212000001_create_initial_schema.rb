# Squashed schema for the Rails 8 rewrite. Existing deployments start with a
# fresh database (see docs/fx/reqs/2026-12-12-rails8-modernization-requirement.md).
class CreateInitialSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :roles do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :roles, :name, unique: true

    create_table :users do |t|
      t.string :email, null: false, default: ""
      t.string :encrypted_password, null: false, default: ""
      t.boolean :approved, null: false, default: false
      t.boolean :removable, null: false, default: true
      t.references :role, foreign_key: true

      # Devise :trackable
      t.integer :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string :current_sign_in_ip
      t.string :last_sign_in_ip

      t.timestamps
    end
    add_index :users, :email, unique: true
    add_index :users, :approved

    create_table :file_downloads do |t|
      t.string :label, null: false
      t.string :checksum
      t.string :filetype
      t.string :virus_id
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :file_downloads, :label, unique: true
  end
end
