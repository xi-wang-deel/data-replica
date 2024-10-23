{% docs stg_hofy_s3__rental_contracts__billing_entity_id %}
Foreign key for the customer legal entity renting the item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__contract_id %}
Foreign key for the contract under which this rental is being created
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__contract_public_id %}
Public ID for the contract under which this rental is being created as shown in the admin panel
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__hofy_subsidiary_id %}
The hofy legal entity that is supplying this rental
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__id %}
Primary key for the rental contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__item_id %}
Foreign key for the item originally marked against this rental contract. Can be overriden, see latest_assignment_item_id
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_id %}
Foreign key for the most recent assignment attached to this rental contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_item_id %}
Item ID for the most recent assigned item attached to this rental contract. Usually this is the actual item sent by hofy to fulfil the contract but it can also be a loaner or a replacement.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_user_id %}
Foreign key for the user that most recently had an assignment for this rental contract. Rental contracts can sometime be passed from one user to another.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__organization_id %}
Foreign key for the organization placing this contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__original_rental_contract_id %}
Rental contract id for the first rental contract in a chain. One contract can have multiple rental contracts when the state of the rental contract changes e.g. goes from a fixed term contract to a monthly contract.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__variant_id %}
Foreign key for the variant being rented
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__active_on %}
Date the rental became active. Typically this is the day it arrives with the user.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__base_price_amount %}
The baseline price for the variant (not what we charge the customer)
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__billing_entity_name %}
The name of the legal entity renting the item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__bundle_type %}
Whether this rental was bundled or unbundled. Bundled is a legacy contract type that included service and warranty, recent rentals are mostly unbundled with addons attached as required.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__cancellation_discount %}
If the customer decides to cancel the rental we charge an early cancellation fee of the remaining contract value discounted by this percentage
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__contract_type %}
Whether the contract is a fixed term rental or rolling monthly
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__country_multiplier %}
Country specific multiplier used in computing the price we charge the customer. We change country multipliers from time to time - this is the value used at the time the rental was placed.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__custom_discount %}
Sometimes we give specific customers discounts, this is the discount applied for this contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__discount_reason %}
Free text reason for why we gave this discount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__end_of_contract_cancellation_fee_amount %}
Actual value for the end of contract cancellation fee using cancellation_discount. Only not null if the customer has cancelled the contract. Only not null if the customer has cancelled the contract.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__end_of_contract_purchase_fee_amount %}
Actual value for price to buy out the remaining rental contract and own the device. Only not null if the customer has bought out the device.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__ended_on %}
Date the contract ended, null if still active
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__expected_early_cancellation_fee %}
Computed value for the end of contract cancellation fee using cancellation_discount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__expected_end_of_contract_purchase_price %}
Computed value for price to buy out the remaining rental contract and own the device
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__expected_ended_on %}
When we expect the contract to end based on the initial term
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__fx_rate_to_eur %}
FX rate used to convert price of contract to TCV in EUR
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__fx_rate_to_gbp %}
FX rate used to convert price of contract to TCV in GBP
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__fx_rate_to_usd %}
FX rate used to convert price of contract to TCV in USD
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__hofy_subsidiary_name %}
Name of the hofy legal entity that met this contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__initial_rental_term %}
Number of months for which the rental was initially made. Not updated when the contract changes.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__is_main %}
Whether this rental contract is the currently active one for the overall contract. As contracts can have more than one rental contract this field allows us to filter just to the latest active rental.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__is_rental_contract_root %}
Whether this rental contract is the first rental contract in the contract chain
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_is_loaner %}
Whether the device currently with the user is a loaner
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_is_replacement %}
Whether the device currently with the user is a loaner
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_item_ownership %}
Whether the device currently with the user is owned by hofy or the users organization
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_item_serial_number %}
Serial number of the item currently with the user
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__latest_assignment_status %}
Current status of the most recent assigned for this rental. Often with_user but can be collected, deilvery pending, collection_pending and more.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__organization_name %}
Name of the customer organization
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__parent_product_category %}
Parent product category of the rented item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__payment_schema %}
Payment schema for the contract upfront, annual or monthly
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__payment_schema_discount %}
Discount on the order in return for the chosen payment schema. We give biggest discount for orders paid fully upfront.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__pending_on %}
Date the user placed an order for the rental
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__price_amount %}
Price charged to the customer for the initial rental contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__price_currency %}
Currency for pric_amount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__procurement_amount %}
Price paid for the item by hofy
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__procurement_currency %}
Currency for procurement_amount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__product_brand %}
Brand of the item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__product_category %}
Category of the item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__product_name %}
Name of the product
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__remaining_months %}
Current value for how many months are left on the rental
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__rental_length %}
Current value for the length of the rental. Different from initial_term when the contract changes.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__resell_price_amount %}
Price that hofy resold the item for usually at the end of the contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__resell_price_currency %}
Currency for resell_price_amount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__rollover_price %}
Monthly price for the customer to go onto a monthly rolling contract at the end of their fixed term
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__rollover_price_currency %}
Currency for rollover_price_amount
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__sku %}
SKU code for the item
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__status %}
Status of the rental contract e.g. active, ended, cancelled
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__store_and_reuse_fee_amount %}
Charged amount to store and reuse this item. We charge this to hold a customer device in our warehouse and redistribute it to a new user.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__store_and_reuse_is_child %}
When a customer does a store and reuse it results in multiple rental contracts for one contract. The first rental contract is the original rental, then theres another rental contract for placing it into storage, and another for sending it out to another user. If an item is stored and reused multiple times then we get even more rental contracts for the same initial contract. This field tells us whether any rental contract before this one was a store and reuse, EXCEPT if this is the first store and reuse in the chain.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__store_and_reuse_status %}
If a store and reused rental contract what is its current status eg at warehouse
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__storefront_fee %}
We charge a storefront fee on rental orders. This is included in price_amount.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__terms_and_conditions_name %}
Which version of the legal terms and conditions this contract falls under. Main thing to know is that Bundled is v3 and below, unbundled is v4 and above.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__unit_price_amount %}
Mid step in computing the price, this is base_price_amount * country_multiplier
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__user_country_code %}
Country code of the users declared location, not necessarily shipping address
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__user_country_name %}
Country name of the users declared location, not necessarily shipping address
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__user_region %}
Region name of the users declared location, not necessarily shipping address
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__user_region_is_core %}
Whether the users declared address is in a core country
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__variant_style %}
Style of the variant bought. This describes how the variant is different from the produce, e.g. product might be a laptop name, variant would be a specific spec.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__was_ended_early %}
Whether this rental contract was ended early.
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__billing_end_date %}
Last billing date for the rental contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__billing_start_date %}
First billing date for the rental contract
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__contract_created_at %}
Timestamp the contract was created in the system
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__contract_created_date %}
Date the contract was created in the system
{% enddocs %}

{% docs stg_hofy_s3__rental_contracts__created_date %}
Date the rental contract was created in the system, different from contract_created_date because one contract can have multiple rental contracts spaced out over time.
{% enddocs %}


