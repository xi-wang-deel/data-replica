{% docs stg_hofy_s3__contracts__billing_entity_id %}
UUID for the legal entity buying the contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__hofy_subsidiary_id %}
UUID for hofys legal entity that is supplying the contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__id %}
Primary Key UUID for the contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_id %}
Latest assignment UUID associated with the contract. Purchases only usually have one assignment, rentals can have multiple.
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_item_id %}
UUID of the item most recently assigned to this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_public_id %}
Public ID for the latest assignment as shown on admin
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_user_id %}
UUID for the user for whom this contract was most recently assigned. It is unusual for user_id to change mid contract.
{% enddocs %}

{% docs stg_hofy_s3__contracts__main_item_id %}
The main item used to fulfil this contract. Similar to latest_assignment_item_id except that main_item_id is not always updated for rental contracts in several flows e.g. when a loaner is issued.
{% enddocs %}

{% docs stg_hofy_s3__contracts__main_rental_contract_id %}
If a rental contract, what is the ID of the current live rental contract ignoring cancelled contracts, loaners etc.
{% enddocs %}

{% docs stg_hofy_s3__contracts__organization_id %}
UUID for the organization buying the contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__public_id %}
Public ID for the contract as shown on the admin panel
{% enddocs %}

{% docs stg_hofy_s3__contracts__term_and_condition_id %}
Foreign key for the terms and conditions under which this contract is governed
{% enddocs %}

{% docs stg_hofy_s3__contracts__user_id %}
UUID for the user taking out this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__account_executive_owner %}
Account exec from the sales team that owns the relationship with the organization buying this contract. NEEDS UPDATING POST SALESFORCE MERGER: https://hofy2.atlassian.net/browse/HOF-11887
{% enddocs %}

{% docs stg_hofy_s3__contracts__active_on %}
Date the contract officially started
{% enddocs %}

{% docs stg_hofy_s3__contracts__base_price_amount %}
This is the base price for the item contract. To get to a price we show the customer we take base price then multiply it by the country multiplier and then by the customer organization discount multiplier.
{% enddocs %}

{% docs stg_hofy_s3__contracts__billing_entity_country_name %}
Country name where the legal entity buying the contract is based
{% enddocs %}

{% docs stg_hofy_s3__contracts__billing_entity_default_country_name %}
Country name where the default legal entity buying the contract is based. This is different from the billing entity - organizations have multiple billing entities, and contract are bought by billing entities, but organizations also have to specify their DEFAULT billing entity. You can this of this as the organizations global HQ location.
{% enddocs %}

{% docs stg_hofy_s3__contracts__billing_entity_default_country_region %}
Region name where the default legal entity buying the contract is based. This is different from the billing entity - organizations have multiple billing entities, and contract are bought by billing entities, but organizations also have to specify their DEFAULT billing entity. You can this of this as the organizations global HQ location.
{% enddocs %}

{% docs stg_hofy_s3__contracts__billing_entity_name %}
Name of the legal entity buying the contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__billing_entity_region %}
Region name where the legal entity buying the contract is based
{% enddocs %}

{% docs stg_hofy_s3__contracts__budget_amount %}
Remaining budget for the user / org when buying this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__budget_currency %}
Currency for budget_amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__budget_exchange_rate %}
Exchange rate used in computing the budget amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__budget_from_currency %}
Original currency in which the budget is held
{% enddocs %}

{% docs stg_hofy_s3__contracts__budget_used %}
Amount of budget used by the user / org when buying this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__bundle_type %}
Whether contract was bundled or unbundled. Bundled is a historic type that we dont use anymore. Customer used to just buy a contract with service and warranty included, but to be more flexible we now offer all contract UNBUNDLED so they have more choice. Because contracts can run for up to three years these will be with us for a while.
{% enddocs %}

{% docs stg_hofy_s3__contracts__contract_addons_tcv_currency %}
Currency for contract_addons_tcv
{% enddocs %}

