view: churn_contracts {
  sql_table_name: "DBT_SUCCESS"."CHURN_CONTRACTS"
    ;;

  dimension_group: analysed_month {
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
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  measure: count_distinct_months {
    type: count_distinct
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension: churned_reason {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."CHURNED_REASON" ;;
  }

  dimension: churned_sub_reason {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."CHURNED_SUB_REASON" ;;
  }

  dimension: contract_activity_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_ACTIVITY_TYPE" ;;
  }

  dimension_group: contract_completed {
    group_label: "Contract Dimensions"
    type: time
    timeframes: [
      date
    ]
    sql: ${TABLE}."CONTRACT_COMPLETED_AT" ;;
  }

  dimension: contract_country {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_COUNTRY" ;;
  }

  dimension: contract_end_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_END_TYPE" ;;
  }

  dimension_group: contract_first_month {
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
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_status {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: contract_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  measure: count_contracts_realized {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_REALIZED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_at_risk {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_AT_RISK" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"at risk\""}
  }

  measure: count_contracts_expected {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_EXPECTED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_flat {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_FLAT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_flat]=\"yes\""}
  }

  measure: count_contracts_new {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_new]=\"yes\""}
  }

  measure: count_contracts_no_payment {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_NO_PAYMENT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
  }

  measure: count_contracts_price_down {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_DOWN" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_price_down]=\"yes\""}
  }

  measure: count_contracts_price_up {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_UP" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_price_up]=\"yes\""}
  }

  measure: count_contracts_retained {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_RETAINED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_upsell {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_UPSELL" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"upsell\""}
  }

  measure: count_contracts_negative {
    group_label: "Contract Measures"
    type: number
    sql: ${count_contracts_at_risk} + ${count_contracts_price_down} + ${count_contracts_no_payment} ;;
  }

  dimension: is_contract_completed {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED" ;;
  }

  dimension: is_contract_completed_month {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED_MONTH" ;;
  }

  dimension: is_contract_first_month {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FIRST_MONTH" ;;
  }

  dimension: is_contract_free {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FREE" ;;
  }

  dimension: is_contract_saved {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_SAVED" ;;
  }

  dimension: is_discount_end {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_DISCOUNT_END" ;;
  }

  dimension: is_org_first_month {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ORG_FIRST_MONTH" ;;
  }

  dimension: local_currency {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."LOCAL_CURRENCY" ;;
  }

  measure: sum_mrr_at_risk {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_AT_RISK" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"at risk\""}
  }

  measure: sum_mrr_diff {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_expected {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_flat {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_FLAT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_flat]=\"yes\""}
  }

  measure: sum_mrr_new {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NEW" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_new]=\"yes\""}
  }

  measure: sum_mrr_no_payment {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
  }

  measure: sum_mrr_price_down {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_DOWN" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_price_down]=\"yes\""}
  }

  measure: sum_mrr_price_up {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_UP" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_contracts.is_contract_price_up]=\"yes\""}
  }

  measure: sum_mrr_realized {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_retained {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_RETAINED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_negative {
    group_label: "MRR Measures"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${sum_mrr_no_payment} + ${sum_mrr_price_down} + ${sum_mrr_at_risk} ;;
  }

  measure: sum_mrr_upsell {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_UPSELL" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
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
    link: {
      label: "Organization Churn Summary"
      url: "https://deel.cloud.looker.com/dashboards/1009?Grouping={{ _filters['churn_contracts.grouping'] | url_encode }}&Organization+ID={{ value }}&Analysed+Month={{ _filters['churn_contracts.analysed_month_month'] | url_encode }}&Grouping={{ _filters['churn_contracts.grouping'] | url_encode }}"
      # url: "https://deel.cloud.looker.com/dashboards/1009?Organization+ID={{ value }}"

    }
  }

  dimension_group: org_first_month {
    group_label: "Organization Dimensions"
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ORG_FIRST_MONTH" ;;
  }

  dimension_group: prev_org_churn_month {
    group_label: "Organization Dimensions"
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PREV_ORG_CHURN_MONTH" ;;
  }

  dimension: org_key  {
    type: string
    hidden: yes
    sql: ${analysed_month_month} || ${organization_id}  ;;
  }

  dimension: is_org_churn_final  {
    type: yesno
    sql: ${TABLE}."IS_ORG_CHURN_FINAL" ;;
  }

  dimension: exclude_current_month  {
    type: yesno
    sql: ${TABLE}."ANALYSED_MONTH" != date_trunc(month, current_date()) ;;
  }

  measure: count_orgs_active {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_ACTIVE" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
  }

  measure: count_orgs_at_risk {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_AT_RISK" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"at risk\""}
  }

  measure: count_orgs_churned {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"churn\""}
  }

  measure: count_orgs_contraction {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CONTRACTION" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"contraction\""}
  }

  measure: count_orgs_expected {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
  }

  measure: count_orgs_flat {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_FLAT" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"flat\""}
  }

  measure: count_orgs_growth {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_GROWTH" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"growth\""}
  }

  measure: count_orgs_new {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_NEW" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.is_org_new]=\"yes\""}
  }

  measure: count_orgs_retained {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETAINED" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
    drill_fields: []

  }

  measure: count_orgs_return {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETURN" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"return after risk\""}
  }

  dimension: revenue_stream {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }





  dimension: is_org_new {
    type: yesno
    hidden: yes
    sql: ${organization_activity_type} in ('new', 'return after churn');;
  }

  dimension: is_contract_new{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('new', 'saved flat', 'saved price up', 'saved price down');;
  }

  dimension: is_contract_flat{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('flat', 'return flat');;
  }

  dimension: is_contract_price_down{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price down', 'return price down');;
  }

  dimension: is_contract_price_up{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price up', 'return price up');;
  }


    measure: contract_MRR_details {
    drill_fields: [contract_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: contract_monthly_MRR_details {
    drill_fields: [contract_monthly_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_MRR_details {
    drill_fields: [organization_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_monthly_MRR_details {
    drill_fields: [organization_monthly_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_contract_details {
    drill_fields: [organization_contract_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_monthly_contract_details {
    drill_fields: [organization_monthly_contract_details*]
    hidden:yes
    sql: 1=1 ;;
  }

# Drill sets
  set: contract_MRR_details {
    fields: [
      contract_id,
      organization_id,
      count_distinct_months,
      sum_mrr_expected,
      sum_mrr_realized,
      sum_mrr_diff,
      sum_mrr_retained
    ]
  }

  set: contract_monthly_MRR_details {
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
      count_distinct_months,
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

  set: organization_monthly_MRR_details {
    fields: [
      organization_id,
      organization_activity_type,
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

  set: organization_contract_details {
    fields: [
      organization_id,
      count_distinct_months,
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

  set: organization_monthly_contract_details {
    fields: [
      organization_id,
      organization_activity_type,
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
