view: organization_monthly_growth_revenue {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.organization_monthly_growth_revenue
    -- if prod -- analytics.dbt_product.organization_monthly_growth_revenue
    ;;

  drill_fields: [organization_monthly_growth_revenue_id]

  dimension: organization_monthly_growth_revenue_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ORGANIZATION_MONTHLY_GROWTH_REVENUE_ID" ;;
  }

  dimension: avg_monthly_revenue_growth_per_organization {
    type: number
    sql: ${TABLE}."AVG_MONTHLY_REVENUE_GROWTH_PER_ORGANIZATION" ;;
  }

  dimension: avg_months_tenure_per_org {
    type: number
    sql: ${TABLE}."AVG_MONTHS_TENURE_PER_ORG" ;;
  }

  dimension: avg_revenue_in_usd {
    type: number
    sql: ${TABLE}."AVG_REVENUE_IN_USD" ;;
  }

  dimension: count_churned {
    type: number
    sql: ${TABLE}."COUNT_CHURNED" ;;
  }

  dimension: count_orgs {
    type: number
    sql: ${TABLE}."COUNT_ORGS" ;;
  }

  dimension: customer_tier {
    type: string
    sql: ${TABLE}."CUSTOMER_TIER" ;;
  }

  dimension: median_monthly_revenue_growth_per_organization {
    type: number
    sql: ${TABLE}."MEDIAN_MONTHLY_REVENUE_GROWTH_PER_ORGANIZATION" ;;
  }

  dimension: median_months_tenure_per_org {
    type: number
    sql: ${TABLE}."MEDIAN_MONTHS_TENURE_PER_ORG" ;;
  }

  dimension_group: month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MONTH_DATE" ;;
  }

  dimension: pct_churned {
    type: number
    sql: ${TABLE}."PCT_CHURNED" ;;
  }

  dimension: total_monthly_revenue_growth {
    type: number
    sql: ${TABLE}."TOTAL_MONTHLY_REVENUE_GROWTH" ;;
  }

  dimension: total_revenue_in_usd {
    type: number
    sql: ${TABLE}."TOTAL_REVENUE_IN_USD" ;;
  }

  ###### MEASURES ######

  measure: count {
    type: count
    drill_fields: [organization_monthly_growth_revenue_id]
  }

  measure: total_clv {
    type: sum
    sql: ${total_revenue_in_usd} ;;
    drill_fields: [organization_monthly_growth_revenue_id]
  }

  measure: avg_clv {
    type: average
    sql: ${avg_revenue_in_usd} ;;
    drill_fields: [organization_monthly_growth_revenue_id]
  }

}
