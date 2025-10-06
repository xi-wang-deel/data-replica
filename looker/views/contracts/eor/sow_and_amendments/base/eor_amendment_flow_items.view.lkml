view: eor_amendment_flow_items {
  sql_table_name:
    -- if dev -- dev_analytics.eor.eor_amendment_flow_items
    -- if prod -- analytics.eor.eor_amendment_flow_items
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:03/22/24;;
## Updated date:03/22/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key consisting of amendment_item_id and custom_amendment_item_id"
  }

  dimension: amendment_item_id {
    type: string
    sql: ${TABLE}.amendment_item_id ;;
    description: "Raw Amendment Item ID"
  }

  dimension: amendment_flow_id {
    type: string
    sql: ${TABLE}.amendment_flow_id ;;
    description: "Amendment Flow ID"
  }

  dimension: custom_amendment_item_id {
    type: string
    sql: ${TABLE}.custom_amendment_item_id ;;
    description: "ID specifically for Custom Amendment Items"
  }

  dimension: custom_amendment_legal_ticket_id {
    type: string
    sql: ${TABLE}.custom_amendment_legal_ticket_id ;;
    description: "Internal Ticket identifier for Custom Amendments"
  }

  dimension: amendment_settings_id {
    type: string
    sql: ${TABLE}.amendment_settings_id ;;
    description: "ID corresponding to settings of the amendment item"
  }

  dimension: item {
    type: string
    sql: ${TABLE}.item ;;
    description: "Human-readable item amended"
  }

  dimension: context {
    type: string
    sql: ${TABLE}.context ;;
    description: "Technical names of amendment items. If item = 'Other (Custom)', specifies the amendment request further."
  }

  dimension: amendment_type {
    type: string
    sql: ${TABLE}.amendment_type ;;
    description: "Amendment type.

    Values:
    -LEGAL - Default
    -OPS - Amendments that need to be manually prepared but do not need legal input
    -INSTANT - Amendments that can be processed without employee signature
    -CUSTOM - Amendments with custom document changes
    -DISABLED - Amendments that are forbidden by amendment settings"
  }

  dimension: previous_value {
    type: string
    sql: ${TABLE}.previous_value ;;
    description: "Previous value before amendment"
  }

  dimension: new_value {
    type: string
    sql: ${TABLE}.new_value ;;
    description: "New value after amendment"
  }

  dimension: custom_amendment_status {
    type: string
    sql: ${TABLE}.custom_amendment_status ;;
    description: "Status for Custom amendments"
  }

  dimension: custom_amendment_rejection_reason {
    type: string
    sql: ${TABLE}.custom_amendment_rejection_reason ;;
    description: "Rejection reason for Custom amendments"
  }

  dimension: custom_amendment_description {
    type: string
    sql: ${TABLE}.custom_amendment_description ;;
    description: "Description providing further context to Custom amendments."
  }

  dimension: setting_type {
    type: string
    sql: ${TABLE}.setting_type ;;
    description: "Type corresponding to settings of the amendment item"
  }

  dimension: setting_country {
    type: string
    sql: ${TABLE}.setting_country ;;
    description: "Country corresponding to settings of the amendment item. Each item in each country as a unique setting."
  }

  dimension: is_admin_update {
    type: yesno
    sql: ${TABLE}.is_admin_update ;;
    description: "Is item updated by admin"
  }

  dimension: is_countersign_enabled {
    type: yesno
    sql: ${TABLE}.is_countersign_enabled ;;
    description: "Item Setting indicating whether countersign is enabled."
  }

  dimension: is_probation_removal_allowed {
    type: yesno
    sql: ${TABLE}.is_probation_removal_allowed ;;
    description: "Item Setting indicating whether removal of probation period is allowed."
  }

  dimension: is_backdating_allowed {
    type: yesno
    sql: ${TABLE}.is_backdating_allowed ;;
    description: "Item Setting indicating whether backdating is allowed."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
