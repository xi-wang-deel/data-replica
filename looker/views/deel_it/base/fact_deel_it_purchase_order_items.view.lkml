view: fact_deel_it_purchase_order_items {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_purchase_order_items
   -- if prod -- analytics.deel_it.fact_deel_it_purchase_order_items
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Items orders with each purchase order. Purchase orders are when Deel IT buys something from a supplier either to add to our inventory or to ship directly to one of our customers. Used by procurement team to track inbound inventory for stock level management.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for the hofy legal entity that is procuring the item"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Purchase Order Item ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary Key, identifier for the procurement event for this line item"
  }

  dimension: purchase_order_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.purchase_order_id ;;
    description: "Foreign key for the purchase order of which this line item is a member"
  }

  dimension: supplier_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.supplier_id ;;
    description: "Foreign key UUId the for supplier this item is being procured from"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "Foreign key to identify which variant is being procured"
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "Foreign key for the warehouse this item is being procured to"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Procurement"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name for the hofy legal entity that is procuring the item"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category for the item"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item being purchased"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the item being purchased"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the item being purchased"
  }

  dimension: purchase_order_currency {
    type: string
    group_label: "Purchase Order"
    sql: ${TABLE}.purchase_order_currency ;;
    description: "Currency in which the purchase is being made"
  }

  dimension: purchase_order_reference {
    type: string
    group_label: "Purchase Order"
    sql: ${TABLE}.purchase_order_reference ;;
    description: "Free text field to describe the order"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU of the item being procured"
  }

  dimension: status {
    type: string
    group_label: "Purchase Order"
    sql: ${TABLE}.status ;;
    description: "Status of the item being ordered e.g. whether received yet or not"
  }

  dimension: supplier_billing_country_code {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_billing_country_code ;;
    description: "Country code for the suppliers billing address"
  }

  dimension: supplier_billing_country_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_billing_country_name ;;
    description: "Country name for the suppliers billing address"
  }

  dimension: supplier_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the supplier"
  }

  dimension: supplier_name_top_20 {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_name_top_20 ;;
    description: "Name of the supplier limited to top 20 for use in the visualisation layer"
  }

  dimension: variant_style {
    type: string
    group_label: "Item"
    sql: ${TABLE}.variant_style ;;
    description: "Style of the variant, explains how it is different from the product type. E.g. with laptops it might be a keyboard variant."
  }

  dimension: warehouse_country_code {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_code ;;
    description: "Country code of the warehouse the item is being procured to"
  }

  dimension: warehouse_country_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_name ;;
    description: "Country name of the warehouse the item is being procured to"
  }

  dimension: warehouse_country_region {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_region ;;
    description: "Region name of the warehouse the item is being procured to"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse the item is being procured to"
  }

  dimension: warranty {
    type: number
    group_label: "Item"
    sql: ${TABLE}.warranty ;;
    description: "Warranty status of the items being procured"
  }

  dimension: price_amount {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.price_amount ;;
    description: "Total price of buying this line item exc tax. If quantity is more than 1 then price_amount = unit_price_amount * quantity"
  }

  dimension: price_amount_usd {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.price_amount_usd ;;
    description: "Total price of buying this line item exc tax. If quantity is more than 1 then price_amount = unit_price_amount * quantity but in USD"
  }

  dimension: quantity {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.quantity ;;
    description: "Quantity of items being procured"
  }

  dimension: received_quantity {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.received_quantity ;;
    description: "Actual number of items received. Different from quantity e.g. when the supplier had insufficient stock or sent the wrong number in error."
  }

  dimension: unit_price_amount {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.unit_price_amount ;;
    description: "Unit price of the item, per unit"
  }

  dimension: unit_price_amount_usd {
    type: number
    group_label: "Purchase Order"
    sql: ${TABLE}.unit_price_amount_usd ;;
    description: "Unit price of the item, per unit, in USD"
  }

  dimension: is_dropship {
    type: yesno
    group_label: "Purchase Order"
    sql: ${TABLE}.is_dropship ;;
    description: "Whether the item is being procured as drop ship, in which case it will go straight to the customer. Happens mostly in countries where we don't have a warehouse and only do small volumes."
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether this item is being procured to one of the 3 warehouses hofy runs directly"
  }

  dimension: is_warehouse_in_core_country {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_warehouse_in_core_country ;;
    description: "Whether the warehouse being procured to is in a core country"
  }

  dimension: receipt_status {
    type: string
    group_label: "Purchase Order"
    sql: ${TABLE}.receipt_status ;;
    description: "The status of the purchase order and whether its been received, returned etc. "
  }

  dimension_group: estimated_receive_on {
    type: time
    label: "Estimated Receive"
    group_label: "Purchase Order"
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
    description: "Date the supplier said we should receive the item"
  }

  dimension_group: ordered_on {
    type: time
    label: "Order"
    group_label: "Purchase Order"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ordered_on ;;
    description: "Date we placed the order with the supplier"
  }

#}

}

