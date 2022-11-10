view: churn_contracts {
  sql_table_name: "DBT_SUCCESS"."CHURN_CONTRACTS"
    ;;

# ============================================
# Main date field
  dimension_group: analysed_month {
    label: "Analyzed Month"
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }


# ============================================
# Contract Dimensions
  dimension: contract_activity_type {
    label: "Contract Activity Type"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_ACTIVITY_TYPE" ;;
  }

  dimension_group: contract_completed {
    label: "Contract Completed At"
    group_label: "Contract Dimensions"
    type: time
    timeframes: [
      date,
      month
    ]
    sql: ${TABLE}."CONTRACT_COMPLETED_AT" ;;
  }

  dimension_group: contract_first_month {
    label: "Contract First Month"
    group_label: "Contract Dimensions"
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_FIRST_MONTH" ;;
  }

  dimension: contract_id {
    label: "Contract ID"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type {
    label: "Contract Type"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    label: "Contract Type Group"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: contract_country {
    label: "Contract Country"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_COUNTRY" ;;
  }

  dimension: is_contract_completed {
    label: "Is Contract Completed"
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED" ;;
  }

  dimension: is_contract_completed_month {
    label: "Is Contract Completed Month"
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED_MONTH" ;;
  }

  dimension: contract_end_type {
    label: "Contract End Type"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_END_TYPE" ;;
  }

  dimension: is_contract_first_month {
    label: "Is Contract First Month"
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FIRST_MONTH" ;;
  }

  dimension: is_contract_free {
    label: "Is Contract Free"
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FREE" ;;
  }

  dimension: is_discount_end {
    label: "Is Discount End"
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_DISCOUNT_END" ;;
  }

  dimension: local_currency {
    label: "Local Currency"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."LOCAL_CURRENCY" ;;
  }

  dimension: revenue_stream {
    label: "Revenue Stream List"
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: is_upsell {
    hidden: yes
    type: yesno
    sql: ${contract_activity_type} = 'new' and ${churn_organizations.is_org_first_month} = 'no' ;;
  }

# ==============================================================================
# Hidden Fields - Organization Level fields
  dimension: organization_id {
    hidden: yes
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: min_analysed_month {
    description: "This field is used to gather the min analysed month in the organization derived table."
    hidden: yes
    type: min
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  measure: sum_mrr_expected_lag {
    hidden: yes
    type: sum
    sql: ${TABLE}."MRR_EXPECTED_LAG" ;;
  }

  measure: sum_mrr_at_risk_lag {
    hidden: yes
    type: sum
    sql: ${TABLE}."MRR_AT_RISK_LAG" ;;
  }

  measure: sum_mrr_realized_lag {
    hidden: yes
    type: sum
    sql: ${TABLE}."MRR_REALIZED_LAG" ;;
  }

# ============================================
# Contract Measures
  measure: count {
    label: "Count Contracts"
    group_label: "Contract Measures"
    type: count
    drill_fields: []
  }

  measure: count_contracts_active {
    label: "Count Contracts Active"
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_ACTIVE" ;;
  }

  measure: count_contracts_expected {
    label: "Count Contracts Expected"
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_EXPECTED" ;;
  }

  measure: count_contracts_retained {
    label: "Count Contracts Retained"
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_RETAINED" ;;
  }

  measure: count_contracts_new {
    label: "Count Contracts New"
    group_label: "Contract Measures"
    type: count
    filters: [contract_activity_type: "new, saved price up, saved price down, saved flat", is_upsell: "no"]
  }

  measure: count_contracts_upsell {
    label: "Count Contracts Upsell"
    group_label: "Contract Measures"
    type: count
    filters: [contract_activity_type: "new", is_upsell: "yes"]
  }

  measure: count_contracts_price_up{
    label: "Count Contracts Price Up"
    group_label: "Contract Measures"
    type: count
    filters: {
      field: contract_activity_type
      value: "price up, return price up"
    }
  }

  measure: count_contracts_price_down {
    label: "Count Contracts Price Down"
    group_label: "Contract Measures"
    type: count
    filters: {
      field: contract_activity_type
      value: "price down, return price down"
    }
  }

  measure: count_contracts_flat {
    label: "Count Contracts Flat"
    group_label: "Contract Measures"
    type: count
    filters: {
      field: contract_activity_type
      value: "flat, return flat"
    }
  }

  measure: count_contracts_at_risk {
    label: "Count Contracts At Risk"
    group_label: "Contract Measures"
    type: count
    filters: {
      field: contract_activity_type
      value: "at risk"
    }
  }

  measure: count_contracts_no_payment {
    label: "Count Contracts No Payment"
    group_label: "Contract Measures"
    type: count
    filters: {
      field: contract_activity_type
      value: "no payment"
    }
  }


# ============================================
# MRR measures
  measure: sum_mrr_realized {
    label: "Sum MRR Realized"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED" ;;
    # filters: [sum_mrr_realized: ">0"]
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_diff {
    label: "Sum MRR Diff"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_expected {
    label: "Sum MRR Expected"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_retained {
    label: "Sum MRR Retained "
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_RETAINED" ;;
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_new {
    label: "Sum MRR New"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: [contract_activity_type: "new, saved price up, saved price down, saved flat", is_upsell: "no"]
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_upsell {
    label: "Sum MRR Upsell"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: [contract_activity_type: "new", is_upsell: "yes"]
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_price_up{
    label: "Sum MRR Price Up"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: {
      field: contract_activity_type
      value: "price up, return price up"
    }
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_price_down {
    label: "Sum MRR Price Down"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: {
      field: contract_activity_type
      value: "price down, return price down"
    }
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_flat {
    label: "Sum MRR Flat"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: {
      field: contract_activity_type
      value: "flat, return flat"
    }
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_at_risk {
    label: "Sum MRR At Risk"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: {
      field: contract_activity_type
      value: "at risk"
    }
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"at risk\""}
    # drill_fields: [contract_MRR_details*]
  }

  measure: sum_mrr_no_payment {
    label: "Sum MRR No Payment"
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    filters: {
      field: contract_activity_type
      value: "no payment"
    }
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    # drill_fields: [contract_MRR_details*]
  }


# ============================================
# Contract Level Churn and Retention Measures
  measure: contracts_retention {
    label: "% Contracts Retention"
    type:  number
    value_format_name: percent_2
    sql: ${count_contracts_retained} / nullif(${count_contracts_expected},0)   ;;
    # drill_fields: [organization_MRR_details*]
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    type:  number
    value_format_name: percent_2
    sql: ${count_contracts_no_payment} / nullif(${count_contracts_expected},0)   ;;
    # drill_fields: [organization_MRR_details*]
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_retained} / nullif(${sum_mrr_expected},0)   ;;
    drill_fields: [organization_MRR_details*]
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${sum_mrr_no_payment} / nullif(${sum_mrr_expected},0)   ;;
    drill_fields: [organization_MRR_details*]
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    type:  number
    value_format_name: percent_2
    sql:
    (${sum_mrr_expected} + ${sum_mrr_upsell} + ${sum_mrr_price_up} + ${sum_mrr_price_down} + ${sum_mrr_flat} + ${sum_mrr_no_payment} + ${sum_mrr_at_risk})
    / nullif(${sum_mrr_expected},0);;
    drill_fields: [organization_MRR_details*]
  }


# ============================================
  measure: contract_MRR_details {
    drill_fields: [contract_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_MRR_details {
    drill_fields: [organization_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_contracts_details {
    drill_fields: [organization_contracts_details*]
    hidden:yes
    sql: 1=1 ;;
  }

# Drill sets
  set: contract_MRR_details {
    fields: [
      contract_id,
      contract_type_group,
      organization_id,
      contract_activity_type,
      contract_completed_date,
      contract_end_type,
      analysed_month_date,
      sum_mrr_expected,
      sum_mrr_realized,
      sum_mrr_diff,
      sum_mrr_retained
    ]
  }

  set: organization_MRR_details {
    fields: [
      organization_id,
      churn_organizations.activity_type,
      analysed_month_date,
      sum_mrr_new,
      sum_mrr_expected,
      sum_mrr_upsell,
      sum_mrr_price_up,
      sum_mrr_flat,
      sum_mrr_price_down,
      sum_mrr_at_risk,
      sum_mrr_no_payment,
      sum_mrr_retained,
      sum_mrr_realized
    ]
  }

  set: organization_contracts_details {
    fields: [
      organization_id,
      churn_organizations.activity_type,
      analysed_month_date,
      count_contracts_new,
      count_contracts_expected,
      count_contracts_upsell,
      count_contracts_price_up,
      count_contracts_flat,
      count_contracts_price_down,
      count_contracts_at_risk,
      count_contracts_no_payment,
      count_contracts_retained
    ]
  }

}
