view: eor_amendment_settings {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_eor.eor_amendment_settings
   -- if prod -- analytics.dbt_eor.eor_amendment_settings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/16/24;;
## Updated date:04/16/24;;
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

  dimension: amendment_settings_item_id {
    type: string
    sql: ${TABLE}.amendment_settings_item_id ;;
    description: "Primary key Id of the settings item"
  }

  dimension: amendment_settings_id {
    type: string
    sql: ${TABLE}.amendment_settings_id ;;
    description: "Foreign key to amendment settings for one-to-many relationships"
  }

  dimension: setting_type {
    type: string
    sql: ${TABLE}.setting_type ;;
    description: "Amendment setting item type

    Values:
    -LEGAL - triggering a legal flow for the amendment
    -INSTANT - allowing instant amendments, or no automatic sendout for specific amendment items."
  }

  dimension: item {
    type: string
    sql: ${TABLE}.item ;;
    description: "Amendment setting item (salary, variable compensations, etc.) that this setting will be applied to"
  }

  dimension: setting_country {
    type: string
    sql: ${TABLE}.setting_country ;;
    description: "Country where amendment settings are applied"
  }

  dimension: is_countersign_enabled {
    type: yesno
    sql: ${TABLE}.is_countersign_enabled ;;
    description: "Is countersign enabled amendment setting"
  }

  dimension: is_probation_removal_allowed {
    type: yesno
    sql: ${TABLE}.is_probation_removal_allowed ;;
    description: "Specifies if probation period can be removed from probation period or not"
  }

  dimension: is_backdating_allowed {
    type: yesno
    sql: ${TABLE}.is_backdating_allowed ;;
    description: "Specifies if amendment backdating (effective date in the past) is allowed or not"
  }

  dimension_group: setting_created_at {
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
    sql: ${TABLE}.setting_created_at ;;
    description: "Timestamps when the setting was created."
  }

  dimension_group: setting_updated_at {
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
    sql: ${TABLE}.setting_updated_at ;;
    description: "Timestamps when the setting was lastly updated."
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
