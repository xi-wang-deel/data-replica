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
  }

  measure: count_contracts_at_risk {
    group_label: "Contract Measures"
    type: sum
    sql: ${TABLE}."CONTRACTS_AT_RISK" ;;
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

  # measure: contracts_new_inclusive {
  #   group_label: "Contract Measures"
  #   type: sum
  #   sql: ${TABLE}."CONTRACTS_NEW_INCLUSIVE" ;;
  # }
  # measure: contracts_returning {
  #   group_label: "Contract Measures"
  #   type: sum
  #   sql: ${TABLE}."CONTRACTS_RETURNING" ;;
  # }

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
    drill_fields: []

  }

  # measure: sum_mrr_new_inclusive {
  #   group_label: "MRR Measures"
  #   type: sum
  #   value_format_name: currency_value_format_2dec
  #   sql: ${TABLE}."MRR_NEW_INCLUSIVE" ;;
  # }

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

  # measure: sum_mrr_returning {
  #   group_label: "MRR Measures"
  #   type: sum
  #   value_format_name: currency_value_format_2dec
  #   sql: ${TABLE}."MRR_RETURNING" ;;
  # }

  measure: sum_mrr_upsell {
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_UPSELL" ;;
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

  dimension: org_key  {
    type: string
    hidden: no
    sql: ${analysed_month_month} || ${organization_id}  ;;
  }

  measure: count_orgs_active {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_ACTIVE" ;;
    sql_distinct_key: ${org_key} ;;
  }

  measure: count_orgs_at_risk {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_AT_RISK" ;;
    sql_distinct_key: ${org_key} ;;
  }

  measure: count_orgs_churned {
    group_label: "Organization Measures"
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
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
    drill_fields: []

  }

  measure: count_orgs_return {
    group_label: "Organization Measures"
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETURN" ;;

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

# Contract Level Churn and Retention Measures
  measure: contracts_retention {
    label: "% Contracts Retention"
    type:  number
    value_format_name: percent_2
    sql: ${count_contracts_retained} / nullif(${count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Retained Organization Details"  url: "{{ organization_contract_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
    link: {label: "Retained Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    type:  number
    value_format_name: percent_2
    sql: ${count_contracts_no_payment} / nullif(${count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Churn Organization Details"  url: "{{ organization_contract_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    link: {label: "Churn Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ contracts_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&pivots=churn_contracts.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: contracts_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, count_contracts_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_retained} / nullif(${sum_mrr_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Retained Organization Details"  url: "{{ organization_MRR_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
    link: {label: "Retained Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${sum_mrr_no_payment} / nullif(${sum_mrr_expected},0)   ;;
    link: {label: "Churn Organization Details"  url: "{{ organization_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    link: {label: "Churn Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\""}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
    {{ mrr_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&pivots=churn_contracts.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: mrr_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    type:  number
    value_format_name: percent_2
    sql:
    (${sum_mrr_expected} + ${sum_mrr_upsell} + ${sum_mrr_price_up} + ${sum_mrr_price_down} + ${sum_mrr_flat} + ${sum_mrr_no_payment} + ${sum_mrr_at_risk})
    / nullif(${sum_mrr_expected},0);;
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    link: {
      label: "NRR by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\", \"show_value_labels\" : true}' %}
      {{ nrr_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: nrr_by_contract_type_group {
    drill_fields: [contract_type_group, sum_mrr_upsell, sum_mrr_price_up, sum_mrr_flat, sum_mrr_price_down, sum_mrr_at_risk, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  # Organization Level Churn and Retention Measures
  measure: logo_retention {
    label: "% Logo Retention"
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_retained} / nullif(${count_orgs_expected},0)   ;;
    link: {label: "Churn Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_organizations.activity_type]<>\"churn\""}
  }

  measure: logo_churn {
    label: "% Logo Churn"
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churned} / nullif(${count_orgs_expected},0)   ;;
    link: {label: "Churn Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_organizations.activity_type]=\"churn\""}
    link: {
      label: "Churn by CS Tier"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ orgs_churn_by_cs_tier._link }}&vis_config={{ vis_config | encode_uri }}&sorts=dim_organization.csm_tier+desc&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: orgs_churn_by_cs_tier {
    drill_fields: [dim_organization.csm_tier, count_orgs_churned]
    hidden:yes
    sql: 1=1 ;;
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
