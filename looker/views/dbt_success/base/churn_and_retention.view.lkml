view: churn_and_retention {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION"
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
    description: "Count of unique months."
    type: count_distinct
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension: churned_reason {
    group_label: "Organization Dimensions"
    description: "Churn reason pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_REASON" ;;
  }

  dimension: churned_sub_reason {
    group_label: "Organization Dimensions"
    description: "Churn sub reason pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_SUB_REASON" ;;
  }

  dimension: churned_addressable {
    group_label: "Organization Dimensions"
    description: "Churn addressable flag pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_ADDRESSABLE" ;;
  }

  dimension: contract_activity_type {
    group_label: "Contract Dimensions"
    description: "Contract level activity defined using monthly revenue comparisons."
    type: string
    sql: ${TABLE}."CONTRACT_ACTIVITY_TYPE" ;;
  }

  dimension_group: contract_completed {
    group_label: "Contract Dimensions"
    description: "Date that a contract was completed, pulled from contract dataset."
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
    description: "Displays the type of contract end - whether it was a natural end, resignation, or termination."
    type: string
    sql: ${TABLE}."CONTRACT_END_TYPE" ;;
  }

  dimension: contract_end_reason {
    group_label: "Contract Dimensions"
    description: "Provides more context into the reasoning for why a contract ended."
    type: string
    sql: ${TABLE}."CONTRACT_END_REASON" ;;
  }

  dimension_group: contract_first_month {
    group_label: "Contract Dimensions"
    description: "First month that a contract generated a revenue record for the SaaS streams."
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
    description: "Current status of contract."
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: contract_type {
    group_label: "Contract Dimensions"
    description: "Specific product type of contract."
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    group_label: "Contract Dimensions"
    description: "Group that contract type belongs. Shortened version for contract type."
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  measure: count_contracts_realized {
    group_label: "Contract Measures"
    description: "Count of contract that generated revenue records in a given month."
    type: sum
    sql: ${TABLE}."CONTRACTS_REALIZED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_at_risk {
    group_label: "Contract Measures"
    description: "Count of contract that missed one month of payment, generating no revenue record."
    type: sum
    sql: ${TABLE}."CONTRACTS_AT_RISK" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: count_contracts_expected {
    group_label: "Contract Measures"
    description: "Count of contract expected in a given month. Note that we only stop expecting a contract after it misses a second consecutive month of generating revenue. If a contract is at risk, we will continue to expect it in the following month."
    type: sum
    sql: ${TABLE}."CONTRACTS_EXPECTED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_flat {
    group_label: "Contract Measures"
    description: "Count of contract that generated either the same local of US revenue when comparing to the previous month."
    type: sum
    sql: ${TABLE}."CONTRACTS_FLAT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_flat]=\"yes\""}
  }

  measure: count_contracts_new {
    group_label: "Contract Measures"
    description: "This includes both, contracts created during an organizations first month, as well as contracts saved after two months of no revenue."
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_new]=\"yes\""}
  }

  measure: count_contracts_no_payment {
    group_label: "Contract Measures"
    description: "Count of contracts with no revenue records for two consecutive months."
    type: sum
    sql: ${TABLE}."CONTRACTS_NO_PAYMENT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"no payment\""}
  }

  measure: count_contracts_price_down {
    group_label: "Contract Measures"
    description: "Count of contracts that have a revenue decrease in a given month. This also includes contracts returning, after an at risk event, at a lower value than expected."
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_DOWN" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_price_down]=\"yes\""}
  }

  measure: count_contracts_price_up {
    group_label: "Contract Measures"
    description: "Count of contracts that have a revenue increase in a given month. This also includes contracts returning, after an at risk event, at a higher value than expected."
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_UP" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_price_up]=\"yes\""}
  }

  measure: count_contracts_retained {
    group_label: "Contract Measures"
    description: "Count of contracts that exists at both, the beginning and end of a given month. Note we include at risk contracts in retained as we only report on churn after two months."
    type: sum
    sql: ${TABLE}."CONTRACTS_RETAINED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_upsell {
    group_label: "Contract Measures"
    description: "Count of contracts with first revenue record, for existing organizations only."
    type: sum
    sql: ${TABLE}."CONTRACTS_UPSELL" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"upsell\""}
  }

  measure: count_contracts_negative {
    group_label: "Contract Measures"
    description: "Count of contracts from negative changes (price down, at risk, no payment). Not including FX changes."
    type: number
    sql: ${count_contracts_at_risk} + ${count_contracts_price_down} + ${count_contracts_no_payment} ;;
  }

  dimension: is_contract_completed {
    group_label: "Contract Dimensions"
    description: "Boolean field that displays whether a contract was completed in a given month."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED" ;;
  }

  dimension: is_contract_completed_month {
    group_label: "Contract Dimensions"
    description: "Boolean that displays whether a month is the month a contract was marked complete."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED_MONTH" ;;
  }

  dimension: is_contract_first_month {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a month is the contracts first generated revenue."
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
    description: "Boolean that displays if a contract is returning after a no payment event."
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
    description: "Boolean that displays if a month is the first month an organization generated revenue."
    type: yesno
    sql: ${TABLE}."IS_ORG_FIRST_MONTH" ;;
  }

  dimension: is_org_integrated {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any integration enabled the month prior to analysed month."
    type: yesno
    sql: ${TABLE}."IS_ORG_INTEGRATED" ;;
  }

  dimension: org_integration_types {
    group_label: "Organization Dimensions"
    description: "List of integration types the organization had the month prior to the analysed month"
    type: string
    sql: ${TABLE}."ORG_INTEGRATION_TYPES" ;;
  }

  dimension: local_currency {
    group_label: "Contract Dimensions"
    description: "List of local currencies for a contract's revenue records in a given month."
    type: string
    sql: ${TABLE}."LOCAL_CURRENCY" ;;
  }

  measure: sum_mrr_at_risk {
    group_label: "MRR Measures"
    description: "Sum of expected MRR lost due to contracts missing payment for first month."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_AT_RISK" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: sum_mrr_diff {
    group_label: "MRR Measures"
    description: "Sum of MRR change between expected and realized."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_DIFF" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_expected {
    group_label: "MRR Measures"
    description: "Sum of MRR present at the beginning of a given month. Note that we only stop expecting MRR when a contract moves to no payment. This means we will continue to expect MRR event when a contract moves to at risk."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_flat {
    group_label: "MRR Measures"
    description: "Sum of MRR changes that occur on flat contracts. As these contract are flat, this represents FX changes in non USD transactions."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_FLAT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_flat]=\"yes\""}
  }

  measure: sum_mrr_new {
    description: "Sum of MRR realized for new contracts and saved contracts."
    group_label: "MRR Measures"
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NEW" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_new]=\"yes\""}
  }

  measure: sum_mrr_no_payment {
    group_label: "MRR Measures"
    description: "Sum of expected MRR lost due to contracts missing a second month of generating revenue."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"no payment\""}
  }

  measure: sum_mrr_price_down {
    group_label: "MRR Measures"
    description: "Sum of MRR decrease due to revenue changes. This includes monthly changes and contracts returning for less revenue after an at risk event."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_DOWN" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_price_down]=\"yes\""}
  }

  measure: sum_mrr_price_up {
    group_label: "MRR Measures"
    description: "Sum of MRR increase due to revenue changes. This includes monthly changes and contracts returning for more revenue after an at risk event."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_PRICE_UP" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}&f[churn_and_retention.is_contract_price_up]=\"yes\""}
  }

  measure: sum_mrr_realized {
    group_label: "MRR Measures"
    description: "Sum of MRR (SaaS revenue) realized in a given month."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_REALIZED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_retained {
    group_label: "MRR Measures"
    description: "Sum of MRR that exists at both, the beginning and end of a given month. Note we include at risk revenue in retained as we only report on churn after two months."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_RETAINED" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_negative {
    group_label: "MRR Measures"
    description: "Sum of MRR from negative changes. Not including FX changes."
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${sum_mrr_no_payment} + ${sum_mrr_price_down} + ${sum_mrr_at_risk} ;;
  }

  measure: sum_mrr_upsell {
    group_label: "MRR Measures"
    description: "Sum of MRR generated from new contracts at existing organizations."
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_UPSELL" ;;
    link: {label: "Organization Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  dimension: organization_activity_type {
    group_label: "Organization Dimensions"
    description: "Organization level activity defined using monthly revenue comparisons, as well as contract counts."
    type: string
    sql: ${TABLE}."ORGANIZATION_ACTIVITY_TYPE" ;;
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    # link: {
    #   label: "Organization Churn Summary"
    #   url: "https://deel.cloud.looker.com/dashboards/1009?Grouping={{ _filters['churn_and_retention.grouping'] | url_encode }}&Organization+ID={{ value }}&Analysed+Month={{ _filters['churn_and_retention.analysed_month_month'] | url_encode }}&Grouping={{ _filters['churn_and_retention.grouping'] | url_encode }}"
    #   # url: "https://deel.cloud.looker.com/dashboards/1009?Organization+ID={{ value }}"

    # }
  }

  dimension_group: org_first_month {
    group_label: "Organization Dimensions"
    description: "Date for organization first revenue record."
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
    description: "If previous record for organization was a churn event, this field will populate that date on the current record."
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
    group_label: "Organization Dimensions"
    description: "Boolean that displays if an organization's churn event is a final event - meaning they have not continued to generate SaaS revenue at a later date."
    type: yesno
    sql: ${TABLE}."IS_ORG_CHURN_FINAL" ;;
  }

  dimension: is_contract_churn_final  {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a contracts's no_payment / churn event is a final event - meaning they have not continued to generate SaaS revenue at a later date."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_CHURN_FINAL" ;;
  }

  dimension: is_excluding_last_3_months{
    group_label: "Date Dimensions"
    description: "Filter by Yes to remove the latest 3 completed months from the window."
    type: yesno
    sql: ${TABLE}."ANALYSED_MONTH" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  measure: count_orgs_active {
    group_label: "Organization Measures"
    description: "Count of organizations that were generating revenue, or at risk, in a given month."
    type: sum_distinct
    sql: ${TABLE}."ORGS_ACTIVE" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
  }

  measure: count_orgs_at_risk {
    group_label: "Organization Measures"
    description: "Count of organizations that generated no revenue, and only have contracts at risk."
    type: sum_distinct
    sql: ${TABLE}."ORGS_AT_RISK" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: count_orgs_churned {
    group_label: "Organization Measures"
    description: "Count of organizations that generated no revenue, with all contracts as no payment."
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"churn\""}
  }

  measure: count_orgs_contraction {
    group_label: "Organization Measures"
    description: "Count of organizations with less revenue realized than expected."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CONTRACTION" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"contraction\""}
  }

  measure: count_orgs_expected {
    group_label: "Organization Measures"
    description: "Count of organizations present at the beginning of the month. This does not include new and return after churn organizations."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
  }

  measure: count_orgs_flat {
    group_label: "Organization Measures"
    description: "Count of organizations with change in revenue between +/-1 dollar. This does not include FX, so organizations with only FX changes will be categorized as flat."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_FLAT" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"flat\""}
  }

  measure: count_orgs_growth {
    group_label: "Organization Measures"
    description: "Count of organizations with more revenue realized than expected."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_GROWTH" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"growth\""}
  }

  measure: count_orgs_new {
    group_label: "Organization Measures"
    description: "Count of organizations that are in their first month of activity, or returning after a churn."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_NEW" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.is_org_new]=\"yes\""}
  }

  measure: count_orgs_retained {
    group_label: "Organization Measures"
    description: "Count of organizations that are present at the end of a month. This includes at risk organizations."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETAINED" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}"}
    drill_fields: []

  }

  measure: count_orgs_return {
    group_label: "Organization Measures"
    description: "Count of organizations that return after an at risk event."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETURN" ;;
    link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"return after risk\""}
  }

  dimension: revenue_stream {
    group_label: "Contract Dimensions"
    description: "List of different revenue streams recorded in a contract's monthly record."
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  measure: count_contracts {
    group_label: "Contract Measures"
    description: "Count of instances per contract. This will count each contract for each month they are present."
    type: count
    drill_fields: [contract_MRR_details*]
  }

  measure: count_unique_contracts {
    group_label: "Contract Measures"
    description: "Count of unique contracts."
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [contract_MRR_details*]
  }

  measure: count_unique_organizations {
    group_label: "Organization Measures"
    description: "Count of unique organization."
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [organization_MRR_details*]
  }

  measure: count_organizations {
    group_label: "Organization Measures"
    description: "Count of records per organization. This will count each organization for each month they are present."
    type: count_distinct
    sql: ${org_key} ;;
    drill_fields: [organization_MRR_details*]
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
      dim_organization.company_name,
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
      dim_organization.company_name,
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
      dim_organization.company_name,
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
      dim_organization.company_name,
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
      dim_organization.company_name,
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
      dim_organization.company_name,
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