{% docs stg_hofy_s3__contracts__contract_end_option %}
Current option configured for end of contract. With rentals that can either return the item to us, extend the contract or pay a fixed fee to buy the device.
{% enddocs %}

{% docs stg_hofy_s3__contracts__contract_extend_option %}
Curent option configured for end of contract. If they have chosen to extend the contract then do they want a new rental (i.e. new device) or keep the existing device and more onto a rolling contract.
{% enddocs %}

{% docs stg_hofy_s3__contracts__contract_status %}
Current status of the contract can be active, purchased, pending, cancelled or ended.
{% enddocs %}

{% docs stg_hofy_s3__contracts__contract_type %}
Whether the contract is a rental, purchase or management contract

{% enddocs %}

{% docs stg_hofy_s3__contracts__country_multiplier %}
Country multiplier used to compute the contract price.
{% enddocs %}

{% docs stg_hofy_s3__contracts__customer_acquisition_channel_l1 %}
How we acquired this customer organization. Can be Inbound, Outbound, Partner or API
{% enddocs %}

{% docs stg_hofy_s3__contracts__customer_success_owner %}
From salesforce, which CS team member looks after this customer.
{% enddocs %}

{% docs stg_hofy_s3__contracts__end_of_contract_cancellation_fee_amount %}
Given that they have ended the contract what did we charge them
{% enddocs %}

{% docs stg_hofy_s3__contracts__end_of_contract_cancellation_fee_currency %}
Currency for the end_of_contract_cancellation_fee
{% enddocs %}

{% docs stg_hofy_s3__contracts__end_of_contract_purchase_fee_amount %}
Given that they have bought out the contract, what did we charge them
{% enddocs %}

{% docs stg_hofy_s3__contracts__end_of_contract_purchase_fee_currency %}
Currency for end_of_contract_purchase_fee
{% enddocs %}

{% docs stg_hofy_s3__contracts__executed_contract_end_option %}
If they executed on an end of contract option already, which one did they chose
{% enddocs %}

{% docs stg_hofy_s3__contracts__expected_early_cancellation_fee %}
If they chose to end the contract today, what would be the cancellation fee
{% enddocs %}

{% docs stg_hofy_s3__contracts__expected_end_of_contract_purchase_price %}
If they chose to buy out the contract today and keep the device what would the price be
{% enddocs %}

{% docs stg_hofy_s3__contracts__first_invoice_reference %}
Reference string for the first invoice
{% enddocs %}

{% docs stg_hofy_s3__contracts__has_addon %}
Whether this contract has any addons
{% enddocs %}

{% docs stg_hofy_s3__contracts__hofy_account_owner %}
From salesforce the name of the Sales team that owns the account
{% enddocs %}

{% docs stg_hofy_s3__contracts__hofy_subsidiary_name %}
Name of the hofy legal entity from which the contract was bought
{% enddocs %}

{% docs stg_hofy_s3__contracts__initial_rental_term %}
If a rental contract, what was the initial term in months
{% enddocs %}

{% docs stg_hofy_s3__contracts__initial_term %}
If a rental contract, what was the initial term in months
{% enddocs %}

{% docs stg_hofy_s3__contracts__is_refurbished %}
Whether the contract is for a refurbished device
{% enddocs %}

{% docs stg_hofy_s3__contracts__is_shipment_from_hofy_warehouse %}
Whether the item for this contract was shipped from a hofy or partner warehouse
{% enddocs %}

{% docs stg_hofy_s3__contracts__is_shipment_from_main_hofy_warehouse %}
Whether the item for this contract was shipped from a hofy warehouse
{% enddocs %}

{% docs stg_hofy_s3__contracts__is_shipment_warehouse_in_core_country %}
Whether the warehouse shipping the item is in a core country
{% enddocs %}

