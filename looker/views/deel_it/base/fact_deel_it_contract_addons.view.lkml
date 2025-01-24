view: fact_deel_it_contract_addons {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_contract_addons
   -- if prod -- analytics.deel_it.fact_deel_it_contract_addons
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Contract addons are addon packs that customers can buy alongside rental or purchase contracts to add enhanced services and warranty. This can include repairs, replacement on failure, loaner laptops and extended warranties. These only exist for non default options - all purchases come with 1 year warranty by default and do not generate a contract addon record. Addons are linked back to rental and purchase contracts through their respective foreign keys.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: addon_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.addon_id ;;
    description: "Foreign Key for the addons table. Contract addons are the bought instances of addons, while the addons type lists the addon types (the dimension)"
  }

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id ;;
    description: "UUID for the billing entity buying the contract addon"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Foreign key for the contract for which this addon was bought. Addons can only be bought for contracts, they cannot be stand alone."
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for the hofy subsidiary from which the addon was bought."
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Contract Addon ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary Key. Each row is one contract addon bought by one user for one contract."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Organization buying the addon"
  }

  dimension: purchase_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.purchase_contract_id ;;
    description: "If addon was for a purchase contract, give its UUID"
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "If addon was for a rental contract, give its UUID"
  }

  dimension: addon_name {
    type: string
    group_label: "Addon"
    sql: ${TABLE}.addon_name ;;
    description: "Name of the addon e.g. Service 1 Year"
  }

  dimension: addon_type {
    type: string
    group_label: "Addon"
    sql: ${TABLE}.addon_type ;;
    description: "Type of addon, can be service or warranty"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Name for the billing entity buying the contract addon"
  }

  dimension: country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.country_code ;;
    description: "Country code of the user buying the addon"
  }

  dimension: country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.country_name ;;
    description: "Country name of the user buying the addon"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy subsidiary from which the addon was bought"
  }

  dimension: organization_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization buying this addon"
  }

  dimension: payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.payment_schema ;;
    description: "How the customer will pay for the addon (upfront, annual, monthly)"
  }

  dimension: price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.price_currency ;;
    description: "Current in which the price is stored"
  }

  dimension: region {
    type: string
    group_label: "User"
    sql: ${TABLE}.region ;;
    description: "Region of the user buying the addon"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current addon status (active, cancelled)"
  }

  dimension: total_contract_current_value_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_value_currency ;;
    description: "Currency code for total_contract_current_value_amount"
  }

  dimension: total_contract_initial_value_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_value_currency ;;
    description: "Currency value for total_contract_initial_value_amount"
  }

  dimension: custom_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.custom_discount ;;
    description: "Percentage discount given to the customer when buying this addon"
  }

  dimension: custom_discount_value_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.custom_discount_value_amount ;;
    description: "Currency amount of discount given to the customer when buying this addon"
  }

  dimension: duration {
    type: number
    group_label: "Addon"
    sql: ${TABLE}.duration ;;
    description: "Duration of the addon in months today (can be updated post purchase)"
  }

  dimension: initial_duration {
    type: number
    group_label: "Addon"
    sql: ${TABLE}.initial_duration ;;
    description: "Duration of the addon in months at point of purchase (can be updated by later contractual changes)"
  }

  dimension: list_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.list_price ;;
    description: "List price for the addon before any discounts"
  }

  dimension: monthly_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.monthly_price_amount ;;
    description: "Monthly price we'll charge for this addon"
  }

  dimension: payment_schema_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.payment_schema_discount ;;
    description: "Percentage discount given to the customer in return for favourable payment schema. We give biggest discount if they pay upfront."
  }

  dimension: tcv {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.tcv ;;
    description: "Booked TCV for the addon. This is the total revenue we expect to earn over its lifetime."
  }

  dimension: total_contract_current_value_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_value_amount ;;
    description: "Current value for total revenue we expect to earn from this addon (same as TCV)"
  }

  dimension: total_contract_current_value_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_value_gbp ;;
    description: "Current value in GBP for total revenue we expect to earn from this addon (not same as TCV)"
  }

  dimension: total_contract_current_value_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_current_value_usd ;;
    description: "Current value in USD for total revenue we expect to earn from this addon (same as TCV)"
  }

  dimension: total_contract_initial_value_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_value_amount ;;
    description: "Initial value for total revenue we expect to earn from this addon before any contract changes (same as TCV)"
  }

  dimension: total_contract_initial_value_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_value_gbp ;;
    description: "Initial value in GBP for total revenue we expect to earn from this addon before any contract changes (same as TCV)"
  }

  dimension: total_contract_initial_value_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_contract_initial_value_usd ;;
    description: "Initial value in USD for total revenue we expect to earn from this addon before any contract changes (same as TCV)"
  }

  dimension: total_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_discount ;;
    description: "Total discount in currency of price_currency give for this addon"
  }

  dimension: is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.is_core ;;
    description: "Whether the customer buying the addon is in a Core Country"
  }

  dimension: is_loaner_addon {
    type: yesno
    group_label: "Addon"
    sql: ${TABLE}.is_loaner_addon ;;
    description: "Whether this addon includes the loaner service"
  }

  dimension: is_premium {
    type: yesno
    group_label: "Addon"
    sql: ${TABLE}.is_premium ;;
    description: "Whether the addon qualifies as premium"
  }

  dimension_group: active_on {
    type: time
    label: "Active On "
    group_label: "Addon"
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
    description: "Date the addon became active i.e. the coverage started"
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
    description: "The date we'll stop billing for this addon"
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
    description: "The date we'll start billing for this addon"
  }

  dimension_group: created_date {
    type: time
    label: "Created "
    group_label: "Addon"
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
    description: "System date for when the record was first created"
  }

#}

}

