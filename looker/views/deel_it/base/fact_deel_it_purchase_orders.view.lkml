view: fact_deel_it_purchase_orders {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_purchase_orders
   -- if prod -- analytics.deel_it.fact_deel_it_purchase_orders
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Purchase orders are when Deel IT buys something from one of our suppliers either to hold in stock or ship directly to a customer. Used by procurement team to track inbound for stock levels.';;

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
    label: "Purchase Order ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key, UUID for the purchase order"
  }

  dimension: supplier_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.supplier_id ;;
    description: "Foreign key UUId the for supplier this item is being procured from"
  }

  dimension: to_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.to_warehouse_id ;;
    description: "Foreign key for the warehouse this item is being procured to"
  }

  dimension: handling_cost_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.handling_cost_currency ;;
    description: "Currency for handling_cost"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name for the hofy legal entity that is procuring the item"
  }

  dimension: purchase_order_reference {
    type: string
    group_label: "Purchase Order"
    sql: ${TABLE}.purchase_order_reference ;;
    description: "Free text reference for the order"
  }

  dimension: shipment_from_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_from_type ;;
    description: "The shipment type of the supplier, should always be supplier or null"
  }

  dimension: shipment_to_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_to_type ;;
    description: "Shipment to type. Null if our warehouse, user if a dropship."
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Whether the order is delivery (to our warehouse) or dropship (direct to customer)"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Overall status of the order e.g. cancelled, completed"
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

  dimension: total_net_price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.total_net_price_currency ;;
    description: "Currency for total_net_price"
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

  dimension: handling_cost_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.handling_cost_amount ;;
    description: "Total cost to deliver the order"
  }

  dimension: handling_cost_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.handling_cost_amount_gbp ;;
    description: "Total cost to deliver the order in GBP"
  }

  dimension: handling_cost_amount_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.handling_cost_amount_usd ;;
    description: "Total cost to deliver the order in USD"
  }

  dimension: processing_time {
    type: number
    group_label: "Processing"
    sql: ${TABLE}.processing_time ;;
    description: "Number of days we expect the supplier to take before they dispatch the order to us"
  }

  dimension: total_net_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_net_price_amount ;;
    description: "Total net price of the order account for handling and tax"
  }

  dimension: total_net_price_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_net_price_amount_gbp ;;
    description: "Total net price of the order account for handling and tax in GBP"
  }

  dimension: total_net_price_amount_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.total_net_price_amount_usd ;;
    description: "Total net price of the order account for handling and tax in USD"
  }

  dimension: has_at_least_one_device {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.has_at_least_one_device ;;
    description: "Whether this order contains at least one device (e.g. laptop)"
  }

  dimension: is_dropship {
    type: yesno
    group_label: "Shipment"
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

  dimension_group: approved_at {
    type: time
    label: "Approved "
    group_label: "Processing"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.approved_at ;;
    description: "Date the purchase order was approved by the hofy team"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Processing"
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
    description: "Date the purchase order was created in the system"
  }

  dimension: declined_at {
    type: string
    label: "Declined "
    group_label: "Processing"
    sql: ${TABLE}.declined_at ;;
    description: "Date the purchase order was declined by the hofy team"
  }

  dimension: delivery_time {
    type: number
    label: "Delivery "
    group_label: "Shipment"
    sql: ${TABLE}.delivery_time ;;
    description: "Number of days we expect till this order is delivered"
  }

  dimension_group: estimated_receive_on {
    type: time
    label: "Estimated Receive "
    group_label: "Shipment"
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
    label: "Order "
    group_label: "Processing"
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

  dimension_group: pending_receipt_on {
    type: time
    label: "Pending Receipt "
    group_label: "Shipment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.pending_receipt_on ;;
    description: "Date when the supplier acknowledged receipt of the order"
  }

  dimension_group: shipment_booked_on {
    type: time
    label: "Shipment Booked "
    group_label: "Shipment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_booked_on ;;
    description: "Date the shipment to bring the items to us was booked"
  }

  dimension_group: shipment_completed_on {
    type: time
    label: "Shipment Completed "
    group_label: "Shipment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_completed_on ;;
    description: "Date the order arrived at our warehouse (delivery) or the customer (dropship)"
  }

  dimension_group: shipment_with_courier_on {
    type: time
    label: "Shipment With Courier "
    group_label: "Shipment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_with_courier_on ;;
    description: "Date the courier picked up the shipment"
  }

#}

}

