view: fact_saas_fees {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_saas_fees
    -- if prod -- analytics.dbt_postgres_rds.fact_saas_fees
    ;;


############    DIMENSIONS        ##############

  dimension: saas_fees_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}."SAAS_FEES_ID" ;;
  }

  dimension: contract_id {
    hidden: yes
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_id {
    hidden: yes
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: reason_for_trial {
    type: string
    sql: ${TABLE}."REASON_FOR_TRIAL" ;;
  }

  dimension_group: trial_end {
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
    sql: ${TABLE}."TRIAL_END_AT" ;;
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

  dimension_group: deleted {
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
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: pricing_type {
    type: string
    sql: ${TABLE}."PRICING_TYPE" ;;
  }

  dimension: saas_fee_pricing {
    type: string
    sql: ${TABLE}."SAAS_FEE_PRICING" ;;
  }

  dimension: deel_fee_percent {
    type: string
    value_format: "0.00\%"
    sql: ${TABLE}."DEEL_FEE_PERCENT" ;;
  }


############    MEASURES        ##############

  measure: count {
    type: count
    drill_fields: []
  }


  measure: sum_transactions_amount_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${amount};;
    drill_fields: []
  }

  measure: count_distinct_teams {
    type: count_distinct
    sql:  ${team_id} ;;
  }



############    CUSTOM MEASURES       ##############


}
