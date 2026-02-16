# frozen_string_literal: true

class AddUniqueIndexToSubscriptionsExternalId < ActiveRecord::Migration[7.1]
  disable_ddl_transaction!

  def up
    execute <<~SQL
      DELETE FROM discourse_subscriptions_subscriptions s
      USING discourse_subscriptions_subscriptions d
      WHERE s.external_id = d.external_id
        AND s.id < d.id
    SQL

    add_index :discourse_subscriptions_subscriptions,
              :external_id,
              unique: true,
              name: "idx_ds_subscriptions_on_external_id_unique",
              algorithm: :concurrently
  end

  def down
    remove_index :discourse_subscriptions_subscriptions,
                 name: "idx_ds_subscriptions_on_external_id_unique",
                 algorithm: :concurrently
  end
end
