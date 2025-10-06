view: fact_deel_it_collections {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_collections
   -- if prod -- analytics.deel_it.fact_deel_it_collections
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Item level collections - one row per item collected. Allows us to track the outcome of each collection at the item level and query its filecycle - original contract, user, point of origin and current location.';;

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
    description: "UUID for the assignment for this item collection"
  }

  dimension: assignment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assignment_public_id ;;
    description: "Public ID for the assignment for this item collection"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID for the item in this collection"
  }

  dimension: hofy_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_warehouse_id ;;
    description: "Hofy warehouse UUID for the warehouse the collection is going to. Null if not a hofy warehouse."
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "The item that is being collected"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "The organization of the user from whom the item is being collected"
  }

  dimension: partner_organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_organization_id ;;
    description: "If the organization was acquired through a partner, which partner was it"
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "If collect is from a rental contract, which contract was it"
  }

  dimension: shipment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details](https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.shipment_id ;;
    description: "UUID for the shipment that collected this item"
  }

  dimension: shipment_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.shipment_public_id ;;
    description: "Public ID for the shipment that collected this item"
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "Warehouse UUID for the warehouse the collection is going to"
  }

  dimension: assignment_exception {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_exception ;;
    description: "Text giving the exception reason"
  }

  dimension: assignmentnotes {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_notes ;;
    description: "Notes that fulfilment team members add to furnish greater information about the assignment. Occasionally, backorder details and dates and inspection dates and details of such miscellany are also added."
  }

  dimension: assignment_status {
    type: string
    group_label: "Assignment"
    sql: ${TABLE}.assignment_status ;;
    description: "Current status of the assignment for the item being collected"
  }

  dimension: collection_reason {
    type: string
    sql: ${TABLE}.collection_reason ;;
    description: "Reason why this item is being collected"
  }

  dimension: courier {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.courier ;;
    description: "Name of the courier company that is collecting this item"
  }

  dimension: courier_reference {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.courier_reference ;;
    description: "Reference code from the courier company for the collection"
  }

  dimension: current_warehouse_bin_identifier {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.current_warehouse_bin_identifier ;;
    description: "If the collected item is now back in the warehouse, which bin is it in"
  }

  dimension: from_country {
    type: string
    group_label: "User"
    sql: ${TABLE}.from_country ;;
    description: "Country code from which the item is being collected"
  }

  dimension: from_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.from_country_name ;;
    description: "Country name from which the item is being collected"
  }

  dimension: from_country_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.from_country_region ;;
    description: "Region name from which the item is being collected"
  }

  dimension: hofy_warehouse_type {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.hofy_warehouse_type ;;
    description: "Type of warehouse (hofy or partner) the item is being returned to"
  }

  dimension: inspection_grade {
    type: string
    group_label: "Item"
    sql: ${TABLE}.inspection_grade ;;
    description: "Grade of the item on inspection once returned to the warehouse"
  }

  dimension: inspection_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.inspection_status ;;
    description: "Status of the inspection that is due once the item returns to the warehouse"
  }

  dimension: item_location {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_location ;;
    description: "Current location of the item being collected"
  }

  dimension: item_ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_ownership ;;
    description: "Who owns the item being collected, hofy or organizatoin"
  }

  dimension: item_serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_serial_number ;;
    description: "Serial number of the item being collected"
  }

  dimension: item_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_status ;;
    description: "Current lifecycle status of the item being collected itself. E.g. active, cleared, binned and many more."
  }

  dimension: latest_item_grade_on_inspection {
    type: string
    group_label: "Item"
    sql: ${TABLE}.latest_item_grade_on_inspection ;;
    description: "Item grading on latest inspection. E.g. A is ready to be redeployed, D is missing a charger."
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Custom text string from procurement to indicate custom item characteristics."
  }

  dimension: organization_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organiztion from which the item is being collected"
  }

  dimension: partner_organization_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.partner_organization_name ;;
    description: "If the item is being collected from an organization that was acquired through a partner, which one was it."
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the product being collected e.g. laptop, keyboard"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product being collected"
  }

  dimension: rental_contract_status {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.rental_contract_status ;;
    description: "If item was on a rental contract, what is the current status of that contract"
  }

  dimension: rental_contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.rental_contract_type ;;
    description: "If item was on a rental contract, what type of rental contract was it (e.g. rental, rolling)"
  }

  dimension: shipment_class {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_class ;;
    description: "Class of shipment e.g. standard, express"
  }

  dimension: shipment_status {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_status ;;
    description: "Current status of the collection shipment"
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Type of shipment, always equal to collection"
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the item being collected"
  }

  dimension: from_country_is_core {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.from_country_is_core ;;
    description: "Whether the country from which the item is being collected is a Core Country"
  }

  dimension: is_loaner {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_loaner ;;
    description: "Whether the item being collected is a loaner"
  }

  dimension: is_main_hofy_warehouse {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.is_main_hofy_warehouse ;;
    description: "Whether the collection is going to one of the three warehouses directly run by Hofy"
  }

  dimension: is_redistribution {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.is_redistribution ;;
    description: "Whether this shipment is a redistribution (ie. were moving a device from one user to another)"
  }

  dimension: is_replacement {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.is_replacement ;;
    description: "Whether this item was originally to replace another item"
  }

  dimension: is_store_and_reuse_collection {
    type: yesno
    group_label: "Assignment"
    sql: ${TABLE}.is_store_and_reuse_collection ;;
    description: "Whether this is a store and reuse collection. If yes, then we will store this item for the customer org and redistribute it later on."
  }

  dimension: is_user_offboarded {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.is_user_offboarded ;;
    description: "Whether the user we're collecting from has been offboarded"
  }

  dimension_group: inspection_completed_at {
    type: time
    label: "Inspection Completed "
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
    sql: ${TABLE}.inspection_completed_at ;;
    description: "Date the item was inspected on its return to the warehouse"
  }

  dimension_group: inspection_in_progress_at {
    type: time
    label: "Inspection In Progress "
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
    sql: ${TABLE}.inspection_in_progress_at ;;
    description: "Date the item inspection started on its return to the warehouse"
  }

  dimension_group: inspection_pending_at {
    type: time
    label: "Inspection Pending "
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
    sql: ${TABLE}.inspection_pending_at ;;
    description: "Date the item inspection was ready to start on its return to the warehouse"
  }

  dimension_group: shipment_booked_on {
    type: time
    label: "Shipment Booked "
    group_label: "Shipment"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_booked_on ;;
    description: "Date the shipment was booked by CS"
  }

  dimension_group: shipment_completed_on {
    type: time
    label: "Shipment Completed "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_completed_on ;;
    description: "When the collection shipment was completed"
  }

  dimension_group: shipment_created_on {
    type: time
    label: "Shipment Created "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_created_on ;;
    description: "When the collection shipment was originally created by the system, not very meainingful"
  }

  dimension_group: shipment_updated_date {
    type: time
    label: "Shipment Updated "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_updated_date ;;
    description: "Date of the latest update to the shipment info"
  }

  dimension_group: shipment_with_courier_on {
    type: time
    label: "Shipment with Courier "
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
    description: "When the courier picked up the item"
  }

  dimension_group: user_offboarded_at {
    type: time
    label: "User Offboarded "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_offboarded_at ;;
    description: "When the user was offboarded, null is not offboarded"
  }

#}

}
