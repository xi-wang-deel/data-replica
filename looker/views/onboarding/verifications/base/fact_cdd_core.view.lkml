view: fact_cdd_core {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_cdd_core
   -- if prod -- analytics.onboarding.fact_cdd_core
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/18/25;;
## Updated date:07/14/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cdd_core_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.cdd_core_id ;;
    description: "unqieu id for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "unique id for the cdd organization"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "unique id for the cdd legal entity"
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}.contractor_id ;;
    description: "unique id for the cdd contractor"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "record type"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "record status"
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
    description: "timestamp for record last update"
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
    description: "timestamp for record creation"
  }

  dimension_group: legal_entity_created_at {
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
    sql: ${TABLE}.legal_entity_created_at ;;
    description: "timestamp for record legal entity creation"
  }

  dimension: cdd_supplementals_status {
    type: string
    sql: ${TABLE}.cdd_supplementals_status ;;
    description: "record status"
  }

  dimension_group: formation_date {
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
    sql: ${TABLE}.formation_date ;;
    description: "timestamp of the organization creation date"
  }

  dimension: transaction_monthly_volume {
    type: string
    sql: ${TABLE}.transaction_monthly_volume ;;
    description: "monthly volume expected from the organization"
  }

  dimension: is_declaration_confirmed {
    type: yesno
    sql: ${TABLE}.is_declaration_confirmed ;;
    description: "boolean for the declaration being confirmed"
  }

  dimension: is_person_with_significant_control {
    type: yesno
    sql: ${TABLE}.is_person_with_significant_control ;;
    description: "is the person filling in the process a PWSC"
  }

  dimension: has_first_rejection {
    type: yesno
    sql: ${TABLE}.has_first_rejection ;;
    description: "Boolean for the cdd having a rejection email"
  }

  dimension: legal_entity_products {
    type: string
    sql: ${TABLE}.legal_entity_products ;;
    description: "array with the chosen products by the entity"
  }

  dimension: rejection_reasons {
    type: string
    sql: ${TABLE}.rejection_reasons ;;
    description: "distinct rejection reasons for the process"
  }

  dimension: number_rejections {
    type: number
    sql: ${TABLE}.number_rejections ;;
    description: "number of rejection reasons the cdd process had"
  }

  dimension: uploaded_documents {
    type: string
    sql: ${TABLE}.uploaded_documents ;;
    description: "distinct documents uploaded for the process"
  }

  dimension: number_uploaded_documents {
    type: number
    sql: ${TABLE}.number_uploaded_documents ;;
    description: "number of documents uploaded for the cdd process"
  }

  dimension: organization_cdd_flow {
    type: string
    sql: ${TABLE}.organization_cdd_flow ;;
    description: "flow the organization is going through"
  }

  dimension: is_transitioning_legal_entity {
    type: string
    sql: ${TABLE}.is_transitioning_legal_entity ;;
    description: "Boolean for legal entities labelled as transitioning to new CDD"
  }

  dimension_group: transitioning_label_created_at {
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
    sql: ${TABLE}.transitioning_label_created_at ;;
    description: "Timestamp for legal entity transitioning label"
  }

#}

}
