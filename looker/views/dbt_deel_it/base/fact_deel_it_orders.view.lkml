view: fact_deel_it_orders {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_orders
   -- if prod -- analytics.deel_it.fact_deel_it_orders
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'User level orders for equipment. Overlaps with requests (approved requests become orders). Mostly used for for OTIF and NECC metrics and associated analysis.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: delivery_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_address_id ;;
    description: "UUID for the address the order is to be delivered to"
  }

  dimension: order_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.order_id ;;
    description: "Primary key UUID for the order"
  }

  dimension: residence_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.residence_address_id ;;
    description: "Residential address for the user if different from the delivery address"
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.user_id ;;
    description: "UUID for the user"
  }

  dimension: delivery_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.delivery_fee_currency ;;
    description: "Currency for delivery fee"
  }

  dimension: express_delivery_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.express_delivery_fee_currency ;;
    description: "Currency for express_delivery_fee_amount"
  }

  dimension: to_country_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.to_country_region ;;
    description: "Region that the order is being delivered to"
  }

  dimension: delivery_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.delivery_fee_amount ;;
    description: "Price to deliver the order"
  }

  dimension: express_delivery_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.express_delivery_fee_amount ;;
    description: "Price for express delivery for this order"
  }

  dimension: issue_count {
    type: number
    group_label: "Happy Order"
    sql: ${TABLE}.issue_count ;;
    description: "Count of issues with the order e.g. custom items or back orders"
  }

  dimension: is_manager_order {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.is_manager_order ;;
    description: "Whether this order is for an organization manager"
  }

  dimension: to_country_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.to_country_is_core ;;
    description: "Whether the delivery address is in a core country"
  }

  dimension: was_happy_order {
    type: yesno
    group_label: "Happy Order"
    sql: ${TABLE}.was_happy_order ;;
    description: "Whether this was a happy order i.e. no issues with the delivery and no further support needed by the customer from CS"
  }

  dimension: was_nenc {
    type: yesno
    group_label: "Happy Order"
    sql: ${TABLE}.was_nenc ;;
    description: "Whether there was No Extra Needed Communications. This order is only happy is was_nenc is false."
  }

  dimension: was_otif {
    type: yesno
    group_label: "Happy Order"
    sql: ${TABLE}.was_otif ;;
    description: "Whether this order was delivered On Time In full. This order is only happy if was_otif is true."
  }

  dimension: was_request_fully_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_fully_approved ;;
    description: "Whether every item in this order was approved"
  }

  dimension: was_request_partially_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_partially_approved ;;
    description: "Whether only some items in the order were approved"
  }

  dimension_group: ordered_at {
    type: time
    label: "Order "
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
    sql: ${TABLE}.ordered_at ;;
    description: "Date the order was placed"
  }

#}

}
