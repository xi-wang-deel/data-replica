view: churn_and_retention_quarterly_aggregate {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_QUARTERLY_AGGREGATE" ;;

  dimension_group: analysed_quarter {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_QUARTER" ;;
  }
  dimension: contract_activity_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_ACTIVITY_TYPE" ;;
  }
  dimension: contract_first_quarter {
    group_label: "Contract Dimensions"
    type: date
    sql: ${TABLE}."CONTRACT_FIRST_QUARTER" ;;
  }
  dimension: contract_id {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }


  dimension: org_key  {
    type: string
    hidden: yes
    sql: ${analysed_quarter_date} || ${organization_id}  ;;
  }
  measure: count_current_months {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CURRENT_MONTHS" ;;
  }

  measure: count_contracts_expected {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_EXPECTED" ;;
  }
  measure: count_contracts_flat {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_FLAT" ;;
  }
  measure: count_contracts_new {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW" ;;
  }
  measure: count_contracts_no_payment {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_NO_PAYMENT" ;;
  }
  measure: count_contracts_price_down {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_DOWN" ;;
  }
  measure: count_contracts_price_up {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_UP" ;;
  }
  measure: count_contracts_realized {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_REALIZED" ;;
  }
  measure: count_contracts_retained {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_RETAINED" ;;
  }
  measure: count_contracts_upsell {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_UPSELL" ;;
  }
  dimension: is_contract_churn_final {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_CHURN_FINAL" ;;
  }
  dimension: is_contract_first_quarter {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FIRST_QUARTER" ;;
  }

  dimension: is_contract_saved {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_SAVED" ;;
  }
  dimension: is_org_churn_final {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ORG_CHURN_FINAL" ;;
  }
  dimension: is_org_first_quarter {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ORG_FIRST_QUARTER" ;;
  }
  measure: sum_mrr_diff {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
  }
  measure: sum_mrr_expected {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
  }
  measure: sum_mrr_flat {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_FLAT" ;;
  }
  measure: sum_mrr_new {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NEW" ;;
  }
  measure: sum_mrr_no_payment {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }
  measure: sum_mrr_price_down {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_DOWN" ;;
  }
  measure: sum_mrr_price_up {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_UP" ;;
  }
  measure: sum_mrr_realized {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED" ;;
  }
  measure: sum_mrr_retained {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_RETAINED" ;;
  }
  measure: sum_mrr_upsell {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_UPSELL" ;;
  }
  dimension: org_first_quarter {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."ORG_FIRST_QUARTER" ;;
  }
  dimension: organization_activity_type {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ACTIVITY_TYPE" ;;
  }
  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  measure: count_orgs_active {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_ACTIVE" ;;
  }
  measure: count_orgs_churned {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }
  measure: count_orgs_contraction {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CONTRACTION" ;;
  }
  measure: count_orgs_expected {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
  }
  measure: count_orgs_flat {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_FLAT" ;;
  }
  measure: count_orgs_growth {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_GROWTH" ;;
  }
  measure: count_orgs_new {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_NEW" ;;
  }
  measure: count_orgs_retained {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETAINED" ;;
  }
  dimension: prev_org_churn_quarter {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."PREV_ORG_CHURN_QUARTER" ;;
  }
  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
















# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Retention Metrics start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

# Contract Level Churn and Retention Measures
  measure: contracts_retention {
    label: "% Contracts Retention"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.count_contracts_retained} / nullif(${churn_and_retention_quarterly_aggregate.count_contracts_expected},0)   ;;
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.count_contracts_no_payment} / nullif(${churn_and_retention_quarterly_aggregate.count_contracts_expected},0)   ;;
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.sum_mrr_retained} / nullif(${churn_and_retention_quarterly_aggregate.sum_mrr_expected},0)   ;;
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.sum_mrr_no_payment} / nullif(${churn_and_retention_quarterly_aggregate.sum_mrr_expected},0)   ;;
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql:
    (${churn_and_retention_quarterly_aggregate.sum_mrr_expected} + ${churn_and_retention_quarterly_aggregate.sum_mrr_upsell} + ${churn_and_retention_quarterly_aggregate.sum_mrr_price_up} - ${churn_and_retention_quarterly_aggregate.sum_mrr_price_down} + ${churn_and_retention_quarterly_aggregate.sum_mrr_flat} - ${churn_and_retention_quarterly_aggregate.sum_mrr_no_payment})
    / nullif(${churn_and_retention_quarterly_aggregate.sum_mrr_expected},0);;
  }

  # organization Level Churn and Retention Measures
  measure: logo_retention {
    label: "% Logo Retention"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.count_orgs_retained} / nullif(${churn_and_retention_quarterly_aggregate.count_orgs_expected},0)   ;;
  }

  measure: logo_churn {
    label: "% Logo Churn"
    group_label: "Retention Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention_quarterly_aggregate.count_orgs_churned} / nullif(${churn_and_retention_quarterly_aggregate.count_orgs_expected},0)   ;;
  }


# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Retention Metrics end
# ------------------------------------------------------------------------------------------
# ----

}
