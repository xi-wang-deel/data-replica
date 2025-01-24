view: fact_deel_it_storage_assignments {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_storage_assignments
   -- if prod -- analytics.deel_it.fact_deel_it_storage_assignments
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'We offer our customers the ability to store and reuse items. If a customers employee leaves, they can ship the laptop back to us and well hold it, refresh it and ship it to a new employee when they start. All items being help in storage are tracked as storage assignments.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: id {
    primary_key: yes
    type: string
    label: "Storage Assignment ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the storage assignment"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "Foreign key UUID for the item being stored"
  }

  dimension: management_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.management_contract_id ;;
    description: "Foreign key for the management contract fulfilled by this storage assignment"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for the customer organization"
  }

  dimension: activation_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.activation_fee_currency ;;
    description: "Currency for activation_fee_amount"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Legal name of the customer entity being billed"
  }

  dimension: collection_country {
    type: string
    group_label: "Collection"
    sql: ${TABLE}.collection_country ;;
    description: "Country code where the item was collected from"
  }

  dimension: contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_type ;;
    description: "Whether the item is from a rental, purchase or management contract"
  }

  dimension: delivery_country {
    type: string
    group_label: "Storage"
    sql: ${TABLE}.delivery_country ;;
    description: "Country code for where the item was stored"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Hofy legal entity providing the service"
  }

  dimension: management_contract_country {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.management_contract_country ;;
    description: "Country code of the organization placing the item into storage"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name the organization placing the item into storage"
  }

  dimension: ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.ownership ;;
    description: "Whether the device itself is owned by hofy or the customer organization"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item being stored"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Product name of the item being stored"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status os the storage assignment"
  }

  dimension: storage_monthly_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.storage_monthly_fee_currency ;;
    description: "Currency for storage_monthly_fee_amount"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Storage"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse storing the item"
  }

  dimension: activation_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.activation_fee_amount ;;
    description: "Amount of the fee to put the item into storage. We charge a one off fixed activation fee and a monthly storage fee (see storage_monthly_fee_amount)"
  }

  dimension: activation_fee_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.activation_fee_gbp ;;
    description: "Activation fee in GBP"
  }

  dimension: storage_assignment_sequence {
    type: number
    group_label: "Item"
    sql: ${TABLE}.storage_assignment_sequence ;;
    description: "How many times this item has either stored or re-assigned"
  }

  dimension: storage_monthly_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.storage_monthly_fee_amount ;;
    description: "Monthly fee to store the item for the customer"
  }

  dimension: storage_monthly_fee_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.storage_monthly_fee_gbp ;;
    description: "Monthly fee to store the item for the customer in GBP"
  }

  dimension_group: at_warehouse_on {
    type: time
    label: "At Warehouse "
    group_label: "Stages"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.at_warehouse_on ;;
    description: "When the item arrived at the warehouse"
  }

  dimension: collection_cancelled_at {
    type: string
    label: "Collection Cancelled "
    group_label: "Stages"
    sql: ${TABLE}.collection_cancelled_at ;;
    description: "When the collection of the item was cancelled, null if not cancelled"
  }

  dimension_group: collection_pending_at {
    type: time
    label: "Collection Pending "
    group_label: "Stages"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.collection_pending_at ;;
    description: "When the collection was originally booked, but not when it was to be picked up"
  }

  dimension_group: collection_with_courier_on {
    type: time
    label: "Collection With Courier "
    group_label: "Stages"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.collection_with_courier_on ;;
    description: "For collections, when the courier picked up the item"
  }

  dimension_group: delivered_on {
    type: time
    label: "Delivery "
    group_label: "Stages"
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
    description: "When the item arrived at the storage facility (i.e. warehouse)"
  }

  dimension_group: delivery_pending_at {
    type: time
    label: "Delivery Pending "
    group_label: "Stages"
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
    description: "When the delivery was originall booked, but not when it was due to be picked up"
  }

  dimension_group: delivery_with_courier_on {
    type: time
    label: "Delivery With Courier "
    group_label: "Stages"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.delivery_with_courier_on ;;
    description: "For when the item was shipped back out of the warehouse, when the courier picked it up"
  }

#}

}

