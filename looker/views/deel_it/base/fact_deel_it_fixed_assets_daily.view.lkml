view: fact_deel_it_fixed_assets_daily {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_fixed_assets_daily
   -- if prod -- analytics.deel_it.fact_deel_it_fixed_assets_daily
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Daily view of Deel IT's fixed assets. These are all the assets that Deel IT owns, irrespective of where they are. We attribute them to our three business entities (UK, US, EU) and store their initial value (typically what we paid to buy them) and what we state their current value to be based on depreciation curves computed in the platform backend and posted to Netsuite.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: fixed_asset_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.fixed_asset_id ;;
    description: "Accountancy ID for the fixed asset associated with the item"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "Hofy legal entity that owns the item"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Item Depreciation ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Item depreciation ID"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "UUID for the item associated with the fixed asset"
  }

  dimension: fixed_asset_type {
    type: string
    group_label: "Asset"
    sql: ${TABLE}.fixed_asset_type ;;
    description: "Type of fixed asset"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy legal entity that owns the item"
  }

  dimension: initial_cost_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_currency ;;
    description: "Currency for initial_cost"
  }

  dimension: item_current_location_country_code {
    type: string
    group_label: "Location"
    sql: ${TABLE}.item_current_location_country_code ;;
    description: "Country code for the items current location"
  }

  dimension: item_current_location_state_name {
    type: string
    group_label: "Location"
    sql: ${TABLE}.item_current_location_state_name ;;
    description: "US State name for the items current location"
  }

  dimension: net_book_value_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.net_book_value_currency ;;
    description: "Currency for net_book_value"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Asset"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category for the item"
  }

  dimension: product_brand_top_20 {
    type: string
    group_label: "Asset"
    sql: ${TABLE}.product_brand_top_20 ;;
    description: "Brand of the item restricted to top 20 brands by value"
  }

  dimension: value_at_activation_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.value_at_activation_currency ;;
    description: "Currency for value_at_activation"
  }

  dimension: initial_cost_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_amount ;;
    description: "How much the item was initial worth at point of purchase"
  }

  dimension: initial_cost_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_amount_gbp ;;
    description: "How much the item was initial worth at point of purchase (GBP)"
  }

  dimension: net_book_value_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.net_book_value_amount ;;
    description: "What we currently think the asset is worth as Net Book Value"
  }

  dimension: net_book_value_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.net_book_value_amount_gbp ;;
    description: "What we currently think the asset is worth as Net Book Value (GBP)"
  }

  dimension: value_at_activation_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.value_at_activation_amount ;;
    description: "Estimated item value when it was first sent to a user"
  }

  dimension: value_at_activation_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.value_at_activation_amount_gbp ;;
    description: "Estimated item value when it was first sent to a user (GBP)"
  }

  dimension: is_item_currently_with_user {
    type: yesno
    group_label: "Location"
    sql: ${TABLE}.is_item_currently_with_user ;;
    description: "Whether the item is currently with a user"
  }

  dimension: is_last_day_of_month {
    type: yesno
    sql: ${TABLE}.is_last_day_of_month ;;
    description: "Whether this date_day is the last day of the month. Used in the visualization layer."
  }

  dimension_group: calculated_at {
    type: time
    label: "Calculated "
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
    sql: ${TABLE}.calculated_at ;;
    description: "When the fixed asset value was calculated"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Asset"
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
    description: "When the fixed asset was created"
  }

  dimension_group: date_day {
    type: time
    label: "Calendar "
    group_label: "Asset"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
    description: "Date on which we're reporing the assets value"
  }

  dimension_group: disposed_at {
    type: time
    label: "Disposed "
    group_label: "Asset"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.disposed_at ;;
    description: "When the asset was disposed of"
  }

  dimension_group: last_delivered_on {
    type: time
    label: "Last Delivered "
    group_label: "Asset"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_delivered_on ;;
    description: "When this item was last delivered to a user"
  }

#}

}

