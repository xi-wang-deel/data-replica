 view: fact_entity_employee_sync {
  label: "fact_entity_employee_sync"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_entity_employee_sync
   -- if prod -- analytics.payroll.fact_entity_employee_sync
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 10/03/25;;
## Updated date: 10/03/25;;
## Description: 'Model with entities with employee (EE) sync integrated to vendores';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: legal_entity_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Foreign key for the public.LegalEntities table"
  }

  dimension: employee_sync_type {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.employee_sync_type ;;
    description: "The type of employee sync"
  }

  dimension: employee_sync_type_default_value {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.employee_sync_type_default_value ;;
    description: "The value of the employee sync"
  }

  dimension: employee_sync_mode {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.employee_sync_mode ;;
    description: "The mode of employee sync integration"
  }

  dimension: employee_sync_mode_default_value {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.employee_sync_mode_default_value ;;
    description: "The value of the integration model"
  }

  dimension: country_code {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.country_code ;;
    description: "ISO 3166-1 alpha-2 country code, FK for common.countries"
  }

  dimension: vendor {
    type: string
    group_label: "Sync Data"
    sql: ${TABLE}.vendor ;;
    description: "The vendor integrated"
  }

  dimension_group: employee_sync_type_created_at {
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
    sql: ${TABLE}.employee_sync_type_created_at ;;
    description: "Timestamp when the employee sync integration was created"
  }

  dimension_group: employee_sync_mode_created_at {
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
    sql: ${TABLE}.employee_sync_mode_created_at ;;
    description: "Timestamp when the integration mode was created"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    label: "Count Sync"
  }

#}

}
