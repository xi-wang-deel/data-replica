view: fact_deel_it_repairs {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_repairs
   -- if prod -- analytics.deel_it.fact_deel_it_repairs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_BROGGIO' ;;
## Created date:01/15/25;;
## Updated date:01/15/25;;
## Description:'Repairs Mart for Deel IT. Tracks equipment repair requests, their status, duration, and associated items. Includes repair metrics and user/organization context for comprehensive repair analysis.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: repair_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.repair_id ;;
    description: "Primary key for repair records"
  }

  dimension: repair_public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.repair_public_id ;;
    description: "Public ID for the repair as shown on admin panel"
  }

  dimension: user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.user_id ;;
    description: "User ID for whom the repair was requested"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID for the user requesting the repair"
  }

  dimension: warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.warehouse_id ;;
    description: "Warehouse ID where the repair is being processed"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.item_id ;;
    description: "ID of the item being repaired"
  }

  dimension: replacement_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.replacement_item_id ;;
    description: "ID of the replacement item if applicable"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID associated with the repair"
  }

  dimension: assigned_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assigned_user_id ;;
    description: "ID of the user assigned to the repair"
  }

  dimension: repair_status {
    type: string
    group_label: "Repair"
    sql: ${TABLE}.repair_status ;;
    description: "Current status of the repair (pending, in_progress, completed, cancelled)"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization requesting the repair"
  }

  dimension: user_email {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_email ;;
    description: "Email address of the user requesting the repair"
  }

  dimension: user_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.user_name ;;
    description: "Name of the user requesting the repair"
  }

  dimension: warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.warehouse_name ;;
    description: "Name of the warehouse processing the repair"
  }

  dimension: item_public_id {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_public_id ;;
    description: "Public ID for the item being repaired"
  }

  dimension: serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.serial_number ;;
    description: "Serial number of the item being repaired"
  }

  dimension: item_status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.item_status ;;
    description: "Current status of the item being repaired"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product being repaired"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Category of the product being repaired (laptop, keyboard, etc.)"
  }

  dimension: contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract associated with the repair"
  }

  dimension: is_cancelled {
    type: yesno
    group_label: "Repair"
    sql: ${TABLE}.is_cancelled ;;
    description: "Whether the repair was cancelled"
  }

  dimension: has_replacement_item {
    type: yesno
    group_label: "Repair"
    sql: ${TABLE}.has_replacement_item ;;
    description: "Whether a replacement item was provided during repair"
  }

  dimension: repair_duration_days {
    type: number
    group_label: "Repair Metrics"
    sql: ${TABLE}.repair_duration_days ;;
    description: "Duration of the repair in days"
  }

  dimension: repair_duration_hours {
    type: number
    group_label: "Repair Metrics"
    sql: ${TABLE}.repair_duration_hours ;;
    description: "Duration of the repair in hours"
  }

  dimension: created_by {
    type: string
    group_label: "Audit"
    sql: ${TABLE}.created_by ;;
    description: "User who created the repair record"
  }

  dimension: updated_by {
    type: string
    group_label: "Audit"
    sql: ${TABLE}.updated_by ;;
    description: "User who last updated the repair record"
  }

  dimension_group: created_date {
    type: time
    label: "Repair Created"
    group_label: "Repair"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "Date when the repair was created"
  }

  dimension_group: status_updated_date {
    type: time
    label: "Status Updated"
    group_label: "Repair"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.status_updated_date ;;
    description: "Date when the repair status was last updated"
  }

  dimension_group: cancelled_at {
    type: time
    label: "Cancelled"
    group_label: "Repair"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cancelled_at ;;
    description: "Timestamp when the repair was cancelled"
  }

  dimension_group: created_at {
    type: time
    label: "Created"
    group_label: "Audit"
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
    description: "Timestamp when the repair record was created"
  }

  dimension_group: updated_at {
    type: time
    label: "Updated"
    group_label: "Audit"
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
    description: "Timestamp when the repair record was last updated"
  }

  dimension_group: status_updated_at {
    type: time
    label: "Status Updated"
    group_label: "Repair"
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
    description: "Timestamp when the repair status was last updated"
  }

#}

##################
#---MEASURES---#
##################

#{
  measure: count {
    type: count
    description: "Count of repair records"
  }

  measure: count_repairs {
    type: count_distinct
    sql: ${repair_id} ;;
    description: "Count of distinct repairs"
  }

  measure: count_items_repaired {
    type: count_distinct
    sql: ${item_id} ;;
    description: "Count of distinct items that have been repaired"
  }

  measure: count_users_with_repairs {
    type: count_distinct
    sql: ${user_id} ;;
    description: "Count of distinct users who have had repairs"
  }

  measure: count_organizations_with_repairs {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of distinct organizations that have had repairs"
  }

  measure: avg_repair_duration_days {
    type: average
    sql: ${repair_duration_days} ;;
    description: "Average repair duration in days"
  }

  measure: avg_repair_duration_hours {
    type: average
    sql: ${repair_duration_hours} ;;
    description: "Average repair duration in hours"
  }

  measure: total_repair_duration_days {
    type: sum
    sql: ${repair_duration_days} ;;
    description: "Total repair duration in days"
  }

  measure: total_repair_duration_hours {
    type: sum
    sql: ${repair_duration_hours} ;;
    description: "Total repair duration in hours"
  }

#}

##################
#---FILTERS---#
##################

#{
  filter: repair_status_filter {
    type: string
    sql: ${repair_status} ;;
    description: "Filter repairs by status"
  }

  filter: is_cancelled_filter {
    type: yesno
    sql: ${is_cancelled} ;;
    description: "Filter for cancelled repairs"
  }

  filter: has_replacement_item_filter {
    type: yesno
    sql: ${has_replacement_item} ;;
    description: "Filter for repairs with replacement items"
  }

  filter: product_category_filter {
    type: string
    sql: ${product_category} ;;
    description: "Filter repairs by product category"
  }

#}

}
