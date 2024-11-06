view: fact_deel_it_rental_contracts {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_rental_contracts
   -- if prod -- analytics.deel_it.fact_deel_it_rental_contracts
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'When a customer orders a rental, we create a contract of type rental AND a rental contract entry. There can be multiple rental contracts per contract for example when an item is changed / upgraded / decomissioned and replaced, stored, reused and so on. Rental contract chains are linked together by the contract_id and are tightly bound to the platform logic.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id ;;
    description: "Foreign key for the customer legal entity renting the item"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Foreign key for the contract under which this rental is being created"
  }

  dimension: contract_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_public_id ;;
    description: "Public ID for the contract under which this rental is being created as shown in the admin panel"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "The hofy legal entity that is supplying this rental"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Rental Contract ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the rental contract"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "Foreign key for the item originally marked against this rental contract. Can be overriden, see latest_assignment_item_id"
  }

  dimension: latest_assignment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_id ;;
    description: "Foreign key for the most recent assignment attached to this rental contract"
  }

  dimension: latest_assignment_item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_item_id ;;
    description: "Item ID for the most recent assigned item attached to this rental contract. Usually this is the actual item sent by hofy to fulfil the contract but it can also be a loaner or a replacement."
  }

  dimension: latest_assignment_user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_user_id ;;
    description: "Foreign key for the user that most recently had an assignment for this rental contract. Rental contracts can sometime be passed from one user to another."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for the organization placing this contract"
  }

  dimension: original_rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.original_rental_contract_id ;;
    description: "Rental contract id for the first rental contract in a chain. One contract can have multiple rental contracts when the state of the rental contract changes e.g. goes from a fixed term contract to a monthly contract."
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "Foreign key for the variant being rented"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_name ;;
    description: "The name of the legal entity renting the item"
  }

  dimension: bundle_type {
    type: string
    group_label: "Addons"
    sql: ${TABLE}.bundle_type ;;
    description: "Whether this rental was bundled or unbundled. Bundled is a legacy contract type that included service and warranty, recent rentals are mostly unbundled with addons attached as required."
  }

  dimension: contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_type ;;
    description: "Whether the contract is a fixed term rental or rolling monthly"
  }

  dimension: discount_reason {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.discount_reason ;;
    description: "Free text reason for why we gave this discount"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy legal entity that met this contract"
  }

  dimension: latest_assignment_item_ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_item_ownership ;;
    description: "Whether the device currently with the user is owned by hofy or the users organization"
  }

  dimension: latest_assignment_item_serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_item_serial_number ;;
    description: "Serial number of the item currently with the user"
  }

  dimension: latest_assignment_status {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.latest_assignment_status ;;
    description: "Current status of the most recent assigned for this rental. Often with_user but can be collected, deilvery pending, collection_pending and more."
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the customer organization"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category of the rented item"
  }

  dimension: payment_schema {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_schema ;;
    description: "Payment schema for the contract upfront, annual or monthly"
  }

  dimension: price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.price_currency ;;
    description: "Currency for pric_amount"
  }

  dimension: procurement_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.procurement_currency ;;
    description: "Currency for procurement_amount"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the item"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product"
  }

  dimension: resell_price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.resell_price_currency ;;
    description: "Currency for resell_price_amount"
  }

  dimension: rollover_price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.rollover_price_currency ;;
    description: "Currency for rollover_price_amount"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the item"
  }

  dimension: status {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.status ;;
    description: "Status of the rental contract e.g. active, ended, cancelled"
  }

  dimension: store_and_reuse_status {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.store_and_reuse_status ;;
    description: "If a store and reused rental contract what is its current status eg at warehouse"
  }

  dimension: terms_and_conditions_name {
    type: string
    group_label: "Addons"
    sql: ${TABLE}.terms_and_conditions_name ;;
    description: "Which version of the legal terms and conditions this contract falls under. Main thing to know is that Bundled is v3 and below, unbundled is v4 and above."
  }

  dimension: user_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_country_code ;;
    description: "Country code of the users declared location, not necessarily shipping address"
  }

  dimension: user_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_country_name ;;
    description: "Country name of the users declared location, not necessarily shipping address"
  }

  dimension: user_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_region ;;
    description: "Region name of the users declared location, not necessarily shipping address"
  }

  dimension: variant_style {
    type: string
    group_label: "Item"
    sql: ${TABLE}.variant_style ;;
    description: "Style of the variant bought. This describes how the variant is different from the produce, e.g. product might be a laptop name, variant would be a specific spec."
  }

  dimension: base_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.base_price_amount ;;
    description: "The baseline price for the variant (not what we charge the customer)"
  }

  dimension: cancellation_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.cancellation_discount ;;
    description: "If the customer decides to cancel the rental we charge an early cancellation fee of the remaining contract value discounted by this percentage"
  }

  dimension: country_multiplier {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.country_multiplier ;;
    description: "Country specific multiplier used in computing the price we charge the customer. We change country multipliers from time to time - this is the value used at the time the rental was placed."
  }

  dimension: custom_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.custom_discount ;;
    description: "Sometimes we give specific customers discounts, this is the discount applied for this contract"
  }

  dimension: end_of_contract_cancellation_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_cancellation_fee_amount ;;
    description: "Actual value for the end of contract cancellation fee using cancellation_discount. Only not null if the customer has cancelled the contract. Only not null if the customer has cancelled the contract."
  }

  dimension: end_of_contract_purchase_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_purchase_fee_amount ;;
    description: "Actual value for price to buy out the remaining rental contract and own the device. Only not null if the customer has bought out the device."
  }

  dimension: expected_early_cancellation_fee {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.expected_early_cancellation_fee ;;
    description: "Computed value for the end of contract cancellation fee using cancellation_discount"
  }

  dimension: expected_end_of_contract_purchase_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.expected_end_of_contract_purchase_price ;;
    description: "Computed value for price to buy out the remaining rental contract and own the device"
  }

  dimension: fx_rate_to_eur {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.fx_rate_to_eur ;;
    description: "FX rate used to convert price of contract to TCV in EUR"
  }

  dimension: fx_rate_to_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.fx_rate_to_gbp ;;
    description: "FX rate used to convert price of contract to TCV in GBP"
  }

  dimension: fx_rate_to_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.fx_rate_to_usd ;;
    description: "FX rate used to convert price of contract to TCV in USD"
  }

  dimension: initial_rental_term {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.initial_rental_term ;;
    description: "Number of months for which the rental was initially made. Not updated when the contract changes."
  }

  dimension: payment_schema_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.payment_schema_discount ;;
    description: "Discount on the order in return for the chosen payment schema. We give biggest discount for orders paid fully upfront."
  }

  dimension: price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.price_amount ;;
    description: "Price charged to the customer for the initial rental contract"
  }

  dimension: procurement_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.procurement_amount ;;
    description: "Price paid for the item by hofy"
  }

  dimension: remaining_months {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.remaining_months ;;
    description: "Current value for how many months are left on the rental"
  }

  dimension: rental_length {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.rental_length ;;
    description: "Current value for the length of the rental. Different from initial_term when the contract changes."
  }

  dimension: resell_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.resell_price_amount ;;
    description: "Price that hofy resold the item for usually at the end of the contract"
  }

  dimension: rollover_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.rollover_price ;;
    description: "Monthly price for the customer to go onto a monthly rolling contract at the end of their fixed term"
  }

  dimension: store_and_reuse_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.store_and_reuse_fee_amount ;;
    description: "Charged amount to store and reuse this item. We charge this to hold a customer device in our warehouse and redistribute it to a new user."
  }

  dimension: storefront_fee {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.storefront_fee ;;
    description: "We charge a storefront fee on rental orders. This is included in price_amount."
  }

  dimension: unit_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.unit_price_amount ;;
    description: "Mid step in computing the price, this is base_price_amount * country_multiplier"
  }

  dimension: is_main {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.is_main ;;
    description: "Whether this rental contract is the currently active one for the overall contract. As contracts can have more than one rental contract this field allows us to filter just to the latest active rental."
  }

  dimension: is_rental_contract_root {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.is_rental_contract_root ;;
    description: "Whether this rental contract is the first rental contract in the contract chain"
  }

  dimension: latest_assignment_is_loaner {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.latest_assignment_is_loaner ;;
    description: "Whether the device currently with the user is a loaner"
  }

  dimension: latest_assignment_is_replacement {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.latest_assignment_is_replacement ;;
    description: "Whether the device currently with the user is a loaner"
  }

  dimension: store_and_reuse_is_child {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.store_and_reuse_is_child ;;
    description: "When a customer does a store and reuse it results in multiple rental contracts for one contract. The first rental contract is the original rental, then theres another rental contract for placing it into storage, and another for sending it out to another user. If an item is stored and reused multiple times then we get even more rental contracts for the same initial contract. This field tells us whether any rental contract before this one was a store and reuse, EXCEPT if this is the first store and reuse in the chain."
  }

  dimension: user_region_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.user_region_is_core ;;
    description: "Whether the users declared address is in a core country"
  }

  dimension: was_ended_early {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ended_early ;;
    description: "Whether this rental contract was ended early."
  }

  dimension_group: active_on {
    type: time
    label: "Active "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.active_on ;;
    description: "Date the rental became active. Typically this is the day it arrives with the user."
  }

  dimension_group: billing_end_date {
    type: time
    label: "Billing End "
    group_label: "Financial"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_end_date ;;
    description: "Last billing date for the rental contract"
  }

  dimension_group: billing_start_date {
    type: time
    label: "Billing Start "
    group_label: "Financial"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_start_date ;;
    description: "First billing date for the rental contract"
  }

  dimension_group: contract_created_at {
    type: time
    label: "Contract Created "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_created_at ;;
    description: "Timestamp the contract was created in the system"
  }

  dimension_group: ended_on {
    type: time
    label: "Ended "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ended_on ;;
    description: "Date the contract ended, null if still active"
  }

  dimension_group: expected_ended_on {
    type: time
    label: "Expected End "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expected_ended_on ;;
    description: "When we expect the contract to end based on the initial term"
  }

  dimension_group: pending_on {
    type: time
    label: "Pending "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.pending_on ;;
    description: "Date the user placed an order for the rental"
  }

#}

}