{% docs stg_hofy_s3__contracts__is_user_country_in_core %}
Whether the user receiving the item is in a core country
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_is_loaner %}
Whether this contract currently has a loaner device assigned
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_is_replacement %}
Whether this contract currently has a replacement device assigned
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_item_ownership %}
Who owns the device currently assigned, Hofy or the customer
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_item_serial_number %}
Serial number for the item currently assigned
{% enddocs %}

{% docs stg_hofy_s3__contracts__latest_assignment_status %}
Status of the latest assignment (e.g. with user or not)
{% enddocs %}

{% docs stg_hofy_s3__contracts__manufacturer_part_code %}
Custom field from procurement to indicate custom devices
{% enddocs %}

{% docs stg_hofy_s3__contracts__onboarding_specialist_owner %}
Name of the onboarding specialist assigned to this customer if there is on
{% enddocs %}

{% docs stg_hofy_s3__contracts__onboarding_status %}
Onboarding status of this organization
{% enddocs %}

{% docs stg_hofy_s3__contracts__organization_name %}
Name of the organization buying this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__parent_product_category %}
Parent product category for the item in this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__parent_product_category_group %}
Parent product category group for the item in this contract. This split everything into either devices or not devices.
{% enddocs %}

{% docs stg_hofy_s3__contracts__payment_schema %}
How the customer has chosen to pay for this contract.
{% enddocs %}

{% docs stg_hofy_s3__contracts__pending_on %}
Analogous to order date
{% enddocs %}

{% docs stg_hofy_s3__contracts__price_currency %}
Currency for price_amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__product_brand %}
Brand of the product ordered
{% enddocs %}

{% docs stg_hofy_s3__contracts__product_category %}
Category of the product ordered
{% enddocs %}

{% docs stg_hofy_s3__contracts__product_name %}
Name of the product ordered 
{% enddocs %}

{% docs stg_hofy_s3__contracts__product_operating_system %}
Operating system of the product ordered (null if not relevant)
{% enddocs %}

{% docs stg_hofy_s3__contracts__product_tier %}
Tier of the product ordered - low, medium or high. High is like premium Apple laptops, low is like cheap third party windows machine.
{% enddocs %}

{% docs stg_hofy_s3__contracts__remaining_months %}
How many months are currently left on this contract. Used by the account team to identify contracts ending soon.
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_contract_ended_on %}
If rental contract, when it ended
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_contract_length %}
The actual length of the rental contract updated to reflect post order contract changes.
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_contract_started_on %}
When the rental contract started
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_lost_months %}
If the rental contract was ended early, how many months were left to run
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_price_amount %}
Monthly rental price (null if not rental)
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_price_currency %}
Currency for rental_price_amoun
{% enddocs %}

{% docs stg_hofy_s3__contracts__rollover_price %}
If the customer choses to rollover the rental contract, what would the new monthly price be
{% enddocs %}

{% docs stg_hofy_s3__contracts__rollover_price_currency %}
Currency for the rollover_price
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_addon_name %}
If they took out a service addon, what was it called
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_contract_addons_current_tcv_amount %}
If they took out a service addon, what is the current estimate of total tcv
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_contract_addons_initial_tcv_amount %}
If they took out a service addon, what was the original estimate of total tcv
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_contract_duration %}
Duration in months of the service addon
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_is_premium %}
Whether the service addon was premium
{% enddocs %}

{% docs stg_hofy_s3__contracts__shipment_type %}
Type of shipment used to delivery the item - either delivery (from our warehouse) or dropship
{% enddocs %}

{% docs stg_hofy_s3__contracts__shipment_warehouse_country_name %}
Country name of the warehouse that shipped the item
{% enddocs %}

{% docs stg_hofy_s3__contracts__shipment_warehouse_country_region %}
Region name of the warehouse that shipped the item
{% enddocs %}

{% docs stg_hofy_s3__contracts__shipment_warehouse_name %}
Name of the warehouse that shipped the item
{% enddocs %}

