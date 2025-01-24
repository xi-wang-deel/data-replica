view: fact_payroll_settings_activity_daily {
  label: "fact_payroll_settings_activity_daily"
  sql_table_name:
   -- if dev -- sand_joaod_analytics.payroll.fact_payroll_settings_activity_daily
   -- if prod -- analytics.payroll.fact_payroll_settings_activity_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 12/31/24;;
## Updated date: 01/17/24;;
## Description: 'Activity model to track active payroll settings at daily basis';;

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

  dimension: is_first_active_day {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.is_first_active_day ;;
    description: "TRUE for payroll settings created in the calendar date"
  }

  dimension: is_last_active_day {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.is_last_active_day ;;
    description: "TRUE for payroll settings deactivated in the calendar date"
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    group_label: "Calendar Fields"
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_week_last_day_or_now {
    type: yesno
    group_label: "Calendar Fields"
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: "Indicates if it's the last day of the week or the current date."
  }

  dimension: is_quarter_last_day_or_now {
    type: yesno
    group_label: "Calendar Fields"
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: "Indicates if it's the last day of the quarter or the current date."
  }

  dimension: is_year_last_day_or_now {
    type: yesno
    group_label: "Calendar Fields"
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: "Indicates if it's the last day of the year or the current date."
  }

  dimension: has_entity_several_active_settings {
    type: yesno
    group_label: "Activity Fields"
    sql: ${TABLE}.has_entity_several_active_settings ;;
    description: "TRUE for entities with two or more payroll settings not deactivated in the calendar month"
  }

  dimension: calendar_date {
    type: date
    group_label: "Dates"
    sql: ${TABLE}.calendar_date ;;
    description: "Calendar date. It is the model's date spine"
  }



#}

##################
#----MEASURES----#
##################

#{

  measure: count_active_payroll_settings {
    type: count_distinct
    sql: ${payroll_settings_id} ;;
    group_label: "Payroll Setting Measures"
    label: "Count Active Payroll Settings"
    description: "Count of payroll settings active in the calendar date EXCLUDING the ones with deactivation in the same date"
    filters: [is_last_active_day: "no"]
  }

  measure: count_entities {
    type: count_distinct
    group_label: "Entity Measures"
    sql: ${payroll_legal_entity_id} ;;
    label: "Count Entities"
    description: "Count of distinct entities with at least one active payroll setting"
    filters: [is_last_active_day: "no"]
  }

  measure: count_entities_several_active_settings {
    type: count_distinct
    group_label: "Entity Measures"
    sql: ${payroll_legal_entity_id} ;;
    label: "Count Entities 2+ Active Settings"
    description: "Count of distinct entities with several (2+) active payroll settings in the calendar date. Active payroll setting is the setting not deactivated in the calendar date of result"
    filters: [has_entity_several_active_settings: "yes", is_last_active_day: "no"]
  }

#}

}
