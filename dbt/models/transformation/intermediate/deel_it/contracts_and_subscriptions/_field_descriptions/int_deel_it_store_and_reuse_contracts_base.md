# int_deel_it_store_and_reuse_contracts_base

{% docs int_deel_it_store_and_reuse_contracts_base__store_reuse_contract_id %}
Unique identifier for the store/reuse contract. Primary key linking to the store_and_reuse_contract_details table. This identifies a specific store/reuse service contract.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__management_contract_id %}
Unique identifier for the management contract that this store/reuse contract belongs to. Links to the management_contracts table. Only management contracts can have store/reuse functionality.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__contract_id %}
Unique identifier for the parent contract. Links to the contracts table. This is the main contract ID that can be shared across multiple contract types (management, purchase, rental).
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__organization_id %}
Unique identifier for the organization that owns this contract. Links to the organizations table. Identifies which customer organization this store/reuse service belongs to.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__country %}
Country code where the store/reuse service is provided. Examples: 'US', 'GB', 'NL', 'CA'. Follows ISO 3166-1 alpha-2 country codes. Determines the geographic scope of the storage service.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__is_main %}
Boolean flag indicating if this is the main store/reuse contract for the management contract. A management contract can have multiple store/reuse contracts, but only one can be marked as main. Used for primary service identification.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__collection_location %}
Physical location where BYOD items are collected from customers. This is typically an address or facility name where items are dropped off for storage. Can be null if collection location is not specified.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__storage_monthly_fee_amount %}
Monthly fee amount charged for storing BYOD items. This is the recurring cost for storage services, excluding activation fees. Represents the ongoing storage cost per month.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__storage_monthly_fee_currency %}
Currency code for the monthly storage fee. Examples: 'USD', 'EUR', 'GBP'. Follows ISO 4217 currency codes. Must match the currency used for billing.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__activation_fee_amount %}
One-time fee amount charged when activating the store/reuse service. This is typically charged when the service is first set up or when new items are added to storage.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__activation_fee_currency %}
Currency code for the activation fee. Examples: 'USD', 'EUR', 'GBP'. Follows ISO 4217 currency codes. Must match the currency used for billing.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__management_status %}
Current status of the management contract. Examples: 'active', 'ended', 'cancelled', 'pending'. Indicates the operational state of the management service.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__management_contract_type %}
Type of management contract. Examples: 'store_and_reuse', 'standard', 'premium'. Indicates the specific type of management service provided.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__management_created_at %}
Timestamp when the management contract was created. This tracks when the management service was first established. Used for contract lifecycle tracking.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__byod_item_storage_details_id %}
Unique identifier for the BYOD item storage record. Links to the byod_item_storage_details table. Only present when BYOD items are actually stored. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__byod_order_item_id %}
Unique identifier for the BYOD order item. Links to the byod_order_items table. Represents a specific item in a BYOD order. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__byod_order_id %}
Unique identifier for the BYOD order. Links to the byod_orders table. Groups multiple BYOD items together. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__variant_id %}
Unique identifier for the product variant. Links to the variants table. Identifies the specific product model/configuration. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__grace_period_in_months %}
Number of months in the grace period before storage fees begin. During this period, items can be stored without additional charges. Can be null if no grace period is defined.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__expected_quantity %}
Expected quantity of BYOD items in the order. This is the planned number of items to be received. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__received_quantity %}
Actual quantity of BYOD items received. This is the confirmed number of items that were actually received and stored. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__storage_fee_amount %}
Fee amount charged for storing this specific BYOD item. This is the per-item storage cost. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__unit_purchase_price_amount %}
Purchase price amount for the BYOD item. This represents the original cost of the item when purchased. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__storage_fee_currency %}
Currency code for the storage fee. Examples: 'USD', 'EUR', 'GBP'. Follows ISO 4217 currency codes. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__unit_purchase_price_currency %}
Currency code for the unit purchase price. Examples: 'USD', 'EUR', 'GBP'. Follows ISO 4217 currency codes. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__item_created_at %}
Timestamp when the BYOD item record was created. This tracks when the item was first added to the system. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__item_updated_at %}
Timestamp when the BYOD item record was last updated. This tracks the most recent modification to the item record. Can be null if no items are stored.
{% enddocs %}

{% docs int_deel_it_store_and_reuse_contracts_base__unique_key %}
Surrogate key generated using dbt_utils.generate_surrogate_key() combining store_reuse_contract_id and byod_item_storage_details_id. This ensures each row has a unique identifier for testing purposes, even when multiple BYOD items are associated with the same store/reuse contract.
{% enddocs %}
