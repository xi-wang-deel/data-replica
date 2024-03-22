view: rpt_net_revenue_retention_agg {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.rpt_net_revenue_retention_agg
    -- if prod -- analytics.dbt_success.rpt_net_revenue_retention_agg
    ;;

  dimension_group: analysed_month {
    description: "Month of revenue activity, using revenue date from the revenues table"
    type: time
    timeframes: [date, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }
  measure: sum_mrr_expected_quarter {
    description: "Total from multiplying the MRR realized 2 months prior by 3"
    group_label: "NRR Quarterly"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED_QUARTER" ;;
  }
  measure: sum_mrr_expected_year {
    description: "Total from multiplying the MRR realized 11 months prior by 12"
    group_label: "NRR Yearly"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED_YEAR" ;;
  }
  measure: sum_mrr_realized_quarter {
    description: "Total MRR realized in the rolling 3 months, presented for every month of activity"
    group_label: "NRR Quarterly"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED_QUARTER" ;;
  }
  measure: sum_mrr_realized_year {
    description: "Total MRR realized in the rolling 12 months, presented for every month of activity"
    group_label: "NRR Yearly"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED_YEAR" ;;
  }
  dimension: organization_id {
    description: "Unique identifier on Deel Admin"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: mrr_in_usd {
    description: "Revenues realized from revenue streams labeled as Monthly Recurring Revenue"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_IN_USD" ;;
  }
  measure: sum_mrr_in_usd {
    description: "Revenues realized from revenue streams labeled as Monthly Recurring Revenue"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_IN_USD" ;;
  }
  measure: net_revenue_retention_quarter {
    description: "Revenue retention within the cohort of clients active 2 months prior to a given month. Sum of revenue realized from cohort over last 3 months, divided by the projected quarterly spend from the total during the first month in the period,"
    group_label: "NRR Quarterly"
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_realized_quarter} / nullif(${sum_mrr_expected_quarter}, 0)  ;;
  }
  measure: net_revenue_retention_year {
    description: "Revenue retention within the cohort of clients active 11 months prior to a given month. Sum of revenue realized from cohort over last 12 months, divided by the projected anual spend from the total during the first month in the period,"
    group_label: "NRR Yearly"
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_realized_year} / nullif(${sum_mrr_expected_year}, 0)  ;;
  }

  measure: net_revenue_retention_quarter_goal {
    description: "Deel's goal value for Net Revenue Retention during Q4'2023. Value set to 110%."
    group_label: "NRR Quarterly"
    type: number
    value_format_name: percent_2
    sql: 1.10 ;;
  }
}
