view: fact_deel_it_byod_order_items {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_byod_order_items
   -- if prod -- analytics.deel_it.fact_deel_it_byod_order_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALCAN_SNG' ;;
## Created date:04/03/25;;
## Updated date:07/08/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: byod_order_item_id {
    type: number
    sql: ${TABLE}.byod_order_item_id ;;
    primary_key: yes
    group_label: "IDs"
    description: "Unique ID for each set of items."
  }

  dimension: byod_order_id {
    type: string
    sql: ${TABLE}.byod_order_id ;;
    group_label: "IDs"
    description: "Identifier linking this line item to the Bring Your Own Device (BYOD) order."
  }

  dimension: order_reference {
    type: string
    sql: ${TABLE}.order_reference ;;
    group_label: "Order"
    description: "A customer-facing or external reference identifier for the order."
  }

  dimension: courier_reference {
    type: string
    sql: ${TABLE}.courier_reference ;;
    group_label: "Order"
    description: "The tracking number or reference code provided by the courier service."
  }

  dimension: variant_id {
    type: string
    sql: ${TABLE}.variant_id ;;
    group_label: "Item"
    description: "Unique identifier for the specific product variant"
  }

  dimension: sku {
    type: string
    sql: ${TABLE}.sku ;;
    group_label: "Item"
    description: "Stock Keeping Unit (SKU) identifier for the product variant."
  }

  dimension: warehouse_id {
    type: string
    sql: ${TABLE}.warehouse_id ;;
    group_label: "Warehouse"
    description: "Unique identifier for the warehouse associated with this item/order line."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    group_label: "Organization"
    description: "Unique identifier for the customer organization associated with the order."
  }

  dimension: deel_uuid {
    type: string
    sql: ${TABLE}.deel_uuid ;;
    group_label: "IDs"
    description: "Unique identifier linking this record to a corresponding entity for Deel IT migrated organizations. To be used with is_deel_it_ready if retrieving only fully migrated and synced organizations."
  }

  dimension: storage_fee_currency {
    type: string
    sql: ${TABLE}.storage_fee_currency ;;
    group_label: "Order"
    description: "The currency code (e.g., USD, EUR) for the storage_fee_amount."
  }

  dimension: unit_purchase_price_currency {
    type: string
    sql: ${TABLE}.unit_purchase_price_currency ;;
    group_label: "Item"
    description: "The currency code (e.g., USD, EUR) for the unit_purchase_price_amount."
  }

  dimension: status {
    label: "Order Status"
    type: string
    sql: ${TABLE}.status ;;
    group_label: "Order"
    description: "The current status of this specific order set (completed, cancelled, with courier)"
  }

  dimension: tracking_link {
    type: string
    sql: ${TABLE}.tracking_link ;;
    group_label: "Order"
    description: "A URL link to track the shipment's progress with the courier."
  }

  dimension: variant_style {
    type: string
    sql: ${TABLE}.variant_style ;;
    group_label: "Item"
    description: "Description of the specific style attributes of the variant"
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    group_label: "Item"
    description: "The general name of the product."
  }

  dimension: product_brand {
    type: string
    sql: ${TABLE}.product_brand ;;
    group_label: "Item"
    description: "Brand of the product — Apple, Lenovo etc."
  }

  dimension: product_category {
    type: string
    sql: ${TABLE}.product_category ;;
    group_label: "Item"
    description: "The category the product belongs to (e.g., Laptop, Keyboard etc)."
  }

  dimension: os {
    type: string
    sql: ${TABLE}.os ;;
    group_label: "Item"
    description: "Operating system for the item, null if not applicable"
  }

  dimension: warehouse_name {
    type: string
    sql: ${TABLE}.warehouse_name ;;
    group_label: "Warehouse"
    description: "The human-readable name of the warehouse."
  }

  dimension: warehouse_country_code {
    type: string
    sql: ${TABLE}.warehouse_country_code ;;
    group_label: "Warehouse"
    description: "The 2 letter country code (e.g., US, GB, DE) of the country where the warehouse is located."
  }

  dimension: warehouse_country_name {
    type: string
    sql: ${TABLE}.warehouse_country_name ;;
    group_label: "Warehouse"
    description: "The full country name (e.g., United States, United Kingdom, Germany) of the country where the warehouse is located."
  }

  dimension: warehouse_country_region {
    type: string
    sql: ${TABLE}.warehouse_country_region ;;
    group_label: "Warehouse"
    description: "The geographical or administrative region (e.g., Europe, North America, APAC) where the warehouse is located."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    group_label: "Organization"
    description: "The name of the customer organization."
  }

  dimension: organization_type {
    type: string
    sql: ${TABLE}.organization_type ;;
    group_label: "Organization"
    description: "The classification or type of the customer organization associated with the order."
  }

  dimension: organization_status {
    type: string
    sql: ${TABLE}.organization_status ;;
    group_label: "Organization"
    description: "The current contractual status of the customer organization (e.g., Active, Trial etc.)."
  }

  dimension: storage_fee_amount {
    type: number
    sql: ${TABLE}.storage_fee_amount ;;
    group_label: "Order"
    description: "The calculated amount charged for storing the device."
  }

  dimension: unit_purchase_price_amount {
    type: number
    sql: ${TABLE}.unit_purchase_price_amount ;;
    group_label: "Order"
    description: "The purchase price amount for a single unit of the item."
  }

  dimension: grace_period_in_months {
    type: number
    sql: ${TABLE}.grace_period_in_months ;;
    group_label: "Order"
    description: "The duration (in months) after receipt before storage fees apply."
  }

  dimension: expected_quantity {
    type: number
    sql: ${TABLE}.expected_quantity ;;
    group_label: "Order"
    description: "The total quantity of this item type originally expected in the order."
  }

  dimension: received_quantity {
    type: number
    sql: ${TABLE}.received_quantity ;;
    group_label: "Order"
    description: "The quantity of this item type that has been physically received so far."
  }

  dimension: outstanding_quantity {
    type: number
    sql: ${TABLE}.outstanding_quantity ;;
    group_label: "Order"
    description: "The quantity of this item type still pending receipt (Expected - Received)."
  }

  dimension: is_warehouse_in_core_country {
    type: yesno
    sql: ${TABLE}.is_warehouse_in_core_country ;;
    group_label: "Warehouse"
    description: "Boolean flag indicating if the warehouse is located in one of the company's core operational countries."
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    group_label: "Warehouse"
    description: "Boolean flag indicating if this warehouse is a primary, Hofy-operated facility."
  }

  dimension: is_deel_it_ready {
    type: yesno
    sql: ${TABLE}.is_deel_it_ready ;;
    group_label: "Organization"
    description: "Boolean flag or status indicating Deel IT configuration and sync status."
  }

  dimension: byod_order_public_id { 
    type: string
    sql: ${TABLE}.byod_order_public_id ;;
    group_label: "IDs"
    description: "Public ID corresponding to Hofy admin panel for BYOD orders"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp indicating when this order set was created."
    group_label: "Order"
  }

  dimension_group: completed_at {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp indicating when this order set was fully received or fulfilled."
    group_label: "Order"
  }

  dimension: cancelled_at {
    type: string
    sql: ${TABLE}.cancelled_at ;;
    description: "Timestamp indicating when this order set was cancelled."
    group_label: "Order"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp indicating the last time this record was modified."
    group_label: "Order"
  }

  dimension_group: estimated_receive_on {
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
    sql: ${TABLE}.estimated_receive_on ;;
    description: "The estimated date when the item(s) are expected to be received at the warehouse."
    group_label: "Order"
  }

  dimension_group: partially_received_at {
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
    sql: ${TABLE}.partially_received_at ;;
    description: "Timestamp indicating when the first part of the quantity for this set was received (if applicable)."
    group_label: "Order"
  }

  dimension_group: with_courier_at {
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
    sql: ${TABLE}.with_courier_at ;;
    description: "Timestamp indicating when the shipment containing this item was handed over to the courier."
    group_label: "Order"
  }

  dimension_group: deel_last_updated_at {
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
    sql: ${TABLE}.deel_last_updated_at ;;
    description: "Timestamp indicating the last time synced across Deel IT and Hofy."
    group_label: "Organization"
  }

#}

}
