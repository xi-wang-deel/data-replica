view: fact_deel_it_request_items {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_request_items
   -- if prod -- analytics.deel_it.fact_deel_it_request_items
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'When a user places a request for items we log all the items requested. Here we track whether that request was approved, how much budget it used and what the users budget allowance was.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: assignment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assignment_id ;;
    description: "Foreign key for the assignment that satisfied this request, null if never assigned"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Request Item ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for this item request"
  }

  dimension: order_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.order_id ;;
    description: "Foreign key for request of which this was one line item. Note that order_id and request_id are identical."
  }

  dimension: service_bundle_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.service_bundle_id ;;
    description: "Foreign key for the service contract addon"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "Foreign key for the variant being requested"
  }

  dimension: warranty_bundle_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warranty_bundle_id ;;
    description: "Foreign key for the warranty contract addon"
  }

  dimension: acquisition_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.acquisition_type ;;
    description: "Type of acquisition rental or purchase"
  }

  dimension: budget_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.budget_currency ;;
    description: "Currency for budget_amount"
  }

  dimension: created_by {
    type: string
    group_label: "User"
    sql: ${TABLE}.created_by ;;
    description: "User ID who created this request. Not always the end user, sometimes managers place orders for their teams."
  }

  dimension: payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.payment_schema ;;
    description: "Payment terms upfront, annual, monthly"
  }

  dimension: service_payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.service_payment_schema ;;
    description: "Payment terms for the service contract addon"
  }

  dimension: status {
    type: string
    group_label: "Request"
    sql: ${TABLE}.status ;;
    description: "Status of this request item e.g. completed, placed, processing, ready_to_ship or shipped"
  }

  dimension: updated_by {
    type: string
    group_label: "User"
    sql: ${TABLE}.updated_by ;;
    description: "ID of the last user to update this request"
  }

  dimension: warranty_payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.warranty_payment_schema ;;
    description: "Payment terms for the warranty contract addon"
  }

  dimension: budget_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.budget_amount ;;
    description: "Amount of the users budget that would be consumed by this request"
  }

  dimension: rental_term {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.rental_term ;;
    description: "If a rental, how many months is the rental for"
  }

  dimension: express_delivery_requested {
    type: yesno
    group_label: "Shipment"
    sql: ${TABLE}.express_delivery_requested ;;
    description: "Whether express delivery was requested on this item"
  }

  dimension: is_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.is_approved ;;
    description: "Whether this users request has been approved either by their manager or an auto approve"
  }

  dimension: was_request_fully_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_fully_approved ;;
    description: "Whether the request (of which this is only one line item) was fully approved"
  }

  dimension: was_request_fully_disapproved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_fully_disapproved ;;
    description: "Whether the request (of which this is only one line item) was fully denied"
  }

  dimension: was_request_partially_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_partially_approved ;;
    description: "Whether the request (of which this is only one line item) was partially approved. This is useful if we want to find items that were approved but were part of a request where not all the items were approved (and vice versa)"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Approval"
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
    description: "Date the item was requested"
  }

  dimension_group: status_updated_at {
    type: time
    label: "Status Updated "
    group_label: "Request"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.status_updated_at ;;
    description: "Date the status field was last updated"
  }

  dimension_group: updated_at {
    type: time
    label: "Updated "
    group_label: "Request"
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
    description: "Date the request was last updated"
  }

#}

}

