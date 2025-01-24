view: fact_deel_it_requests {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_requests
   -- if prod -- analytics.deel_it.fact_deel_it_requests
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Before a contract is made, users places requests which become orders when approved. Approval can be automatic (auto_approved) or manual (decision_by). Here we track the order, if it was approved (fully or partially) or rejected.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: delivery_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_address_id ;;
    description: "Foreign key for the shipping address this request is to be delivered to"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Request ID (PK)"
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.id ;;
    description: "Primary key for the request. Same as order_id."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for the customer organization"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public ID for the request as shown in the admin panel"
  }

  dimension: residence_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.residence_address_id ;;
    description: "Residential address of the user for the request. We allow users to ship to addresses other than their home address."
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.user_id ;;
    description: "Foreign key for the user for whom this request is placed, i.e. the person who will receive the equipment"
  }

  dimension: created_by {
    type: string
    group_label: "Approval"
    sql: ${TABLE}.created_by ;;
    description: "User ID who created this request. Not always the end user, sometimes managers place orders for their teams."
  }

  dimension: decision_by {
    type: string
    group_label: "Approval"
    sql: ${TABLE}.decision_by ;;
    description: "User ID who made the decision (approved or deny) on this order"
  }

  dimension: delivery_address_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.delivery_address_country_code ;;
    description: "Country code of the delivery address"
  }

  dimension: delivery_address_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.delivery_address_country_name ;;
    description: "Country name of the delivery address"
  }

  dimension: delivery_address_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.delivery_address_region ;;
    description: "Region name of the delivery address"
  }

  dimension: delivery_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.delivery_fee_currency ;;
    description: "Currency for delivery_fee_amount"
  }

  dimension: express_delivery_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.express_delivery_fee_currency ;;
    description: "Currency for express_delivery_fee_amount"
  }

  dimension: note {
    type: string
    group_label: "Request"
    sql: ${TABLE}.note ;;
    description: "Free hand notes from the user making the request"
  }

  dimension: status {
    type: string
    group_label: "Request"
    sql: ${TABLE}.status ;;
    description: "Overall status of the request e.g. completed"
  }

  dimension: updated_by {
    type: string
    group_label: "User"
    sql: ${TABLE}.updated_by ;;
    description: "User ID that last updated this request"
  }

  dimension: delivery_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.delivery_fee_amount ;;
    description: "Charge to the customer to delivery the requested items"
  }

  dimension: express_delivery_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.express_delivery_fee_amount ;;
    description: "If express delivery was requested this is the amount charged for shipping"
  }

  dimension: organization_approved_order_sequence {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_approved_order_sequence ;;
    description: "Number of approved requests the organization has made to date"
  }

  dimension: organization_user_first_order_sequence {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_user_first_order_sequence ;;
    description: "Number of requests the user has made to date"
  }

  dimension: user_approved_order_sequence {
    type: number
    group_label: "User"
    sql: ${TABLE}.user_approved_order_sequence ;;
    description: "Number of approved requests the user has made to date"
  }

  dimension: auto_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.auto_approved ;;
    description: "Whether this request was auto approved. We allow customer organizations to set policies for their teams such that if a request is in line with the policy it is auto approved."
  }

  dimension: delivery_address_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.delivery_address_is_core ;;
    description: "Whether the delivery address is in a core country"
  }

  dimension: is_manager_order {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.is_manager_order ;;
    description: "Whether the user for whom the order is placed is themselves a manager. In the hofy platform a manager is a specific user role with evelated authority."
  }

  dimension: was_request_fully_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_fully_approved ;;
    description: "Whether all the items in this order were approved"
  }

  dimension: was_request_fully_disapproved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_fully_disapproved ;;
    description: "Whether all of the items in this order were denied"
  }

  dimension: was_request_partially_approved {
    type: yesno
    group_label: "Approval"
    sql: ${TABLE}.was_request_partially_approved ;;
    description: "Whether only some but not all of the items in this request were approved"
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
    description: "When the request was created by the user"
  }

  dimension_group: decision_at {
    type: time
    label: "Decision "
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
    sql: ${TABLE}.decision_at ;;
    description: "When the decision was made to approve / deny the request"
  }

  dimension_group: updated_at {
    type: time
    label: "Updated "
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
    description: "When the request was last updated in any way"
  }

#}

}

