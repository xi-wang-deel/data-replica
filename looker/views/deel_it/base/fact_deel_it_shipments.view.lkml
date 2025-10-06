view: fact_deel_it_shipments {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_shipments
   -- if prod -- analytics.deel_it.fact_deel_it_shipments
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'Alcan / Alessandro' ;;
## Created date:23/10/24;;
## Updated date:30/09/25;;
## Description:'Tracker for shipments. A shipment is a collection of one or more boxes each containing one or more items to be either delivered to or collected from a customer. Here we track origin, destination, dates and tracking info. Mostly used by the fulfillment team. Note we do not separately model consignments (which a set of item to be delivered is split across multiple shipments).';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: from_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.from_address_id ;;
    description: "Foreign key for the address where this shipment is being picked up. Includes warehouse addresses."
  }

  dimension: from_user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.from_user_id ;;
    description: "Foreign key for the user this is being collected from. Null if not being collected from a user."
  }

  dimension: from_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.from_warehouse_id ;;
    description: "Foreign key for the warehouse this is being collected from. Null if not being collected from a warehouse."
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Shipment ID (PK)"
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/shipment/{{value}}/details](https://admin.app.hofy.com/assignments/all/shipment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.id ;;
    description: "Primary key for this shipment"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public ID for this shipment as shown in admin"
  }

  dimension: shipment_tracking_external_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.shipment_tracking_external_id ;;
    description: "External system ID provided by courier company where available"
  }

  dimension: to_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.to_address_id ;;
    description: "Foreign key for the address where this shipment is being delivered to. Includes warehouse addresses."
  }

  dimension: to_user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.to_user_id ;;
    description: "Foreign key for the user this is being delivered to. Null if not being delivered to a user."
  }

  dimension: to_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.to_warehouse_id ;;
    description: "Foreign key for the warehouse this is being delivered to. Null if not being delivered to a warehouse."
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "If a warehouse is either the origin or destination of this shipment (which is only not true in a user to user transfer) what was the ID of that warehouse."
  }

  dimension: courier {
    type: string
    group_label: "Courier"
    sql: ${TABLE}.courier ;;
    description: "Name of the courier company"
  }

  dimension: courier_reference {
    type: string
    group_label: "Courier"
    sql: ${TABLE}.courier_reference ;;
    description: "Text reference string for the shipment provided by the courier"
  }

  dimension: from_country {
    type: string
    group_label: "Origin"
    sql: ${TABLE}.from_country ;;
    description: "Country code where the shipment is being picked up"
  }

  dimension: from_country_name {
    type: string
    group_label: "Origin"
    sql: ${TABLE}.from_country_name ;;
    description: "Country name where the shipment is being picked up"
  }

  dimension: from_country_region {
    type: string
    group_label: "Origin"
    sql: ${TABLE}.from_country_region ;;
    description: "Region name where the shipment is being picked up"
  }

  dimension: from_type {
    type: string
    group_label: "Origin"
    sql: ${TABLE}.from_type ;;
    description: "Whether pickup is from a user or a warehouse"
  }

  dimension: hofy_warehouse_type {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.hofy_warehouse_type ;;
    description: "Warehouse type either main hofy warehouse or partner"
  }

  dimension: last_shipment_tracking_update_location {
    type: string
    group_label: "Tracking"
    sql: ${TABLE}.last_shipment_tracking_update_location ;;
    description: "Latest update on the shipments location"
  }

  dimension: last_shipment_tracking_update_message {
    type: string
    group_label: "Tracking"
    sql: ${TABLE}.last_shipment_tracking_update_message ;;
    description: "Free text message from latest shipment update"
  }

  dimension: last_shipment_tracking_update_status {
    type: string
    group_label: "Tracking"
    sql: ${TABLE}.last_shipment_tracking_update_status ;;
    description: "Latest update on the shipment status"
  }

  dimension: shipment_class {
    type: string
    group_label: "Courier"
    sql: ${TABLE}.shipment_class ;;
    description: "Shipment class standard or express"
  }

  dimension: shipment_tracking_provider {
    type: string
    group_label: "Tracking"
    sql: ${TABLE}.shipment_tracking_provider ;;
    description: "Provider name for the shipment tracking"
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Type of shipment. Can be delivery, dropshipping, collection, transfer."
  }

  dimension: status {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.status ;;
    description: "Current status for the shipment e.g. completed."
  }

  dimension: to_country {
    type: string
    group_label: "Destination"
    sql: ${TABLE}.to_country ;;
    description: "Country code the shipment is being delivered to"
  }

  dimension: to_country_name {
    type: string
    group_label: "Destination"
    sql: ${TABLE}.to_country_name ;;
    description: "Country name the shipment is being delivered to"
  }

  dimension: to_country_region {
    type: string
    group_label: "Destination"
    sql: ${TABLE}.to_country_region ;;
    description: "Region name the shipment is being delivered to"
  }

  dimension: to_type {
    type: string
    group_label: "Destination"
    sql: ${TABLE}.to_type ;;
    description: "Type of receipient. Either warehouse or user."
  }

  dimension: tracking_link {
    type: string
    group_label: "Tracking"
    sql: ${TABLE}.tracking_link ;;
    description: "Link to the couriers shipment status web page."
  }

  dimension: warehouse_country_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_name ;;
    description: "Country name of the warehouse. Null if no warehouse involved (transfer user to user)."
  }

  dimension: warehouse_country_region {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_country_region ;;
    description: "Region name of the warehouse. Null if no warehouse involved (transfer user to user)."
  }

  dimension: warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse. Null if no warehouse involved (transfer user to user)."
  }

  dimension: assigned_user_name {
    type: string
    group_label: "Admin"
    sql: ${TABLE}.assigned_user_name ;;
    description: "Full name of the admin user assigned to the shipment."
  }

  dimension: from_country_is_core {
    type: yesno
    group_label: "Origin"
    sql: ${TABLE}.from_country_is_core ;;
    description: "Whether the country of pickup is a core country"
  }

  dimension: is_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_hofy_warehouse ;;
    description: "Whether the warehouse is operated by hofy or operated on behalf of hofy by another company"
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether the warehouse is operated by hofy"
  }

  dimension: is_warehouse_in_core_country {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_warehouse_in_core_country ;;
    description: "Whether the warehouse is in a core country"
  }

  dimension: last_shipment_tracking_update_is_late {
    type: yesno
    group_label: "Tracking"
    sql: ${TABLE}.last_shipment_tracking_update_is_late ;;
    description: "Latest update for whether this shipment is running late"
  }

  dimension: to_country_is_core {
    type: yesno
    group_label: "Destination"
    sql: ${TABLE}.to_country_is_core ;;
    description: "Whether the shipment is going to a core country"
  }

  dimension: assignments_count {
    type: number
    group_label: "Counts"
    sql: ${TABLE}.assignments_count ;;
    description: "The number of assignments associated with this shipment."
  }

  dimension: items_count {
    type: number
    group_label: "Counts"
    sql: ${TABLE}.items_count ;;
    description: "The number of items associated with this shipment. This only populates once the assignment has been sent to end user/warehouse."
  }

  dimension_group: backorder_on {
    type: time
    label: "Backorder "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.backorder_on ;;
    description: "Date backorder was placed. This happened when someone orders something we dont have in stock and we need to wait till it arrives at our warehouse before we can ship it. Its included here for end to end process analysis."
  }

  dimension_group: booked_on {
    type: time
    label: "Booked "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.booked_on ;;
    description: "Date the shipment was booked. This is NOT the date the pickup is happening, for that see scheduled_on"
  }

  dimension_group: completed_on {
    type: time
    label: "Completed "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completed_on ;;
    description: "When the shipment was completed"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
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
    description: "When the system created the shipment record in the database."
  }

  dimension_group: estimate_end_on {
    type: time
    label: "Estimate End "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimate_end_on ;;
    description: "When we expect the shipment to be delivered"
  }

  dimension_group: estimate_start_on {
    type: time
    label: "Estimate Start "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimate_start_on ;;
    description: "When we expect the shipment to be picked up"
  }

  dimension_group: estimated_availability_end_on {
    type: time
    label: "Estimated Availability End "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimated_availability_end_on ;;
    description: "If the item was a backorder this gives the end of the time window when we believed we should be able to get the item in stock"
  }

  dimension_group: estimated_availability_start_on {
    type: time
    label: "Estimated Availability Start "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimated_availability_start_on ;;
    description: "If the item was a backorder this gives the start of the time window when we believed we should be able to get the item in stock"
  }

  dimension_group: last_shipment_tracking_update_estimated_date_of_arrival {
    type: time
    label: "Last Shipment Tracking Updated Estimated Arrival "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_shipment_tracking_update_estimated_date_of_arrival ;;
    description: "Latest update for estimated date of arrival"
  }

  dimension_group: latest_with_courier_on {
    type: time
    label: "Latest With Courier "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_with_courier_on ;;
    description: "Latest updated on when the courier picked up the shipment"
  }

  dimension_group: scheduled_on {
    type: time
    label: "Scheduled "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.scheduled_on ;;
    description: "Latest update for when the shipment should be picked up. Different from latest_wth_courier on if the courier is late."
  }

  dimension_group: shipment_tracking_created_at {
    type: time
    label: "Shipment Tracking Created "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_tracking_created_at ;;
    description: "When the shipment tracking was created"
  }

  dimension_group: shipment_tracking_updated_at {
    type: time
    label: "Shipment Tracking Updated "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_tracking_updated_at ;;
    description: "When the shipment tracking data was last updated"
  }

  dimension_group: updated_date {
    type: time
    label: "Updated "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_date ;;
    description: "When the shipment was most recently updated by the system, not necessarly because a person did something."
  }

  dimension_group: with_courier_on {
    type: time
    label: "With Courier "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.with_courier_on ;;
    description: "When the courier picked up the shipment."
  }

#}

}

