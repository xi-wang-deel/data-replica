view: contract_terminations {

  derived_table: {
    sql:
        select
            termination_id as contract_termination_id,
            contract_id,
            termination_reason_id,
            organization_id,
            ic_termination_initiated_by_profile_id as initiated_by_profile_id,
            ic_termination_letter_id as termination_letter_id,
            ic_termination_letter_file_id as termination_letter_file_id,
            termination_reason,
            termination_type,
            termination_description as description,
            ic_termination_frequency as frequency,
            ic_termination_initiated_by_side as initiated_by_side,
            ic_termination_cancel_signature_reason as cancel_signature_reason,
            ic_termination_signature_requirement_type as signature_requirement_type,
            is_termination_addressable as is_addressable,
            ic_is_termination_letter_signed as is_termination_letter_signed,
            termination_created_at as created_at,
            termination_updated_at as updated_at,
            ic_termination_letter_client_signed_at as termination_letter_client_signed_at,
            ic_termination_letter_worker_signed_at as termination_letter_worker_signed_at,
            ic_termination_letter_signed_at as termination_letter_signed_at,
            ic_termination_letter_created_at as termination_letter_created_at
        from
        -- if dev -- dev_analytics.dbt_contracts.fact_contract_terminations
        -- if prod -- analytics.dbt_contracts.fact_contract_terminations
        where contract_type_main = 'ic'
        ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACT_TERMINATION_ID" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: frequency {
    type: string
    sql: ${TABLE}."FREQUENCY" ;;
  }

  dimension: initiated_by_profile_id {
    type: number
    sql: ${TABLE}."INITIATED_BY_PROFILE_ID" ;;
  }

  dimension: initiated_by_side {
    type: string
    sql: ${TABLE}."INITIATED_BY_SIDE" ;;
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }

  dimension: termination_reason_id {
    type: number
    sql: ${TABLE}."TERMINATION_REASON_ID" ;;
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}."TERMINATION_TYPE" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}