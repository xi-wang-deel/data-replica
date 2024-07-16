view: eor_amendment_settings_changelog_snapshot {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_eor.eor_amendment_settings_changelog_snapshot
   -- if prod -- analytics.dbt_eor.eor_amendment_settings_changelog_snapshot
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:07/11/24;;
## Updated date:07/11/24;;
## Description:'Snapshot table showing data on EOR amendment settings per item';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model"
  }

  dimension: amendment_settings_item_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.amendment_settings_item_id ;;
    description: "Primary key Id of the settings item"
  }

  dimension: amendment_settings_id {
    group_label: "IDs"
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
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_countersign_enabled ;;
    description: "Is countersign enabled amendment setting"
  }

  dimension: is_probation_removal_allowed {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_probation_removal_allowed ;;
    description: "Specifies if probation period can be removed from probation period or not"
  }

  dimension: is_backdating_allowed {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_backdating_allowed ;;
    description: "Specifies if amendment backdating (effective date in the past) is allowed or not"
  }

  dimension_group: setting_created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.setting_created_at ;;
    description: "Timestamp when the setting was created."
  }

  dimension_group: setting_updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.setting_updated_at ;;
    description: "Timestamp when the setting was created."
  }

  dimension: dbt_scd_id {
    hidden: yes
    type: string
    sql: ${TABLE}.dbt_scd_id ;;
    description: ""
  }

  dimension_group: dbt_updated_at {
    hidden: yes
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
    sql: ${TABLE}.dbt_updated_at ;;
    description: ""
  }

  dimension_group: dbt_valid_from {
    label: "Setting Valid From"
    hidden: yes
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.dbt_valid_from ;;
    description: "Timestamp when this setting is valid from, based on DBT snapshot settings"
  }

  dimension_group: dbt_valid_to {
    label: "Setting Valid To"
    hidden: yes
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.dbt_valid_to ;;
    description: "Timestamp when this setting is valid to, based on DBT snapshot settings"
  }

#}

}
