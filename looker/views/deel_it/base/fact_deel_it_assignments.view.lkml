view: fact_deel_it_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_assignments
   -- if prod -- analytics.deel_it.fact_deel_it_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan' ;;
## Created date:01/13/25;;
## Updated date:30/06/25;;
## Description:'Assignments Mart for Deel IT';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: collection_shipment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.collection_shipment_public_id ;;
    description: "Public id for the collection shipment as shown on the admin panel."
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID for which this was an assignment. Include all contract types (rental, purchase, management)."
  }

  dimension: delivery_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_address_id ;;
    description: "UUID ID for the address to which this assignment is being delivered. Can be a user or a warehouse address."
  }

  dimension: delivery_shipment_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_shipment_id ;;
    description: "UUID ID for the shipment that delivered this item"
  }

  dimension: delivery_shipment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.delivery_shipment_public_id ;;
    description: "Public ID for the shipment that delivered this item"
  }

  dimension: id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary Key for all assignments"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.item_id ;;
    description: "ID for the item in this assignment."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID for the user to which this assignment applies."
  }

  dimension: original_rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.original_rental_contract_id ;;
    description: "ID for the rental contract for the FIRST rental in the contract chain."
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public ID for the assignment as shown on admin."
  }

  dimension: public_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_item_id ;;
    description: "Public ID for the item assigned as shown on admin."
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "ID for the rental contract for this assignment. Where there are multiple rental contracts under one contract this is the current entrys ID."
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.user_id ;;
    description: "User to which the item was assigned."
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "Variant ID of the assigned item"
  }

  dimension: assigned_user_country_code {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assigned_user_country_code ;;
    description: "Country code for the users registered address"
  }

  dimension: assigned_user_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.assigned_user_country_name ;;
    description: "Country name for the users registered address"
  }

  dimension: assigned_user_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.assigned_user_region ;;
    description: "Region name for the users registered address"
  }

  dimension: assignment_exception {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_exception ;;
    description: "Any exception messages attached to the assignment"
  }

  dimension: assignment_notes {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_notes ;;
    description: "Free hand notes left by our fulfilment team on the assignment. Allows us to remember what happened."
  }

  dimension: collection_shipment_status {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_status ;;
    description: "Status for the shipment if a collection assignment, created / booked / with_courier / completed."
  }

  dimension: collection_shipment_type {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_type ;;
    description: "Whether the collection was a collection (user to warehouse) or a transfer (user to user)"
  }

  dimension: collection_shipment_warehouse_country_name {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_warehouse_country_name ;;
    description: "Country name the item was being collected to"
  }

  dimension: collection_shipment_warehouse_country_region {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_warehouse_country_region ;;
    description: "Regoin name the item was being collected to"
  }

  dimension: collection_shipment_warehouse_name {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_warehouse_name ;;
    description: "Name of the warehouse to which the item is being collected"
  }

  dimension: configuration_status {
    type: string
    group_label: "Config"
    sql: ${TABLE}.configuration_status ;;
    description: "Current configuration status of pending, configured or completed"
  }

  dimension: delivery_shipment_status {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_status ;;
    description: "Current status of the delivery shipment"
  }

  dimension: delivery_shipment_type {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_type ;;
    description: "Whether its a delivery from our warehouse or a drop ship"
  }

  dimension: delivery_shipment_warehouse_country_name {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_warehouse_country_name ;;
    description: "Country name for the warehouse from which the item is being delivered"
  }

  dimension: delivery_shipment_warehouse_country_region {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_warehouse_country_region ;;
    description: "Country region for the warehouse from which the item is being delivered"
  }

  dimension: delivery_shipment_warehouse_name {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_warehouse_name ;;
    description: "Name of the warehouse from which the item is being delivered"
  }

  dimension: item_ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_ownership ;;
    description: "Who owns the item, hofy or organization"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Custom text string added by procurement to indicate custom device configuration"
  }

  dimension: organization_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization of the user to which the item is assigned"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category for the item e.g. devices"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand for the item"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category for the item e.g. laptop"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product of which this item is an instance"
  }

  dimension: serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.serial_number ;;
    description: "Item serial number if it exists"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the variant for this item"
  }

  dimension: status {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.status ;;
    description: "Current overall status of whether this assignment is with_user, collected or in flight"
  }

  dimension: supplier_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the supplier from whom deel IT bought the device"
  }

  dimension: update_otd_reason {
    type: string
    group_label: "Delivery"
    sql: ${TABLE}.update_otd_reason ;;
    description: "If the target delivery date was updated this gives the reason code"
  }

  dimension: item_assignment_sequence {
    type: number
    group_label: "Assignment"
    sql: ${TABLE}.item_assignment_sequence ;;
    description: "If more than one assignment has been used for one contract this is the time ordered sequence counter for each subsequent assignment."
  }

  dimension: assigned_user_country_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.assigned_user_country_is_core ;;
    description: "Whether the country for the users registered address is in a Core Region"
  }

  dimension: collection_shipment_warehouse_country_in_core_country {
    type: yesno
    group_label: "Collection"
    sql: ${TABLE}.collection_shipment_warehouse_country_in_core_country ;;
    description: "Whether the warehouse the item was being collection to is in a Core Region."
  }

  dimension: delivery_shipment_to_country_is_core {
    type: yesno
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_to_country_is_core ;;
    description: "Whether the country to which the item is being delivered is in a core region"
  }

  dimension: delivery_shipment_warehouse_country_in_core_country {
    type: yesno
    group_label: "Delivery"
    sql: ${TABLE}.delivery_shipment_warehouse_country_in_core_country ;;
    description: "Whether the warehouse from which the item is being delivered is in a core country"
  }

  dimension: express_delivery_requested {
    type: yesno
    group_label: "Delivery"
    sql: ${TABLE}.express_delivery_requested ;;
    description: "Whether the customer requested express delivery"
  }

  dimension: is_loaner {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_loaner ;;
    description: "Whether this is a loaner assignment. These happen when a users machine breaks and they have bought the loaner add on. In these cases we ship a temporary loaner laptop to them to use until we can fix and return their usual machine."
  }

  dimension: is_redistribution {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_redistribution ;;
    description: "Whether this is an item being redistributed. This means the device has been with a different user on a prior assignment, so its a used device."
  }

  dimension: is_refurbished {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_refurbished ;;
    description: "Whether this item has been refurbished by our warehouse team at any point."
  }

  dimension: is_replacement {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_replacement ;;
    description: "Whether the item being delivered is to replace a previous item, e.g. if it was defective"
  }

  dimension: is_store_and_reuse {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_store_and_reuse ;;
    description: "Whether this is a store and reuse assignment - includes both collections and deliveries for store and reuse"
  }

  dimension: is_store_and_reuse_collection {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_store_and_reuse_collection ;;
    description: "Whether this is a store and reuse collection. This means we are picking up the device from a user to store in our warehouse for later distribution to a different warehouse."
  }

  dimension: is_store_and_reuse_delivery {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_store_and_reuse_delivery ;;
    description: "Whether this is a store and reuse delivery. This means we are picking up the device from a warehouse and delivering it to its new user."
  }

  dimension: is_substitution {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_substitution ;;
    description: "Whether this item is a substitution. This means its not the exact product ordered."
  }

  dimension: was_new_starter_delivery {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.was_new_starter_delivery ;;
    description: "Whether the assignment delivery is to a new joiner"
  }

  dimension: is_on_hold {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.is_on_hold ;;
    description: "Whether an item is on hold due to the organization not having made payment"
  }

  dimension: collection_reason {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.collection_reason;;
    description: "The reason for collection if the assignment was collected back (e.g. end of rental term etc.)"
  }

  dimension: user_name{
    type: string
    group_label: "User"
    sql: ${TABLE}.user_name;;
    description: "The name of the user this item/assignment is assigned to"
  }
  

  dimension_group: collection_shipment_booked_on {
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
    sql: ${TABLE}.collection_shipment_booked_on ;;
    description: "Date the collection shipment was booked, if this assigned is for a collection, null otherwise"
  }

  dimension_group: collection_shipment_completed_on {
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
    sql: ${TABLE}.collection_shipment_completed_on ;;
    description: "When the collection shipment completed ie when it arrived back at the warehouse. Null if not a collection assignment."
  }

  dimension_group: collection_shipment_created_at {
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
    sql: ${TABLE}.collection_shipment_created_at ;;
    description: "If this is a collection assignment, when was the shipment created by the system. Use as a proxy for when we first knew we had to collect the item."
  }

  dimension_group: collection_shipment_scheduled_on {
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
    sql: ${TABLE}.collection_shipment_scheduled_on ;;
    description: "When the item was scheduled to be picked up fromp the user. Null if not a collection assignment."
  }

  dimension_group: collection_shipment_with_courier_on {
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
    sql: ${TABLE}.collection_shipment_with_courier_on ;;
    description: "Date the collected item was picked up by the courier"
  }

  dimension_group: configured_at {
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
    sql: ${TABLE}.configured_at ;;
    description: "When the item was configured ready for use"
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
    description: "When the system created the assignment. Used for understanding sequence of assignments across contracts or items."
  }

  dimension_group: delivered_on {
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
    sql: ${TABLE}.delivered_on ;;
    description: "When the item was delivered, if this was a delivery assignment"
  }

  dimension_group: delivery_pending_at {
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
    sql: ${TABLE}.delivery_pending_at ;;
    description: "When the clock starts on the delivery. Same as order timestamp."
  }

  dimension_group: delivery_shipment_booked_on {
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
    sql: ${TABLE}.delivery_shipment_booked_on ;;
    description: "When the delivery was booked by our fulfilment team"
  }

  dimension_group: delivery_shipment_completed_on {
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
    sql: ${TABLE}.delivery_shipment_completed_on ;;
    description: "When the delivery arrived at the customers address"
  }

  dimension_group: delivery_shipment_created_at {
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
    sql: ${TABLE}.delivery_shipment_created_at ;;
    description: "If this is a delivery assignment, when was the shipment created by the system. Use as a proxy for when we first knew we had to deliver the item."
  }

  dimension_group: delivery_shipment_scheduled_on {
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
    sql: ${TABLE}.delivery_shipment_scheduled_on ;;
    description: "When the delivery was scheduled to arrive with the user"
  }

  dimension_group: delivery_shipment_with_courier_on {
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
    sql: ${TABLE}.delivery_shipment_with_courier_on ;;
    description: "When the item was picked up by the courier"
  }

  dimension_group: employee_start_date {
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
    sql: ${TABLE}.employee_start_date ;;
    description: "Employee start date if we know it. Used to make sure new joiners get their items before they start."
  }

  dimension_group: latest_delivery_on {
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
    sql: ${TABLE}.latest_delivery_on ;;
    description: "Date that fulfilment team aim to deliver the item by"
  }

  dimension_group: status_updated_at {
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
    sql: ${TABLE}.status_updated_at ;;
    description: "When the assignment status was last updated"
  }

#}

}
