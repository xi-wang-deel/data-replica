view: legalpad_case_revenue {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.legalpad_case_revenue
        -- if prod -- analytics.dbt_mobility.legalpad_case_revenue
    ;;

  dimension_group: case_create {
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
    sql: ${TABLE}."CASE_CREATE_DATE" ;;
  }

  dimension: case_owner {
    type: string
    sql: ${TABLE}."CASE_OWNER" ;;
  }

  dimension: case_owner_id {
    type: string
    sql: ${TABLE}."CASE_OWNER_ID" ;;
  }

  dimension: case_rev_surrogate_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."CASE_REV_SURROGATE_KEY" ;;
  }

  dimension: case_stage {
    type: string
    sql: ${TABLE}."CASE_STAGE" ;;
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}."CASE_STATUS" ;;
  }

  dimension: case_substage {
    type: string
    sql: ${TABLE}."CASE_SUBSTAGE" ;;
  }

  dimension: case_subject {
    type: string
    sql: ${TABLE}."CASE_SUBJECT" ;;
  }

  dimension: case_type {
    type: string
    sql: ${TABLE}."CASE_TYPE" ;;
  }

  dimension_group: contribution {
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
    sql: ${TABLE}."CONTRIBUTION_DATE" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: service_price_contribution {
    type: number
    sql: ${TABLE}."SERVICE_PRICE_CONTRIBUTION" ;;
  }

  dimension: sf_case_id {
    type: string
    sql: ${TABLE}."SF_CASE_ID" ;;
  }

### measures

  measure: count {
    type: count
    drill_fields: [product_name]
  }

  measure: revenue_contribution_sum {
    type: sum
    sql: case when ${contribution_date} is not null then ${service_price_contribution} else 0 end;;
    value_format_name: usd
    drill_fields: [standard_drill_set*]
  }

  measure: total_revenue_sum {
    type: sum
    sql: ${service_price_contribution};;
    value_format_name: usd
    drill_fields: [standard_drill_set*]
  }

### Drill Sets ####

  set: standard_drill_set {
    fields: [case_owner, job_title, case_subject, case_type, case_stage, case_status, product_name, contribution_date, service_price_contribution]
  }
}
