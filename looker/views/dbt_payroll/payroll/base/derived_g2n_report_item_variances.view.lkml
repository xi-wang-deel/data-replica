view: derived_g2n_report_item_variances {
  derived_table: {
    sql: with variance as (
      select c.payroll_event_id,
             c.experience_type,
             e.country_code,
             c.cycle_start_date,
             c.cycle_end_date,
             v.contract_id,
             v.g2n_report_item_variance_id,
             v.is_automated_explanation
      from DBT_PAYROLL.FACT_PAYROLL_CYCLES c
      left join DBT_PAYROLL.FACT_G2N_REPORT_ITEM_VARIANCES v
      on c.payroll_event_id = v.payroll_event_id
      left join DBT_POSTGRES_RDS.DIM_LEGAL_ENTITY e
      on c.payroll_legal_entity_id = e.legal_entity_id
      )

      select contract_id,
             experience_type,
             date_trunc(month, cycle_start_date) as cycle_month,
             country_code,
             count(distinct case when is_automated_explanation = true then g2n_report_item_variance_id end)/nullif(count(distinct g2n_report_item_variance_id),0) as auto_explanation_rate,
             count(distinct case when is_automated_explanation = true then g2n_report_item_variance_id end) as count_auto_explained_variances,
             count(distinct g2n_report_item_variance_id) as count_variances
      from variance
      group by 1, 2, 3, 4;;
  }


  dimension: contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension_group: cycle_start {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CYCLE_MONTH" ;;
  }

  dimension: auto_explanation_rate {
    type: number
    sql: ${TABLE}."AUTO_EXPLANATION_RATE" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  set: detail {
    fields: [
      contract_id,
      cycle_start_month,
      auto_explanation_rate
    ]
  }

  measure:  count_variances{
    type: sum
    sql: ${TABLE}."COUNT_VARIANCES" ;;
  }

  measure:  count_auto_explained_variances{
    type: sum
    sql: ${TABLE}."COUNT_AUTO_EXPLAINED_VARIANCES" ;;
  }

  measure: count_contracts_fully_auto_explained {
    type: count_distinct
    sql:  ${TABLE}."CONTRACT_ID";;
    filters: [auto_explanation_rate: "1"]
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
  }
  }
