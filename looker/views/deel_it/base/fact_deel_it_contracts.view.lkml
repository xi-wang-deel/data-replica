view: fact_deel_it_contracts {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_contracts
   -- if prod -- analytics.deel_it.fact_deel_it_contracts
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'The primary table for information about the Deel IT equipment business. When a customer books a (1) rental, (2) purchase or (3) management contract we create a single contract record. We update this record over time to be the master representation of that contract in its present state. We add metadata and aggregation columns to this table to allow our account managers to support customer queries that cant be answered with the admin panel.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id ;;
    description: "UUID for the legal entity buying the contract"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for hofys legal entity that is supplying the contract"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Contract ID (PK)"
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.id ;;
    description: "Primary Key UUID for the contract"
  }

  dimension: latest_assignment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_id ;;
    description: "Latest assignment UUID associated with the contract. Purchases only usually have one assignment, rentals can have multiple."
  }

  dimension: latest_assignment_item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_item_id ;;
    description: "UUID of the item most recently assigned to this contract"
  }

  dimension: latest_assignment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.latest_assignment_public_id ;;
    description: "Public ID for the latest assignment as shown on admin"
  }

  dimension: latest_assignment_user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_assignment_user_id ;;
    description: "UUID for the user for whom this contract was most recently assigned. It is unusual for user_id to change mid contract."
  }

  dimension: main_item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.main_item_id ;;
    description: "The main item used to fulfil this contract. Similar to latest_assignment_item_id except that main_item_id is not always updated for rental contracts in several flows e.g. when a loaner is issued."
  }

  dimension: main_rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.main_rental_contract_id ;;
    description: "If a rental contract, what is the ID of the current live rental contract ignoring cancelled contracts, loaners etc."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "UUID for the organization buying the contract"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public ID for the contract as shown on the admin panel"
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.user_id ;;
    description: "UUID for the user taking out this contract"
  }

  dimension: term_and_condition_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.term_and_condition_id ;;
    description: "Foreign key for the terms and conditions under which this contract is governed"
  }

  dimension: account_executive_owner {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.account_executive_owner ;;
    description: "Account exec from the sales team that owns the relationship with the organization buying this contract. NEEDS UPDATING POST SALESFORCE MERGER: https://hofy2.atlassian.net/browse/HOF-11887"
  }

  dimension: billing_entity_country_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_country_name ;;
    description: "Country name where the legal entity buying the contract is based"
  }

  dimension: billing_entity_default_country_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_default_country_name ;;
    description: "Country name where the default legal entity buying the contract is based. This is different from the billing entity - organizations have multiple billing entities, and contract are bought by billing entities, but organizations also have to specify their DEFAULT billing entity. You can this of this as the organizations global HQ location."
  }

  dimension: billing_entity_default_country_region {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_default_country_region ;;
    description: "Region name where the default legal entity buying the contract is based. This is different from the billing entity - organizations have multiple billing entities, and contract are bought by billing entities, but organizations also have to specify their DEFAULT billing entity. You can this of this as the organizations global HQ location."
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Name of the legal entity buying the contract"
  }

  dimension: billing_entity_region {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_region ;;
    description: "Region name where the legal entity buying the contract is based"
  }

  dimension: budget_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.budget_currency ;;
    description: "Currency for budget_amount"
  }

  dimension: budget_from_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.budget_from_currency ;;
    description: "Original currency in which the budget is held"
  }

  dimension: bundle_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.bundle_type ;;
    description: "Whether contract was bundled or unbundled. Bundled is a historic type that we dont use anymore. Customer used to just buy a contract with service and warranty included, but to be more flexible we now offer all contract UNBUNDLED so they have more choice. Because contracts can run for up to three years these will be with us for a while."
  }

  dimension: contract_addons_tcv_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.contract_addons_tcv_currency ;;
    description: "Currency for contract_addons_tcv"
  }

  dimension: contract_end_option {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_end_option ;;
    description: "Current option configured for end of contract. With rentals that can either return the item to us, extend the contract or pay a fixed fee to buy the device."
  }

  dimension: contract_extend_option {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_extend_option ;;
    description: "Curent option configured for end of contract. If they have chosen to extend the contract then do they want a new rental (i.e. new device) or keep the existing device and more onto a rolling contract."
  }

  dimension: contract_status {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_status ;;
    description: "Current status of the contract can be active, purchased, pending, cancelled or ended."
  }

  dimension: contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_type ;;
    description: "Whether the contract is a rental, purchase or management contract"
  }

  dimension: customer_acquisition_channel_l1 {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.customer_acquisition_channel_l1 ;;
    description: "How we acquired this customer organization. Can be Inbound, Outbound, Partner or API"
  }

  dimension: customer_success_owner {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.customer_success_owner ;;
    description: "From salesforce, which CS team member looks after this customer."
  }

  dimension: end_of_contract_cancellation_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_cancellation_fee_currency ;;
    description: "Currency for the end_of_contract_cancellation_fee"
  }

  dimension: end_of_contract_purchase_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_purchase_fee_currency ;;
    description: "Currency for end_of_contract_purchase_fee"
  }

  dimension: executed_contract_end_option {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.executed_contract_end_option ;;
    description: "If they executed on an end of contract option already, which one did they chose"
  }

  dimension: first_invoice_reference {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.first_invoice_reference ;;
    description: "Reference string for the first invoice"
  }

  dimension: hofy_account_owner {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.hofy_account_owner ;;
    description: "From salesforce the name of the Sales team that owns the account"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy legal entity from which the contract was bought"
  }

  dimension: latest_assignment_item_ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_item_ownership ;;
    description: "Who owns the device currently assigned, Hofy or the customer"
  }

  dimension: latest_assignment_item_serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_item_serial_number ;;
    description: "Serial number for the item currently assigned"
  }

  dimension: latest_assignment_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_status ;;
    description: "Status of the latest assignment (e.g. with user or not)"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Custom field from procurement to indicate custom devices"
  }

  dimension: onboarding_specialist_owner {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.onboarding_specialist_owner ;;
    description: "Name of the onboarding specialist assigned to this customer if there is on"
  }

  dimension: onboarding_status {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.onboarding_status ;;
    description: "Onboarding status of this organization"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization buying this contract"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category for the item in this contract"
  }

  dimension: parent_product_category_group {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category_group ;;
    description: "Parent product category group for the item in this contract. This split everything into either devices or not devices."
  }

  dimension: payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.payment_schema ;;
    description: "How the customer has chosen to pay for this contract."
  }

  dimension: price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.price_currency ;;
    description: "Currency for price_amount"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the product ordered"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the product ordered"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product ordered"
  }

  dimension: product_operating_system {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_operating_system ;;
    description: "Operating system of the product ordered (null if not relevant)"
  }

  dimension: product_tier {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_tier ;;
    description: "Tier of the product ordered - low, medium or high. High is like premium Apple laptops, low is like cheap third party windows machine."
  }

  dimension: rental_price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.rental_price_currency ;;
    description: "Currency for rental_price_amoun"
  }

  dimension: rollover_price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.rollover_price_currency ;;
    description: "Currency for the rollover_price"
  }

  dimension: service_addon_name {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.service_addon_name ;;
    description: "If they took out a service addon, what was it called"
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Type of shipment used to delivery the item - either delivery (from our warehouse) or dropship"
  }

  dimension: shipment_warehouse_country_name {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_warehouse_country_name ;;
    description: "Country name of the warehouse that shipped the item"
  }

  dimension: shipment_warehouse_country_region {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_warehouse_country_region ;;
    description: "Region name of the warehouse that shipped the item"
  }

  dimension: shipment_warehouse_name {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_warehouse_name ;;
    description: "Name of the warehouse that shipped the item"
  }

  dimension: shipment_warehouse_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_warehouse_type ;;
    description: "Type of the warehouse that shipped the item - hofy main, hofy partner or dropship"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the item"
  }

  dimension: supplier_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the company that deel it bought the item from"
  }

  dimension: supplier_name_top_20 {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name_top_20 ;;
    description: "Name of the company that deel it bought the item from, overwritten with Other if not in top 20 by value. Used in visualisation layer."
  }

  dimension: term_and_condition_name {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.term_and_condition_name ;;
    description: "Name of the terms and conditions under which this contract was taken out."
  }

  dimension: total_contract_tcv_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_contract_tcv_currency ;;
    description: "Currency for total_contract_tcv_amount"
  }

  dimension: total_equipment_currenct_tcv_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_equipment_currenct_tcv_currency ;;
    description: "Currency for total_equipment_current_tcv"
  }

  dimension: total_equipment_initial_tcv_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_equipment_initial_tcv_currency ;;
    description: "Currency for total_equipment_initial_tcv_amount"
  }

  dimension: user_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_country_code ;;
    description: "Country code of the users declared address"
  }

  dimension: user_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_country_name ;;
    description: "Country name of the users declared address"
  }

  dimension: user_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_region ;;
    description: "Region name of the users declared address"
  }

  dimension: variant_price_rrp_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.variant_price_rrp_currency ;;
    description: "Currency for the variant_price_rrp_amount"
  }

  dimension: variant_style {
    type: string
    group_label: "Item"
    sql: ${TABLE}.variant_style ;;
    description: "Style of the variant. E.g. denotes laptops with different keyboard layouts."
  }

  dimension: warranty_addon_name {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.warranty_addon_name ;;
    description: "If the contract includes a warranty, what is the name of the warranty"
  }

  dimension: base_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.base_price_amount ;;
    description: "This is the base price for the item contract. To get to a price we show the customer we take base price then multiply it by the country multiplier and then by the customer organization discount multiplier."
  }

  dimension: budget_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_amount ;;
    description: "Remaining budget for the user / org when buying this contract"
  }

  dimension: budget_exchange_rate {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_exchange_rate ;;
    description: "Exchange rate used in computing the budget amount"
  }

  dimension: budget_used {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_used ;;
    description: "Amount of budget used by the user / org when buying this contract"
  }

  dimension: country_multiplier {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.country_multiplier ;;
    description: "Country multiplier used to compute the contract price."
  }

  dimension: end_of_contract_cancellation_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_cancellation_fee_amount ;;
    description: "Given that they have ended the contract what did we charge them"
  }

  dimension: end_of_contract_purchase_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.end_of_contract_purchase_fee_amount ;;
    description: "Given that they have bought out the contract, what did we charge them"
  }

  dimension: expected_early_cancellation_fee {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.expected_early_cancellation_fee ;;
    description: "If they chose to end the contract today, what would be the cancellation fee"
  }

  dimension: expected_end_of_contract_purchase_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.expected_end_of_contract_purchase_price ;;
    description: "If they chose to buy out the contract today and keep the device what would the price be"
  }

  dimension: initial_rental_term {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.initial_rental_term ;;
    description: "If a rental contract, what was the initial term in months"
  }

  dimension: initial_term {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.initial_term ;;
    description: "If a rental contract, what was the initial term in months"
  }

  dimension: remaining_months {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.remaining_months ;;
    description: "How many months are currently left on this contract. Used by the account team to identify contracts ending soon."
  }

  dimension: rental_contract_length {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.rental_contract_length ;;
    description: "The actual length of the rental contract updated to reflect post order contract changes."
  }

  dimension: rental_lost_months {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.rental_lost_months ;;
    description: "If the rental contract was ended early, how many months were left to run"
  }

  dimension: rental_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.rental_price_amount ;;
    description: "Monthly rental price (null if not rental)"
  }

  dimension: rollover_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.rollover_price ;;
    description: "If the customer choses to rollover the rental contract, what would the new monthly price be"
  }

  dimension: service_contract_addons_current_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.service_contract_addons_current_tcv_amount ;;
    description: "If they took out a service addon, what is the current estimate of total tcv"
  }

  dimension: service_contract_addons_initial_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.service_contract_addons_initial_tcv_amount ;;
    description: "If they took out a service addon, what was the original estimate of total tcv"
  }

  dimension: service_contract_duration {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.service_contract_duration ;;
    description: "Duration in months of the service addon"
  }

  dimension: storefront_fee {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.storefront_fee ;;
    description: "Storefront fee as a percentage uplift used to compute the pricing"
  }

  dimension: total_contract_current_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_tcv_amount ;;
    description: "Current value of TCV from this contract in total"
  }

  dimension: total_contract_current_tcv_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_tcv_gbp ;;
    description: "Current value in GBP of TCV from this contract in total"
  }

  dimension: total_contract_initial_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_tcv_amount ;;
    description: "Initial value of TCV from this contract before any later adjustements"
  }

  dimension: total_contract_initial_tcv_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_tcv_gbp ;;
    description: "Initial value in GBP of TCV from this contract before any later adjustements"
  }

  dimension: total_equipment_current_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_equipment_current_tcv_amount ;;
    description: "Current value for TCV for this contract just for the equipment (so excluding addons)"
  }

  dimension: total_equipment_initial_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_equipment_initial_tcv_amount ;;
    description: "Initial value for TCV for this contract just for the equipment (so excluding addons)"
  }

  dimension: variant_price_rrp_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.variant_price_rrp_amount ;;
    description: "RRP for the item the user bought"
  }

  dimension: variant_price_rrp_eur {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.variant_price_rrp_eur ;;
    description: "RRP for the item in EUR"
  }

  dimension: variant_price_rrp_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.variant_price_rrp_gbp ;;
    description: "RRP for the item in GBP"
  }

  dimension: variant_price_rrp_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.variant_price_rrp_usd ;;
    description: "RRP for the item in USD"
  }

  dimension: warranty_contract_addons_current_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.warranty_contract_addons_current_tcv_amount ;;
    description: "Current TCV contribution from the warranty"
  }

  dimension: warranty_contract_addons_initial_tcv_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.warranty_contract_addons_initial_tcv_amount ;;
    description: "Initial TCV contribution from the warrant"
  }

  dimension: warranty_contract_duration {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.warranty_contract_duration ;;
    description: "Duration in months of the warranty"
  }

  dimension: has_addon {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.has_addon ;;
    description: "Whether this contract has any addons"
  }

  dimension: is_refurbished {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_refurbished ;;
    description: "Whether the contract is for a refurbished device"
  }

  dimension: is_shipment_from_hofy_warehouse {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.is_shipment_from_hofy_warehouse ;;
    description: "Whether the item for this contract was shipped from a hofy or partner warehouse"
  }

  dimension: is_shipment_from_main_hofy_warehouse {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.is_shipment_from_main_hofy_warehouse ;;
    description: "Whether the item for this contract was shipped from a hofy warehouse"
  }

  dimension: is_shipment_warehouse_in_core_country {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.is_shipment_warehouse_in_core_country ;;
    description: "Whether the warehouse shipping the item is in a core country"
  }

  dimension: is_user_country_in_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.is_user_country_in_core ;;
    description: "Whether the user receiving the item is in a core country"
  }

  dimension: latest_assignment_is_loaner {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_is_loaner ;;
    description: "Whether this contract currently has a loaner device assigned"
  }

  dimension: latest_assignment_is_replacement {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.latest_assignment_is_replacement ;;
    description: "Whether this contract currently has a replacement device assigned"
  }

  dimension: service_is_premium {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.service_is_premium ;;
    description: "Whether the service addon was premium"
  }

  dimension: warranty_is_premium {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.warranty_is_premium ;;
    description: "Whether the warranty was premium"
  }

  dimension: was_ended_early {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ended_early ;;
    description: "Whether the contract was ended early"
  }

  dimension: was_ever_assigned {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ever_assigned ;;
    description: "Whether any item was ever assigned to this contract"
  }

  dimension: was_ever_delivered {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ever_delivered ;;
    description: "Whether an item was every delivered for this contract"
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
    description: "Date the contract officially started"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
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
    sql: ${TABLE}.created_at ;;
    description: "System timestamp for when the contract was created, unreliable."
  }

  dimension_group: created_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "System date for when the contract was created, unreliable."
  }

  dimension_group: first_invoice_date {
    type: time
    label: "First Invoice "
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
    sql: ${TABLE}.first_invoice_date ;;
    description: "Date we first invoiced the customer for this contract"
  }

  dimension_group: pending_on {
    type: time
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
    description: "Analogous to order date"
  }

  dimension_group: rental_billing_end_date {
    type: time
    label: "Rental Billing End "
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
    sql: ${TABLE}.rental_billing_end_date ;;
    description: "If rental, the last date when we'll invoice for this contract"
  }

  dimension_group: rental_billing_start_date {
    type: time
    label: "Rental Billing Start "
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
    sql: ${TABLE}.rental_billing_start_date ;;
    description: "If rental, the first date when we'll invoice for this contract"
  }

  dimension_group: rental_contract_ended_on {
    type: time
    label: "Rental Contract Ended "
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
    sql: ${TABLE}.rental_contract_ended_on ;;
    description: "If rental contract, when it ended"
  }

  dimension_group: rental_contract_started_on {
    type: time
    label: "Rental Contract Started "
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
    sql: ${TABLE}.rental_contract_started_on ;;
    description: "When the rental contract started"
  }

  dimension_group: service_billing_end_date {
    type: time
    label: "Service Billing End "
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
    sql: ${TABLE}.service_billing_end_date ;;
    description: "The last date we'll bill the customer for the service addon"
  }

  dimension_group: warranty_billing_end_date {
    type: time
    label: "Warranty Billing End "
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
    sql: ${TABLE}.warranty_billing_end_date ;;
    description: "The last date we'll bill the customer for the warranty addon"
  }

#}

}

