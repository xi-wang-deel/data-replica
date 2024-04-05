view: legalpad_customer_acquisition_costs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing_legalpad.legalpad_customer_acquisition_costs
    -- if prod -- analytics.dbt_marketing_legalpad.legalpad_customer_acquisition_costs
    ;;

  dimension: cac_surrogate_key {
    type: string
    sql: ${TABLE}."CAC_SURROGATE_KEY" ;;
  }

  dimension: channel_category {
    type: string
    sql: ${TABLE}."CHANNEL_CATEGORY" ;;
  }

  dimension: cost_per_deal {
    type: number
    sql: ${TABLE}."COST_PER_DEAL" ;;
    value_format_name: usd
  }

  dimension: cost_per_lead {
    type: number
    sql: ${TABLE}."COST_PER_LEAD" ;;
    value_format_name: usd
  }

  dimension: cost_per_opp {
    type: number
    sql: ${TABLE}."COST_PER_OPP" ;;
    value_format_name: usd
  }

  dimension_group: month {
    type: time
    timeframes: [
      raw,
      month
    ]
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: num_deals_booked {
    type: number
    sql: ${TABLE}."NUM_DEALS_BOOKED" ;;
  }

  dimension: num_leads_created {
    type: number
    sql: ${TABLE}."NUM_LEADS_CREATED" ;;
  }

  dimension: num_opps_created {
    type: number
    sql: ${TABLE}."NUM_OPPS_CREATED" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
