view: fact_aml_screenings {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_aml_screenings
   -- if prod -- analytics.onboarding.fact_aml_screenings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/01/25;;
## Updated date:05/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: aml_screening_id {
    type: number
    sql: ${TABLE}.aml_screening_id ;;
    primary_key: yes
    description: "Unique Id for the record"
  }

  dimension: entity_id {
    type: number
    sql: ${TABLE}.entity_id ;;
    description: "Unique Id for the entity"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Company performing the check"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique Id for the organization"
  }

  dimension: pep_screening_status {
    type: string
    sql: ${TABLE}.pep_screening_status ;;
    description: "status of the record"
  }

  dimension: client_reference {
    type: string
    sql: ${TABLE}.client_reference ;;
    description: "id for the client"
  }

  dimension: entity_type {
    type: string
    sql: ${TABLE}.entity_type ;;
    description: "is the entity a user or a cdd entity"
  }

  dimension: adverse_media_screening_status {
    type: string
    sql: ${TABLE}.adverse_media_screening_status ;;
    description: "adverse media status of the record"
  }

  dimension: sanctions_screening_status {
    type: string
    sql: ${TABLE}.sanctions_screening_status ;;
    description: "sanctions status of the record"
  }

  dimension: trigger_source {
    type: string
    sql: ${TABLE}.trigger_source ;;
    description: "why what the screening triggered"
  }

  dimension: is_referred {
    type: yesno
    sql: ${TABLE}.is_referred ;;
    description: "Boolean for the entity being referred to perform additional checks"
  }

  dimension: request_succeed {
    type: yesno
    sql: ${TABLE}.request_succeed ;;
    description: "Boolean for is the request successfull"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "timestamp of record creation"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of record last update"
  }

#}

  measure: number_screenings {
    type: count_distinct
    sql: ${aml_screening_id} ;;
    description: "Number of Screenings"
  }

}
