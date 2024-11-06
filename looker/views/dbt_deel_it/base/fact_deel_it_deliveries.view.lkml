view: fact_deel_it_deliveries {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_deliveries
   -- if prod -- analytics.deel_it.fact_deel_it_deliveries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Mart at the grain of item delivery. One row for each item and for each time we attempt to deliver that item. Allows us to track our performance against our On Time Delivery target, noting that we do not count item deliveries where not was_valid_otd_delivery.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: assignment_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assignment_id ;;
    description: "Unique ID for each assignment"
  }

  dimension: assignment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assignment_public_id ;;
    description: "Public ID for the delivery assignment as shown on the admin panel"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "UUID for the contract associated with this delivery"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "UUID for the physical item being delivered"
  }

  dimension: order_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.order_id ;;
    description: "UUID for the Order for this item"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "The organization the user belongs to"
  }

  dimension: partner_organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_organization_id ;;
    description: "If the user's organization was acquired through a partner, the id of that partner"
  }

  dimension: product_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/products/{{value}}/detail](https://admin.app.hofy.com/products/{{value}}/detail)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.product_id ;;
    description: "Hofy id for the product"
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "If a rental contract this links to `fct_rental_contracts.id`"
  }

  dimension: shipment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/shipment/{{value}}/details](https://admin.app.hofy.com/assignments/all/shipment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.shipment_id ;;
    description: "Links to `fct_shipments.id`"
  }

  dimension: shipment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.shipment_public_id ;;
    description: "Public ID for the shipment as shown on the admin panel"
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.user_id ;;
    description: "The user to whom the item was shipped"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "The variant id for the item involved"
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "The id of the warehouse from which the delivery shipped"
  }

  dimension: assignment_exception {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_exception ;;
    description: "Reason why the something went wrong with the contract: item was lost in transit (lost_in_transit), item was stolend (stolen) etc. We use this field to exclude items that were lost in transit from OTD metrics."
  }

  dimension: assignment_notes {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_notes ;;
    description: "Freehand notes for the assignment from the CS team"
  }

  dimension: assignment_status {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_status ;;
    description: "Current status e.g. with_user"
  }

  dimension: configuration_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.configuration_status ;;
    description: "Configuration status of the device. Delivery can get held up if the item is awaiting configuration."
  }

  dimension: item_ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_ownership ;;
    description: "Who owns the item being delivered, hofy or organization"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "The part code for the variant used to extract custom item information"
  }

  dimension: organization_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization the use belongs to"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the product that we shipped"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Hofy name for the variant - useful to understand exactly what it was we shipped"
  }

  dimension: shipment_status {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_status ;;
    description: "Current status of the shipment used to execute the delivery"
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Is the shipment a delivery from our warehouse or a dropship?"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "The SKU code for the item involved"
  }

  dimension: supplier_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the supplier we bought the item from"
  }

  dimension: to_country {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.to_country ;;
    description: "The ISO code for the country where the delivery was shipped to"
  }

  dimension: to_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.to_country_name ;;
    description: "The name of the country where the delivery was shipped to"
  }

  dimension: tracking_link {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.tracking_link ;;
    description: "Courier tracking web link for the delivery"
  }

  dimension: update_otd_reason {
    type: string
    group_label: "On Time Delivery"
    sql: ${TABLE}.update_otd_reason ;;
    description: "If something happened that invalidated our 5 day delivery guarantee capture it here. E.g. if the user requested a custom spec device."
  }

  dimension: warehouse_country_code {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.warehouse_country_code ;;
    description: "Country code of the warehouse this item shipped from"
  }

  dimension: calendar_days_since_order {
    type: number
    group_label: "On Time Delivery"
    sql: ${TABLE}.calendar_days_since_order ;;
    description: "Number of calendar days sinze this order was placed"
  }

  dimension: days_from_order_date_to_with_courier_on {
    type: number
    group_label: "On Time Delivery"
    sql: ${TABLE}.days_from_order_date_to_with_courier_on ;;
    description: "Days from order till the courier picked it up (dispatch delay)"
  }

  dimension: delivery_elapsed_working_days {
    type: number
    group_label: "On Time Delivery"
    sql: ${TABLE}.delivery_elapsed_working_days ;;
    description: "How many working days elapsed between the order being placed and the item being delivered"
  }

  dimension: organization_approved_order_sequence {
    type: number
    group_label: "Customer"
    sql: ${TABLE}.organization_approved_order_sequence ;;
    description: "For this organization, how many orders does this make? We keep an eye on first 5 orders per organization to make sure we delight them and dont drop the ball on the first impressions."
  }

  dimension: organization_user_first_order_sequence {
    type: number
    group_label: "Customer"
    sql: ${TABLE}.organization_user_first_order_sequence ;;
    description: "For this user, how many orders does this make? Has this user had lots of orders or is it their first one?"
  }

  dimension: user_approved_order_sequence {
    type: number
    group_label: "Customer"
    sql: ${TABLE}.user_approved_order_sequence ;;
    description: "For this user, how many orders have they had approved"
  }

  dimension: valuation_initial_cost_amount_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.valuation_initial_cost_amount_gbp ;;
    description: "How much this item was worth when we procured it"
  }

  dimension: express_delivery_requested {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.express_delivery_requested ;;
    description: "Whether the user requested express delivery"
  }

  dimension: is_backorder {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.is_backorder ;;
    description: "Whether this is a backorder. A back order is where we don't have the item in stock and we tell the customer we'd need to order it from a supplier, but they go for it anyway."
  }

  dimension: is_fully_stocked_line {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.is_fully_stocked_line ;;
    description: "Whether this delivery is for an item that our procurement team try to keep fully stocked."
  }

  dimension: is_loaner {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_loaner ;;
    description: "Where this item is just a loan while we fix their main laptop"
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether this delivery is from one of the three hofy run warehouses"
  }

  dimension: is_redistribution {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_redistribution ;;
    description: "Whether we have redistributed this item. E.g. It was a rental for one user, but they left the customer org, so we've reassigned it to a new user."
  }

  dimension: is_replacement {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_replacement ;;
    description: "Where this item was to replace a defective item"
  }

  dimension: to_country_is_core {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.to_country_is_core ;;
    description: "Whether the country where the delivery was shipped to is considered Hofy Core"
  }

  dimension: was_advance_notice {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_advance_notice ;;
    description: "Whether we got enough notice from the customer to ship this that we could reasonably expect it to get to the user before their start date. Used in calculating the On Time Delivery KPI."
  }

  dimension: was_customer_promise {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_customer_promise ;;
    description: "Whether this delivery met the customer facing promise of 5 and 10"
  }

  dimension: was_delivered_before_start {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_delivered_before_start ;;
    description: "Whether the item reached the customer before their first day of work"
  }

  dimension: was_new_starter_delivery {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_new_starter_delivery ;;
    description: "Whether this assignment was for the customer orgs new joiner (we have a different SLA in this case)"
  }

  dimension: was_not_in_stock {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_not_in_stock ;;
    description: "Whether the item was in stock in our warehouse at the time the user ordered it"
  }

  dimension: was_on_time_delivery {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_on_time_delivery ;;
    description: "Whether the item arrived on time as defined by our internal On Time Delivery metric."
  }

  dimension: was_valid_otd_assignment {
    type: yesno
    group_label: "On Time Delivery"
    sql: ${TABLE}.was_valid_otd_assignment ;;
    description: "When computing the OTD metric we only consider some deliveries, this field tells us if this delivery counts"
  }

  dimension_group: configured_at {
    type: time
    label: "Configured "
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
    sql: ${TABLE}.configured_at ;;
    description: "Date we finished configuring the item ready for dispatch"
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
    description: "When it was delivered to the user"
  }

  dimension_group: delivery_pending_at {
    type: time
    label: "Delivery Pending "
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
    sql: ${TABLE}.delivery_pending_at ;;
    description: "When the order was placed"
  }

  dimension_group: employee_start_date {
    type: time
    label: "Employee Start "
    group_label: "On Time Delivery"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_start_date ;;
    description: "The expected first day at work of the user"
  }

  dimension_group: latest_delivery_on {
    type: time
    label: "Latest Delivery "
    group_label: "On Time Delivery"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_delivery_on ;;
    description: "Computed for the admin panel, this shows the latest date the delivery needs to arrive to meet our customer facing promise of 5 days in core 10 days in non core"
  }

  dimension_group: order_date {
    type: time
    label: "Order "
    group_label: "On Time Delivery"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_date ;;
    description: "When the user ordered the item"
  }

  dimension_group: sla_target_date {
    type: time
    label: "SLA Target "
    group_label: "On Time Delivery"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sla_target_date ;;
    description: "The date by which we need to get this item to the customer to meet our internal OTD SLA"
  }

  dimension_group: with_courier_on {
    type: time
    label: "With Courier "
    group_label: "On Time Delivery"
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
    description: "Date the courier picked up the item"
  }

#}

}
