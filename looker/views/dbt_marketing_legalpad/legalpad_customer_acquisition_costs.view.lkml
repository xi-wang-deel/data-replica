view: legalpad_customer_acquisition_costs {
  sql_table_name: "DBT_MARKETING_LEGALPAD"."LEGALPAD_CUSTOMER_ACQUISITION_COSTS"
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
  }

  dimension: cost_per_lead {
    type: number
    sql: ${TABLE}."COST_PER_LEAD" ;;
  }

  dimension: cost_per_opp {
    type: number
    sql: ${TABLE}."COST_PER_OPP" ;;
  }

  dimension_group: month {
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
    sql: ${TABLE}.CAST(${TABLE}."MONTH" AS TIMESTAMP_NTZ) ;;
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
