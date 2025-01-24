view: fact_deel_it_inspections {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_inspections
   -- if prod -- analytics.deel_it.fact_deel_it_inspections
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Records of item inspections. We inspect items when they are returned to us, typically at the end of rentals. The main information we get is the item grade which tells us about if it can be reused, if it needs repair before being reused, if it needs to be disposed of and if so how much revenue we might get from a reseller. This table is mainly used by the fulfilment team.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: assignment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assignment_id ;;
    description: "UUID for the assignment that was being inspected"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Inspection ID (PK)"
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/inspection/6b693d6c-b2a8-45d6-9a85-69c62184b87f/inspection](https://admin.app.hofy.com/items/item/inspection/6b693d6c-b2a8-45d6-9a85-69c62184b87f/inspection)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.id ;;
    description: "Primary Key for the inspection"
  }

  dimension: item_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.item_id ;;
    description: "UUID for the item being inspected"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public ID for the item being inspected as shown on the admin panel"
  }

  dimension: activation_lock_removal_status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.activation_lock_removal_status ;;
    description: "Whether the activation lock was removed as part of this inspection"
  }

  dimension: damage_note {
    type: string
    group_label: "Damage"
    sql: ${TABLE}.damage_note ;;
    description: "Free hand notes about damage observed during the inspection"
  }

  dimension: damaged_parts {
    type: string
    group_label: "Damage"
    sql: ${TABLE}.damaged_parts ;;
    description: "List of parts identified as damaged during the inspection"
  }

  dimension: damaged_parts_note {
    type: string
    group_label: "Damage"
    sql: ${TABLE}.damaged_parts_note ;;
    description: "Free hand notes about damage for each damaged part"
  }

  dimension: device_check_status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.device_check_status ;;
    description: "Overall status on device checks, says whether they have all been completed yet"
  }

  dimension: pin_lock_removal_status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.pin_lock_removal_status ;;
    description: "Checks if pin lock removal was completed as part of this inspection"
  }

  dimension: grade {
    type: string
    group_label: "Grade"
    sql: ${TABLE}.grade ;;
    description: "The item quality grade at the time of the inspection"
  }

  dimension: missing_parts {
    type: string
    group_label: "Missing Parts"
    sql: ${TABLE}.missing_parts ;;
    description: "List of missing parts"
  }

  dimension: missing_parts_note {
    type: string
    group_label: "Missing Parts"
    sql: ${TABLE}.missing_parts_note ;;
    description: "Free hand notes about each missing part"
  }

  dimension: org_mdm_removal_status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.org_mdm_removal_status ;;
    description: "Whether the MDM software has been removed"
  }

  dimension: status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.status ;;
    description: "Overall status of the inspection (pending, completed)"
  }

  dimension: user_account_removal_status {
    type: string
    group_label: "Check Statuses"
    sql: ${TABLE}.user_account_removal_status ;;
    description: "Whether the user account has been removed from the device"
  }

  dimension: is_latest_item_grading {
    type: yesno
    group_label: "Grade"
    sql: ${TABLE}.is_latest_item_grading ;;
    description: "Whether the current grade of the item matches what was found in this historic inspection. Note that item grades are set three ways - (1) when originally procured (2) during inspections and (3) during upgrades such as adding a new charger"
  }

  dimension: is_missing_original_packaging {
    type: yesno
    group_label: "Missing Parts"
    sql: ${TABLE}.is_missing_original_packaging ;;
    description: "Whether the item is missing its original packaging"
  }

  dimension_group: activation_lock_removal_status_updated_at {
    type: time
    label: "Activation Lock Removal Status Updated "
    group_label: "Check Statuses"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activation_lock_removal_status_updated_at ;;
    description: "Whether the activation lock has been removed from the device"
  }

  dimension_group: completed_at {
    type: time
    label: "Inspection Completed "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completed_at ;;
    description: "When the inspection was completed"
  }

  dimension_group: device_check_status_updated_at {
    type: time
    label: "Device Check Status Updated "
    group_label: "Check Statuses"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.device_check_status_updated_at ;;
    description: "Last update timestamp for the inspection"
  }

  dimension_group: in_progress_at {
    type: time
    label: "In Progress "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.in_progress_at ;;
    description: "When the inspection started"
  }

  dimension_group: org_mdm_removal_status_updated_at {
    type: time
    label: "Org MDM Removal Status Updated "
    group_label: "Check Statuses"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.org_mdm_removal_status_updated_at ;;
    description: "Last time we updated the MDM removal status"
  }

  dimension_group: pending_at {
    type: time
    label: "Pending "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.pending_at ;;
    description: "When the inspection was ready to being"
  }

  dimension_group: status_updated_at {
    type: time
    label: "Status Updated "
    group_label: "Check Statuses"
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
    description: "Last time any status on the inspection was updated"
  }

  dimension_group: user_account_removal_status_updated_at {
    type: time
    label: "User Account Removal Status Updated "
    group_label: "Check Statuses"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.user_account_removal_status_updated_at ;;
    description: "Last time we updated the user account removal status"
  }

#}

}
