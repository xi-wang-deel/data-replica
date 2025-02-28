view: fact_deel_it_collection_requests {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_collection_requests
   -- if prod -- analytics.deel_it.fact_deel_it_collection_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan' ;;
## Created date:10/23/24;;
## Updated date:02/28/25;;
## Description:'Collection requests from us or our customers. When an item needs to be collected from the user a collection request is issue. The CS team then liaise with the user to return the items, with managed escalations for missing items or non responsive end users.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: collection_shipment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details](https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.collection_shipment_id ;;
    description: "UUID for the shipment"
  }

  dimension: collection_shipment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.collection_shipment_public_id ;;
    description: "Public ID for the shipment as shown on admin"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Collection Request ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary Key. UUID for this request."
  }

  dimension: user_confirmed_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.user_confirmed_address_id ;;
    description: "The ID of the address for the collection. This is confirmed with the user before pickup, rather than relying on the address they declared at signup."
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "UUID for the warehouse that the collection is being sent to."
  }

  dimension: additional_notes {
    type: string
    group_label: "Notes"
    sql: ${TABLE}.additional_notes ;;
    description: "Free hand notes from CS about the collection, usually explaining what happened rather than todo lists."
  }

  dimension: collection_shipment_class {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.collection_shipment_class ;;
    description: "Shipment class (standard, express)"
  }

  dimension: collection_shipment_courier {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.collection_shipment_courier ;;
    description: "Name of the courier company that did the collection"
  }

  dimension: collection_shipment_courier_reference {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.collection_shipment_courier_reference ;;
    description: "Courier reference code for the collection"
  }

  dimension: collection_shipment_status {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.collection_shipment_status ;;
    description: "Current shipment status for the collection, completed when done"
  }

  dimension: form_link {
    type: string
    group_label: "Form"
    sql: ${TABLE}.form_link ;;
    description: "Link to the form we send the user. The form is for them to tell us the collection address, available dates and packaging status."
  }

  dimension: form_sent_at_times {
    type: string
    group_label: "Form"
    sql: ${TABLE}.form_sent_at_times ;;
    description: "List of timestamps when we sent the form to the user."
  }

  dimension: packaging_tracking_link {
    type: string
    group_label: "Packaging"
    sql: ${TABLE}.packaging_tracking_link ;;
    description: "Tracking link for packaging that we sent to the  user to box up the items."
  }

  dimension: packaging_tracking_reference {
    type: string
    group_label: "Packaging"
    sql: ${TABLE}.packaging_tracking_reference ;;
    description: "Tracking link for the packaging shipment. E.g. click this link, shows you a DPD page to say where the order is."
  }

  dimension: pickup_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.pickup_country_code ;;
    description: "Country code where the items are being collected from."
  }

  dimension: pickup_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.pickup_country_name ;;
    description: "Country name where the items are being collected from."
  }

  dimension: pickup_country_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.pickup_country_region ;;
    description: "Country region where the items are being collected from."
  }

  dimension: shipment_labels_status {
    type: string
    group_label: "Packaging"
    sql: ${TABLE}.shipment_labels_status ;;
    description: "Status of the shipment labels"
  }

  dimension: status {
    type: string
    group_label: "Status"
    sql: ${TABLE}.status ;;
    description: "Overall status of the collection request."
  }

  dimension: user_availability {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_availability ;;
    description: "List of dates when the user would be available for collection. Used by CS to schedule a pickup with the courier."
  }

  dimension: warehouse_country_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_name ;;
    description: "Country of the warehouse receiving the collection"
  }

  dimension: warehouse_country_region {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_region ;;
    description: "Region of the warehouse receiving the collection"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse receiving the collection"
  }

  dimension: form_sent_count {
    type: number
    group_label: "Form"
    sql: ${TABLE}.form_sent_count ;;
    description: "How many times we sent the form to the user. Sometimes we have to hastle and chase users to fill in the form."
  }

  dimension: number_of_parcels_to_collect {
    type: number
    group_label: "Package"
    sql: ${TABLE}.number_of_parcels_to_collect ;;
    description: "Count of boxes the courier needs to pick up."
  }

  dimension: user_availability_count {
    type: number
    group_label: "User"
    sql: ${TABLE}.user_availability_count ;;
    description: "Number of available dates the user has provided for collection options"
  }

  dimension: can_use_drop_point {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.can_use_drop_point ;;
    description: "The user says they can take the packages to a drop point."
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether the warehouse the shipment is going to is one of our three main warehouses."
  }

  dimension: was_cancelled {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.was_cancelled ;;
    description: "Whether the collection was cancelled"
  }

  dimension: was_completed {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.was_completed ;;
    description: "Whether the collection was completed"
  }

  dimension: was_escalated {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.was_escalated;;
    description: "Whether the collection was escalated"
  }

  dimension_group: collection_shipment_booked_on {
    type: time
    label: "Collection Shipment Booked "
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
    sql: ${TABLE}.collection_shipment_booked_on ;;
    description: "Date the shipment was booked by CS"
  }

  dimension_group: collection_shipment_completed_on {
    type: time
    label: "Collection Shipment Completed "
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
    sql: ${TABLE}.collection_shipment_completed_on ;;
    description: "When the shipment was delivered to the warehouse"
  }

  dimension_group: collection_shipment_created_at {
    type: time
    label: "Collection Shipment Created "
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
    sql: ${TABLE}.collection_shipment_created_at ;;
    description: "Date the shipment for the collection was created by the system (not when it was booked or scheduled)"
  }

  dimension_group: collection_shipment_scheduled_on {
    type: time
    label: "Collection Shipment Scheduled "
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
    sql: ${TABLE}.collection_shipment_scheduled_on ;;
    description: "When the collection was due to be picked up at the users address"
  }

  dimension_group: collection_shipment_with_courier_on {
    type: time
    label: "Collection Shipment With Courier "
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
    sql: ${TABLE}.collection_shipment_with_courier_on ;;
    description: "Date the courier picked up the collection"
  }

  dimension_group: created_at {
    type: time
    label: "Collection Request Created "
    group_label: "Collection Request"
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
    description: "When the collection request was originally created"
  }

  dimension_group: first_active_at {
    type: time
    label: "Collection First Active "
    group_label: "Collection Request"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_active_at ;;
    description: "When the collection request became active in our system - use this for when did the collection process start"
  }

  dimension_group: first_escalated_at {
    type: time
    label: "First Escalated "
    group_label: "Form"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_escalated_at ;;
    description: "First date when the collection was escalated to a manager because of user issues"
  }

  dimension_group: form_first_sent_at {
    type: time
    label: "Form First Sent "
    group_label: "Form"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.form_first_sent_at ;;
    description: "First time we sent the user the form"
  }

  dimension_group: form_last_opened_by_user_at {
    type: time
    label: "Form Last Opened By User "
    group_label: "Form"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.form_last_opened_by_user_at ;;
    description: "Last date the user opened the from"
  }

  dimension_group: form_last_sent_at {
    type: time
    label: "Form Last Sent "
    group_label: "Form"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.form_last_sent_at ;;
    description: "Last time we sent the user the form"
  }

  dimension_group: last_cancelled_at {
    type: time
    label: "Collection Last Cancelled "
    group_label: "Collection Request"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_cancelled_at ;;
    description: "Collections can be cancelled multiple times. This is the latest timestamp from that series."
  }

  dimension_group: last_completed_at {
    type: time
    label: "Collection Last Completed "
    group_label: "Collection Request"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_completed_at ;;
    description: "When the collection was finally all done and completed. Can be multiple values because collections can be reopened (e.g. missing an item)"
  }

  dimension_group: packaging_sent_to_user_date {
    type: time
    label: "Packaging Sent To User "
    group_label: "Package"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.packaging_sent_to_user_date ;;
    description: "Date the packaging was dispatched to the user"
  }

  dimension_group: user_availability_1 {
    type: time
    label: "User Availability 1 "
    group_label: "User"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_availability_1 ;;
    description: "First entry from user_availability"
  }

  dimension_group: user_availability_2 {
    type: time
    label: "User Availability 2 "
    group_label: "User"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_availability_2 ;;
    description: "Second entry from user_availability"
  }

  dimension_group: user_availability_3 {
    type: time
    label: "User Availability 3 "
    group_label: "User"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_availability_3 ;;
    description: "Third entry from user_availability"
  }

  dimension_group: user_availability_4 {
    type: time
    label: "User Availability 4 "
    group_label: "User"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_availability_4 ;;
    description: "Fourth entry from user_availability"
  }

#}

}
