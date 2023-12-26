view: fact_payroll_entities_activity {
  label: "Payroll Entities Activity"
  sql_table_name: dbt_payroll.fact_payroll_entities_activity ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 26-Dec-2023;;
## Updated date: 26-Dec-2023;;
## Description: 'Count of active entities and organizations with payroll per day';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
        payroll_legal_entity_id,
        experience_type,
        payroll_event_type,
        is_soft_gp_enabled,
        has_embedded_payroll_enabled
    ]
  }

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
    description: "Primary key. Concatenation of payroll_event_id and calendar date"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Entity ID"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll cycle ID"
  }

  dimension: payroll_event_type {
    type: string
    group_label: "Entity information"
    sql: ${TABLE}.payroll_event_type ;;
    description: "Type of payroll cycle. It could be: REGULAR, OFFYCLE, HISTORICAL OR PARALLEL"
  }

  dimension: experience_type {
    type: string
    group_label: "Entity information"
    sql: ${TABLE}.experience_type ;;
    description: "The type of payroll the entity is configured for (e.g. PEO, EOR, GP)"
  }

  dimension: is_parallel_payroll {
    type: yesno
    group_label: "Entity information"
    sql: ${TABLE}.is_parallel_payroll ;;
    description: "TRUE if the payroll cycle is a parallel payroll"
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    group_label: "Entity information"
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: "TRUE if the organization has enabled soft GP"
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    group_label: "Entity information"
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: "TRUE if the organization has enabled embedded payroll"
  }

  # dimension: date {
  #   type: date
  #   sql: ${TABLE}.date ;;
  #   description: "Calendar date with the number of entities with payroll on that date"
  # }

  dimension_group: date {
    hidden: yes
    description: "Time period selected to identify active gp contracts"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.date ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
