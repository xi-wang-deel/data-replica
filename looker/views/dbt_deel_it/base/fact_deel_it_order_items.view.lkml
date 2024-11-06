view: fact_deel_it_order_items {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_order_items
   -- if prod -- analytics.deel_it.fact_deel_it_order_items
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'For an order, what items were ordered. Overlaps a lot with request_items (approved requests become orders). Used for compute order level metrics.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: assignment_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assignment_id ;;
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "UUID for the assignment that fulfils this order"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "UUID for the contract that fulfils this order"
  }

  dimension: delivery_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_address_id ;;
    description: "UUID for the address this order was to be delivered to"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Order Item ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the order item"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.item_id ;;
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "UUID for the item assigned to this order item"
  }

  dimension: order_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.order_id ;;
    description: "UUID for the order of which this order item is a member"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "UUID of the organization being invoiced"
  }

  dimension: service_bundle_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.service_bundle_id ;;
    description: "UUID for the service bundle for which we are invoicing, null if not a service bundle"
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.user_id ;;
    description: "UUID for the user that the order it for"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "UUID for the variant of the item being ordered"
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "UUID for the warehouse from which the ordered item is dispatched"
  }

  dimension: warranty_bundle_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warranty_bundle_id ;;
    description: "UUID for the warranty bundle for which we are invoicing, null if not a service bundle"
  }

  dimension: budget_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.budget_currency ;;
    description: "Currency for budget_amount"
  }

  dimension: order_item_status {
    type: string
    group_label: "Order Item"
    sql: ${TABLE}.order_item_status ;;
    description: "Current status of this order item"
  }

  dimension: order_status {
    type: string
    group_label: "Order Item"
    sql: ${TABLE}.order_status ;;
    description: "Current status of the overall order"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization making the order"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category of the item ordered"
  }

  dimension: payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.payment_schema ;;
    description: "Payment schema used for this item e.g. upfront, annual, monthly"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item ordered"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the item ordered"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product ordered"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU of the item ordered"
  }

  dimension: to_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.to_country_code ;;
    description: "Country code for the address this item was ordered to"
  }

  dimension: to_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.to_country_name ;;
    description: "Country name for the address this item was ordered to"
  }

  dimension: to_country_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.to_country_region ;;
    description: "Region name for the address this item was ordered to"
  }

  dimension: warehouse_country_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_name ;;
    description: "Country name of the warehouse from which the item was dispatched"
  }

  dimension: warehouse_country_region {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_region ;;
    description: "Region name of the warehouse from which the item was dispatched"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse from which the item was dispatched"
  }

  dimension: budget_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_amount ;;
    description: "Budget used to make this order"
  }

  dimension: budget_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_amount_gbp ;;
    description: "Budget used to make this order in GBP"
  }

  dimension: custom_sourcing_fee_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.custom_sourcing_fee_gbp ;;
    description: "If it was a custom sourced item this gives how much we charged for customer sourcing in GBP"
  }

  dimension: organization_approved_order_sequence {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_approved_order_sequence ;;
    description: "Integer sequence giving the number of orders placed by this organization up till this order, e.g. if this was the orgs Nth order."
  }

  dimension: organization_user_first_order_sequence {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_user_first_order_sequence ;;
    description: "Integer sequence giving the number of orders placed by this user up till this order including both approved and unapproved orders, e.g. if this was the users Nth order."
  }

  dimension: tcv_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.tcv_gbp ;;
    description: "TCV booked for this order item in GBP"
  }

  dimension: user_approved_order_sequence {
    type: number
    group_label: "User"
    sql: ${TABLE}.user_approved_order_sequence ;;
    description: "Integer sequence giving the number of orders placed by this user up till this order only including approved orders, e.g. if this was the users Nth order."
  }

  dimension: express_delivery_requested {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.express_delivery_requested ;;
    description: "Whether the user requested express delivery"
  }

  dimension: is_approved {
    type: yesno
    group_label: "Order Item"
    sql: ${TABLE}.is_approved ;;
    description: "Whether this item was approved. Always true in order_items. For non approved items see request_items table."
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether the warehouse from which this item was dispatched was a hofy managed warehouse"
  }

  dimension: is_warehouse_in_core_country {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_warehouse_in_core_country ;;
    description: "Whether the warehouse from which this item was dispatched is in a core country"
  }

  dimension: to_country_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.to_country_is_core ;;
    description: "Whether the country this item was ordered to was a core country"
  }

  dimension: was_custom_sourced {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.was_custom_sourced ;;
    description: "Whether this item had to be custom sourced"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Approvals"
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
    description: "Where the system created this entry, same as order date"
  }

  dimension_group: decision_at {
    type: time
    label: "Decision "
    group_label: "Approvals"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.decision_at ;;
    description: "Date the order was approved, either automatically (if configured by the org) or manually by a manager"
  }

  dimension_group: delivered_on {
    type: time
    label: "Delivered "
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
    sql: ${TABLE}.delivered_on ;;
    description: "Date the item was delivered to the user"
  }

  dimension_group: with_courier_on {
    type: time
    label: "With Courier "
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
    sql: ${TABLE}.with_courier_on ;;
    description: "Date the item was picked up by the courier for delivery"
  }

#}

}

