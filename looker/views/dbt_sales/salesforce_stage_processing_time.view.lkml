view: salesforce_stage_processing_time {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales.salesforce_stage_processing_time
    -- if prod -- analytics.dbt_sales.salesforce_stage_processing_time
    ;;

  dimension: opportunity_id {
    primary_key: yes
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension_group: pre_qualification_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_SALESQUALIFIED_DATE" ;;
  }

  dimension_group: sales_qualified_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_SALESQUALIFIED_DATE" ;;
  }

  dimension_group: evaluation_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_EVALUATION_DATE" ;;
  }

  dimension_group: proposal_negotiation_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PROPOSALNEGOTIATION_DATE" ;;
  }

  dimension_group: mutual_agreement_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_MUTUALAGREEMENT_DATE" ;;
  }

  dimension_group: onboarding_start {
    type: time
    group_label: "Stage Start Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_ONBOARDING_DATE" ;;
  }

  dimension: days_in_pre_qualification {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_PREQUALIFICATION" ;;
  }

  dimension: days_in_sales_qualified {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_SALESQUALIFIED" ;;
  }

  dimension: days_in_evaluation {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_EVALUATION" ;;
  }

  dimension: days_in_proposal_negotiation {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_PROPOSALNEGOTIATION" ;;
  }

  dimension: days_in_mutual_agreement {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_MUTUALAGREEMENT" ;;
  }

  dimension: days_in_onboarding {
    type: number
    group_label: "Total Days in Stage"
    sql: ${TABLE}."DAYS_IN_ONBOARDING" ;;
  }

  measure: sum_days_in_pre_qualification {
    type: sum
    group_label: "Total Days in Stage"
    sql: $days_in_pre_qualification} ;;
  }

  measure: sum_days_in_sales_qualified {
    type: sum
    group_label: "Total Days in Stage"
    sql: ${days_in_sales_qualified} ;;
  }

  measure: sum_days_in_evaluation {
    type: sum
    group_label: "Total Days in Stage"
    sql: ${days_in_evaluation} ;;
  }

  measure: sum_days_in_proposal_negotiation {
    type: sum
    group_label: "Total Days in Stage"
    sql: ${days_in_proposal_negotiation} ;;
  }

  measure: sum_days_in_mutual_agreement {
    type: sum
    group_label: "Total Days in Stage"
    sql: ${days_in_mutual_agreement} ;;
  }

  measure: sum_days_in_onboarding {
    type: sum
    group_label: "Total Days in Stage"
    sql: ${days_in_onboarding} ;;
  }

}