{% docs stg_hofy_s3__contracts__shipment_warehouse_type %}
Type of the warehouse that shipped the item - hofy main, hofy partner or dropship
{% enddocs %}

{% docs stg_hofy_s3__contracts__sku %}
SKU code for the item
{% enddocs %}

{% docs stg_hofy_s3__contracts__storefront_fee %}
Storefront fee as a percentage uplift used to compute the pricing
{% enddocs %}

{% docs stg_hofy_s3__contracts__supplier_name %}
Name of the company that deel it bought the item from
{% enddocs %}

{% docs stg_hofy_s3__contracts__supplier_name_top_20 %}
Name of the company that deel it bought the item from, overwritten with Other if not in top 20 by value. Used in visualisation layer.
{% enddocs %}

{% docs stg_hofy_s3__contracts__term_and_condition_name %}
Name of the terms and conditions under which this contract was taken out.
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_contract_current_tcv_amount %}
Current value of TCV from this contract in total
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_contract_current_tcv_gbp %}
Current value in GBP of TCV from this contract in total
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_contract_initial_tcv_amount %}
Initial value of TCV from this contract before any later adjustements
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_contract_initial_tcv_gbp %}
Initial value in GBP of TCV from this contract before any later adjustements
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_contract_tcv_currency %}
Currency for total_contract_tcv_amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_equipment_currenct_tcv_currency %}
Currency for total_equipment_current_tcv
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_equipment_current_tcv_amount %}
Current value for TCV for this contract just for the equipment (so excluding addons)
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_equipment_initial_tcv_amount %}
Initial value for TCV for this contract just for the equipment (so excluding addons)
{% enddocs %}

{% docs stg_hofy_s3__contracts__total_equipment_initial_tcv_currency %}
Currency for total_equipment_initial_tcv_amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__user_country_code %}
Country code of the users declared address
{% enddocs %}

{% docs stg_hofy_s3__contracts__user_country_name %}
Country name of the users declared address
{% enddocs %}

{% docs stg_hofy_s3__contracts__user_region %}
Region name of the users declared address
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_price_rrp_amount %}
RRP for the item the user bought
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_price_rrp_currency %}
Currency for the variant_price_rrp_amount
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_price_rrp_eur %}
RRP for the item in EUR
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_price_rrp_gbp %}
RRP for the item in GBP
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_price_rrp_usd %}
RRP for the item in USD
{% enddocs %}

{% docs stg_hofy_s3__contracts__variant_style %}
Style of the variant. E.g. denotes laptops with different keyboard layouts.
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_addon_name %}
If the contract includes a warranty, what is the name of the warranty
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_contract_addons_current_tcv_amount %}
Current TCV contribution from the warranty
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_contract_addons_initial_tcv_amount %}
Initial TCV contribution from the warrant
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_contract_duration %}
Duration in months of the warranty
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_is_premium %}
Whether the warranty was premium
{% enddocs %}

{% docs stg_hofy_s3__contracts__was_ended_early %}
Whether the contract was ended early
{% enddocs %}

{% docs stg_hofy_s3__contracts__was_ever_assigned %}
Whether any item was ever assigned to this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__was_ever_delivered %}
Whether an item was every delivered for this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__created_at %}
System timestamp for when the contract was created, unreliable.
{% enddocs %}

{% docs stg_hofy_s3__contracts__created_date %}
System date for when the contract was created, unreliable.
{% enddocs %}

{% docs stg_hofy_s3__contracts__first_invoice_date %}
Date we first invoiced the customer for this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_billing_end_date %}
If rental, the last date when we'll invoice for this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__rental_billing_start_date %}
If rental, the first date when we'll invoice for this contract
{% enddocs %}

{% docs stg_hofy_s3__contracts__service_billing_end_date %}
The last date we'll bill the customer for the service addon
{% enddocs %}

{% docs stg_hofy_s3__contracts__warranty_billing_end_date %}
The last date we'll bill the customer for the warranty addon
{% enddocs %}
