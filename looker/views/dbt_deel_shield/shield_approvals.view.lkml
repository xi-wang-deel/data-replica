view: shield_approvals {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.shield_approvals
    -- if prod -- analytics.dbt_deel_shield.shield_approvals
    ;;

# test
  dimension: _fivetran_deleted {
    type: yesno
    sql: ${TABLE}."_FIVETRAN_DELETED" ;;
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}."_FIVETRAN_SYNCED" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_name {
    type: string
    sql: ${TABLE}."CONTRACT_NAME" ;;
  }

  dimension: contract_scope {
    type: string
    sql: ${TABLE}."CONTRACT_SCOPE" ;;
  }

  dimension: additional_documents {
    type: string
    sql: ${TABLE}."ADDITIONAL_DOCUMENTS" ;;
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: special_clauses {
    type: string
    sql: ${TABLE}."SPECIAL_CLAUSES" ;;
  }

  dimension: notice_period {
    type: string
    sql: ${TABLE}."NOTICE_PERIOD" ;;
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

  dimension: deleted_at {
    type: string
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: shield_approval_id {
    type: number
    sql: ${TABLE}."SHIELD_APPROVAL_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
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
    drill_fields: [contract_name]
  }

  measure: sum_missing_scope {
    type: sum
    sql: case when ${contract_scope} is null or ${contract_scope} = 'no action required' then 0 else 1 end;;
  }

  measure: sum_missing_contract_name {
    type: sum
    sql: case when ${contract_name} is null or ${contract_name} = 'no action required' then 0 else 1 end;;
  }

  measure: sum_missing_job_title {
    type: sum
    sql: case when ${job_title} is null or ${job_title} = 'no action required' then 0 else 1 end;;
  }

  measure: sum_missing_additional_documents {
    type: sum
    sql: case when ${additional_documents} is null then 0 else 1 end;;
  }

  measure: sum_missing_seniority_level {
    type: sum
    sql: case when ${seniority_level} is null then 0 else 1 end;;
  }

  measure: sum_missing_special_clauses {
    type: sum
    sql: case when ${special_clauses} is null then 0 else 1 end;;
  }

  measure: sum_missing_notice_period {
    type: sum
    sql: case when ${notice_period} is null then 0 else 1 end;;
  }
}
