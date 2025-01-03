view: fact_payroll_settings_monthly {
  label: "fact_payroll_settings_monthly"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_settings_monthly
   -- if prod -- analytics.payroll.fact_payroll_settings_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 12/31/24;;
## Updated date: 12/31/24;;
## Description: 'Activity model to track active payroll settings monthly';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table Unique key"
  }

  dimension: payroll_settings_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "Reference to payroll settings"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference to legal entity"
  }

  dimension: is_first_active_month {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.is_first_active_month ;;
    description: "TRUE for payroll settings created in the record's month"
  }

  dimension: is_last_active_month {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.is_last_active_month ;;
    description: "TRUE for payroll settings deactivated in the record's month"
  }

  dimension: has_entity_several_active_settings {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.has_entity_several_active_settings ;;
    description: "TRUE for entities with two or more payroll settings not deactivated in the calendar month"
  }

  dimension: calendar_month {
    type: date_month
    group_label: "Dates"
    sql: ${TABLE}.calendar_month ;;
    description: "Calendar month. It is the model's date spine"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_payroll_setting {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count Payroll Settings"
    description: "Count of all payroll settings active at least one day in the calendar month. It includes the payroll settings active all day in the month and the ones with deactivation date in the calendar month"
  }

  measure: count_active_payroll_settings {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count Active Payroll Settings"
    description: "Count of payroll settings active all days in the calendar month"
    filters: [is_last_active_month: "no"]
  }

  measure: count_deactivated_payroll_settings {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count Deactivated Payroll Settings"
    description: "Count of payroll settings deactivated in the calendar month"
    filters: [is_last_active_month: "yes"]
  }

  measure: count_new_payroll_settings {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count New Payroll Settings"
    description: "Count payroll settings created in the calendar month"
    filters: [is_first_active_month: "yes"]
  }

  measure: count_temporary_payroll_settings {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count Temporary Payroll Settings"
    description: "Count payroll settings created and deactivated in the same calendar month"
    filters: [is_first_active_month: "yes", is_last_active_month: "yes"]
  }

  measure: count_entities {
    type: count_distinct
    group_label: "Entity Measures"
    sql: ${payroll_legal_entity_id} ;;
    label: "Count Entities"
    description: "Count of distinct entities with at least one payroll settings active at least one day in the calendar month"
  }


  measure: count_entities_several_active_settings {
    type: count_distinct
    group_label: "Entity Measures"
    sql: ${payroll_legal_entity_id} ;;
    label: "Count Entities 2+ Active Settings"
    description: "Count of distinct entities with several (2+) active payroll settings in the calendar month. Active payroll setting is the setting not deactivated in the calendar month of result"
    filters: [has_entity_several_active_settings: "yes"]
  }

#}

}
