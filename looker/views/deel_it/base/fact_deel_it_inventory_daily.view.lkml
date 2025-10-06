view: fact_deel_it_inventory_daily {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_inventory_daily
   -- if prod -- analytics.deel_it.fact_deel_it_inventory_daily
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Daily view of Deel IT's inventory. Inventory is all the items we currently hold in our warehouses, irrespective of whether we own them or not (indicated by the ownership field). We do not include items that we own but are currently out on lease (for all hofy owner items see fixed assets mart). This table allows to understand the value of the items we are currently hold to say This is how much cash we have locked up in inventory right now.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: assigned_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assigned_warehouse_id ;;
    description: "UUID of the warehouse where the item is currently located"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID of the hofy subsidiary that owns the item"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "UUID for the item id"
  }

  dimension: product_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.product_id ;;
    description: "ID for the product type"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "ID for the variant type"
  }

  dimension: current_value_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.current_value_currency ;;
    description: "Currency for current_value_amount"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Location"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy subsidiary that owns the item"
  }

  dimension: hofy_warehouse_type {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.hofy_warehouse_type ;;
    description: "Whether the warehouse holding the item is managed by hofy or a partner"
  }

  dimension: initial_cost_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_currency ;;
    description: "Currency for initial_cost_amount"
  }

  dimension: item_event_type {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_event_type ;;
    description: "Most recent item event type on this date. Think of this as the most recent thing to happen to this item from an inventory perspective. Examples include revaluation, delivery_shipped,fixed_asset_disposal."
  }

  dimension: item_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_status ;;
    description: "Current item status. If all is well its active, but it can be damaged, under repair or waiting for clearance."
  }

  dimension: latest_item_grade_on_inspection {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_item_grade_on_inspection ;;
    description: "The grade quality of the item according to the latest inspection"
  }

  dimension: location {
    type: string
    group_label: "Location"
    sql: ${TABLE}.location ;;
    description: "Current location of the item - either at_warehouse or with_courier for inventory items"
  }

  dimension: new_vs_used {
    type: string
    group_label: "Item"
    sql: ${TABLE}.new_vs_used ;;
    description: "Whether the item is still new or has been used at least once."
  }

  dimension: ownership {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.ownership ;;
    description: "Who owns the item. Always Hofy for inventory."
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "The items parent_product_category. Useful for asking How much inventory are we holding by category?"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item"
  }

  dimension: product_brand_top_20 {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand_top_20 ;;
    description: "Brand of the item, filtered to top 20"
  }

  dimension: status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.status ;;
    description: "Inventory record status used to understand if the inventory record has been posted."
  }

  dimension: warehouse_country_code {
    type: string
    group_label: "Location"
    sql: ${TABLE}.warehouse_country_code ;;
    description: "Country code for the warehouse where the item is stored"
  }

  dimension: warehouse_country_name {
    type: string
    group_label: "Location"
    sql: ${TABLE}.warehouse_country_name ;;
    description: "Country name for the warehouse where the item is stored"
  }

  dimension: warehouse_country_region {
    type: string
    group_label: "Location"
    sql: ${TABLE}.warehouse_country_region ;;
    description: "Country region for the warehouse where the item is stored"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Location"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse where the item is stored"
  }

  dimension: current_value_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.current_value_amount ;;
    description: "Estimated current value of the item"
  }

  dimension: current_value_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.current_value_amount_gbp ;;
    description: "Estimated current value of the item (GBP)"
  }

  dimension: initial_cost_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_amount ;;
    description: "How much it cost for hofy to procure this item"
  }

  dimension: initial_cost_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.initial_cost_amount_gbp ;;
    description: "How much it cost for hofy to procure this item (GBP)"
  }

  dimension: is_last_day_of_month {
    type: yesno
    label: "Calendar"
    sql: ${TABLE}.is_last_day_of_month ;;
    description: "Whether date_day is the last day of the calendar month, used in the visualisation layer"
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Location"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether the warehouse where the item is located is hofy run and managed"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "The stock keeping unit for the ID. Usually corresponds 1-1 with a variant ID"
  }

  dimension: variant_style {
    type: string
    group_label: "Item"
    sql: ${TABLE}.variant_style;;
    description: "Style of the variant, explains how it is different from the product type. E.g. with laptops it might be a keyboard variant."
  }

  dimension: availability {
    type: string
    group_label: "Item"
    sql: ${TABLE}.availability;
    description: "A set of countries where this item is available"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name;
    description: "Product name for this item"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category;
    description: "The category for the product from which this variant is descended"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code;
    description: "Freehand coding for listing custom configs on the item. Typically used to denote high spec machines with the string CTO."
  }

  dimension: recommended_retail_price_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.recommended_retail_price_amount;
    description: "The stored RRPs for laptops that are typically used for quotations"
  }

  dimension: recommended_retail_price_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.recommended_retail_price_currency;
    description: "The stored RRP currencies for laptops that are typically used for quotations"
  }
  
  dimension: is_active{
    type: yesno
    group_label: "Price"
    sql: ${TABLE}.is_active;
    description: "Boolean indicating if a variant is active in circulation"
  }

  dimension_group: created_at {
    type: time
    group_label: "Item"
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
    description: "Date the inventory record was created by the system, not very meaning full. See date_day."
  }

  dimension_group: date_day {
    type: time
    label: "Inventory "
    group_label: "Calendar"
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
    description: "Date on which this item had this state in the inventory"
  }

  dimension_group: first_shipped_date {
    type: time
    label: "First Shipped "
    group_label: "Item"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_shipped_date ;;
    description: "When the item was first shipped to a user. Null for new items."
  }

#}

}

