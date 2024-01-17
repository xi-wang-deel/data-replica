include: "/looker/views/dbt/elijah_churn_retention_experiments/elijah_churn_and_retention.view.lkml"

view: +elijah_churn_and_retention    {

  measure: count_distinct_months {
    description: "Count of unique months."
    type: count_distinct
    sql: ${TABLE}.analysed_month_month ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Count of Contracts Metrics start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: count_contracts_realized {
    group_label: "Contract Measures"
    description: "Count of contract that generated revenue records in a given month."
    type: sum
    sql: ${TABLE}."CONTRACTS_REALIZED" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_at_risk {
    group_label: "Contract Measures"
    description: "Count of contract that missed one month of payment, generating no revenue record."
    type: sum
    sql: ${TABLE}."CONTRACTS_AT_RISK" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts At Risk MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: count_contracts_expected {
    group_label: "Contract Measures"
    description: "Count of contract expected in a given month. Note that we only stop expecting a contract after it misses a second consecutive month of generating revenue. If a contract is at risk, we will continue to expect it in the following month."
    type: sum
    sql: ${TABLE}."CONTRACTS_EXPECTED" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_flat {
    group_label: "Contract Measures"
    description: "Count of contract that generated either the same local of US revenue when comparing to the previous month."
    type: sum
    sql: ${TABLE}."CONTRACTS_FLAT" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts Flat MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_flat]=\"yes\""}
  }

  measure: count_contracts_new {
    group_label: "Contract Measures"
    description: "This includes both, contracts created during an organizations first month, as well as contracts saved after two months of no revenue."
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts New MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_new]=\"yes\""}
  }

  measure: count_contracts_no_payment {
    group_label: "Contract Measures"
    description: "Count of contracts with no revenue records for two consecutive months."
    type: sum
    sql: ${TABLE}."CONTRACTS_NO_PAYMENT" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts No Payment MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"no payment\""}
  }

  measure: count_contracts_price_down {
    group_label: "Contract Measures"
    description: "Count of contracts that have a revenue decrease in a given month. This also includes contracts returning, after an at risk event, at a lower value than expected."
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_DOWN" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts Price Down MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_price_down]=\"yes\""}
  }

  measure: count_contracts_price_up {
    group_label: "Contract Measures"
    description: "Count of contracts that have a revenue increase in a given month. This also includes contracts returning, after an at risk event, at a higher value than expected."
    type: sum
    sql: ${TABLE}."CONTRACTS_PRICE_UP" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts Price Up MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_price_up]=\"yes\""}
  }

  measure: count_contracts_retained {
    group_label: "Contract Measures"
    description: "Count of contracts that exists at both, the beginning and end of a given month. Note we include at risk contracts in retained as we only report on churn after two months."
    type: sum
    sql: ${TABLE}."CONTRACTS_RETAINED" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: count_contracts_upsell {
    group_label: "Contract Measures"
    description: "Count of contracts with first revenue record, for existing organizations only."
    type: sum
    sql: ${TABLE}."CONTRACTS_UPSELL" ;;
    link: {label: "Organization Contract Details"  url: "{{ organization_monthly_contract_details._link }}"}
    link: {label: "Contracts Upsell MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"upsell\""}
  }

  measure: count_contracts_negative {
    group_label: "Contract Measures"
    description: "Count of contracts from negative changes (price down, at risk, no payment). Not including FX changes."
    type: number
    sql: ${count_contracts_at_risk} + ${count_contracts_price_down} + ${count_contracts_no_payment} ;;
  }

  measure: count_contracts {
    group_label: "Contract Measures"
    description: "Count of instances per contract. This will count each contract for each month they are present."
    type: count
    drill_fields: [contract_mrr_details*]
  }

  measure: count_unique_contracts {
    group_label: "Contract Measures"
    description: "Count of unique contracts."
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

# Contract Add On Contract Counts

  measure: count_contracts_with_addons {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with addons."
    type: count_distinct
    filters: [has_contract_add_on: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_benefits {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with benefits."
    type: count_distinct
    filters: [has_benefits: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_shield {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with Shield."
    type: count_distinct
    filters: [has_shield: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_hofy {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with Hofy."
    type: count_distinct
    filters: [has_hofy: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_wework {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with WeWork."
    type: count_distinct
    filters: [has_we_work: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_ndas {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with Ndas."
    type: count_distinct
    filters: [has_nda: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

  measure: count_contracts_with_background_check {
    group_label: "Elijah - Contract Measures"
    description: "Count of unique contracts with background checks."
    type: count_distinct
    filters: [has_background_check: "yes"]
    sql: ${contract_id} ;;
    drill_fields: [contract_mrr_details*]
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Sum of MRR Metrics start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: sum_mrr_at_risk {
    group_label: "MRR Measures"
    description: "Sum of expected MRR lost due to contracts missing payment for first month."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_AT_RISK" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts At Risk MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: sum_mrr_diff {
    group_label: "MRR Measures"
    description: "Sum of MRR change between expected and realized."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_DIFF" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_expected {
    group_label: "MRR Measures"
    description: "Sum of MRR present at the beginning of a given month. Note that we only stop expecting MRR when a contract moves to no payment. This means we will continue to expect MRR event when a contract moves to at risk."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_EXPECTED" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_flat {
    group_label: "MRR Measures"
    description: "Sum of MRR changes that occur on flat contracts. As these contract are flat, this represents FX changes in non USD transactions."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_FLAT" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts Flat MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_flat]=\"yes\""}
  }

  measure: sum_mrr_new {
    description: "Sum of MRR realized for new contracts and saved contracts."
    group_label: "MRR Measures"
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NEW" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts New MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_new]=\"yes\""}
  }

  measure: sum_mrr_no_payment {
    group_label: "MRR Measures"
    description: "Sum of expected MRR lost due to contracts missing a second month of generating revenue."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts No Payment MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"no payment\""}
  }

  measure: sum_mrr_price_down {
    group_label: "MRR Measures"
    description: "Sum of MRR decrease due to revenue changes. This includes monthly changes and contracts returning for less revenue after an at risk event."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_PRICE_DOWN" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts Price Down MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_price_down]=\"yes\""}
  }

  measure: sum_mrr_price_up {
    group_label: "MRR Measures"
    description: "Sum of MRR increase due to revenue changes. This includes monthly changes and contracts returning for more revenue after an at risk event."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_PRICE_UP" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts Price Up MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.is_contract_price_up]=\"yes\""}
  }

  measure: sum_mrr_realized {
    group_label: "MRR Measures"
    description: "Sum of MRR (SaaS revenue) realized in a given month."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_REALIZED";;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_retained {
    group_label: "MRR Measures"
    description: "Sum of MRR that exists at both, the beginning and end of a given month. Note we include at risk revenue in retained as we only report on churn after two months."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_RETAINED" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_monthly_MRR_details._link }}"}
  }

  measure: sum_mrr_negative {
    group_label: "MRR Measures"
    description: "Sum of MRR from negative changes. Not including FX changes."
    type: number
    value_format_name: decimal_2
    sql: ${sum_mrr_no_payment} + ${sum_mrr_price_down} + ${sum_mrr_at_risk} ;;
  }

  measure: sum_mrr_upsell {
    group_label: "MRR Measures"
    description: "Sum of MRR generated from new contracts at existing organizations."
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_UPSELL" ;;
    link: {label: "Organization MRR Details"  url: "{{ organization_monthly_MRR_details._link }}"}
    link: {label: "Contracts Upsell MRR Details"      url: "{{ contract_monthly_MRR_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"upsell\""}
  }



# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Count of Orgs Metrics start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: count_orgs_active {
    group_label: "Organization Measures"
    description: "Count of organizations that were generating revenue, or at risk, in a given month."
    type: sum_distinct
    sql: ${TABLE}."ORGS_ACTIVE" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organization MRR Details"      url: "{{ organization_mrr_details._link }}"}
  }

  measure: count_orgs_at_risk {
    group_label: "Organization Measures"
    description: "Count of organizations that generated no revenue, and only have contracts at risk."
    type: sum_distinct
    sql: ${TABLE}."ORGS_AT_RISK" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organizations At Risk MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"at risk\""}
  }

  measure: count_orgs_churned {
    group_label: "Organization Measures"
    description: "Count of organizations that generated no revenue, with all contracts as no payment."
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
    link: {label: "Organizations Churned MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"churn\""}
  }

  measure: count_orgs_contraction {
    group_label: "Organization Measures"
    description: "Count of organizations with less revenue realized than expected."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CONTRACTION" ;;
    link: {label: "Organizations Contraction MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"contraction\""}
  }

  measure: count_orgs_expected {
    group_label: "Organization Measures"
    description: "Count of organizations present at the beginning of the month. This does not include new and return after churn organizations."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
    link: {label: "Organization MRR Details"      url: "{{ organization_mrr_details._link }}"}
  }

  measure: count_orgs_flat {
    group_label: "Organization Measures"
    description: "Count of organizations with change in revenue between +/-1 dollar. This does not include FX, so organizations with only FX changes will be categorized as flat."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_FLAT" ;;
    link: {label: "Organizations Flat MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"flat\""}
  }

  measure: count_orgs_growth {
    group_label: "Organization Measures"
    description: "Count of organizations with more revenue realized than expected."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_GROWTH" ;;
    link: {label: "Organizations Growth MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"growth\""}
  }

  measure: count_orgs_new {
    group_label: "Organization Measures"
    description: "Count of organizations that are in their first month of activity, or returning after a churn."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_NEW" ;;
    link: {label: "Organizations New MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.is_org_new]=\"yes\""}
  }

  measure: count_orgs_retained {
    group_label: "Organization Measures"
    description: "Count of organizations that are present at the end of a month. This includes at risk organizations."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETAINED" ;;
    link: {label: "Organization MRR Details"      url: "{{ organization_mrr_details._link }}"}
    drill_fields: []

  }

  measure: count_orgs_return {
    group_label: "Organization Measures"
    description: "Count of organizations that return after an at risk event."
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_RETURN" ;;
    link: {label: "Organizations Return After Risk MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"return after risk\""}
  }

  measure: count_unique_organizations {
    group_label: "Organization Measures"
    description: "Count of unique organization."
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [organization_mrr_details*]
  }

  measure: count_organizations {
    group_label: "Organization Measures"
    description: "Count of records per organization. This will count each organization for each month they are present."
    type: count_distinct
    sql: ${org_key} ;;
    drill_fields: [organization_mrr_details*]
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
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.count_contracts_retained} / nullif(${elijah_churn_and_retention.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Contract Retention by CSM"  url: "{{ csm_contract_retention_details._link }}&sorts=elijah_churn_and_retention.contracts_retention+desc"}
    link: {label: "Contract Retention by Organization"  url: "{{ org_contract_retention_details._link }}&sorts=elijah_churn_and_retention.contracts_retention+desc"}
    link: {label: "Organization Contract Details"  url: "{{ organization_contract_details._link }}&sorts=elijah_churn_and_retention.count_contracts_retained+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_mrr_details._link }}&f[elijah_churn_and_retention.contract_activity_type]<>\"no payment\""}
  }

# New Contract Add On Contract Retention Metrics

  measure: contract_addon_contracts_retention {
    label: "% Addons - Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_contract_add_on} = true then ${contracts_retained} end) / nullif(sum(case when ${has_contract_add_on} = true then ${contracts_expected} end), 0)   ;;
    }

  measure: benefits_contracts_retention {
    label: "% Benefits Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_benefits} = true then ${contracts_retained} end) / nullif(sum(case when ${has_benefits} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: shield_contracts_retention {
    label: "% Shield Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_shield} = true then ${contracts_retained} end) / nullif(sum(case when ${has_shield} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: hofy_contracts_retention {
    label: "% Hofy Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_hofy} = true then ${contracts_retained} end) / nullif(sum(case when ${has_hofy} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: wework_contracts_retention {
    label: "% WeWork Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_we_work} = true then ${contracts_retained} end) / nullif(sum(case when ${has_we_work} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: nda_contracts_retention {
    label: "% NDA Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_nda} = true then ${contracts_retained} end) / nullif(sum(case when ${has_nda} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: backgroundcheck_contracts_retention {
    label: "% Background Check Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: sum(case when ${has_background_check} = true then ${contracts_retained} end) / nullif(sum(case when ${has_background_check} = true then ${contracts_expected} end), 0)   ;;
  }

  measure: csm_contract_retention_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, contracts_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_contract_retention_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, contracts_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    group_label: "Retention Measures"
    description: "Percentage of contracts that churned, out of the contracts present at the beginning of the period. Contracts are considered churned when they move to no payment activity."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.count_contracts_no_payment} / nullif(${elijah_churn_and_retention.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Contract Retention by CSM"  url: "{{ csm_contract_churn_details._link }}&sorts=elijah_churn_and_retention.contracts_churn+desc"}
    link: {label: "Contract Retention by Organization"  url: "{{ org_contract_churn_details._link }}&sorts=elijah_churn_and_retention.contracts_churn+desc"}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ contracts_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=elijah_churn_and_retention.contract_type_group+desc&pivots=elijah_churn_and_retention.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Organization Contract Details"  url: "{{ organization_contract_details._link }}&sorts=elijah_churn_and_retention.count_contracts_no_payment+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_mrr_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"no payment\"&sorts=elijah_churn_and_retention.count_contracts_no_payment+desc"}
  }

  measure: csm_contract_churn_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, contracts_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_contract_churn_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, contracts_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: contracts_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, count_contracts_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    group_label: "Retention Measures"
    description: "Percentage of MRR that is retained at the end of a period, out of the MRR present at the beginning of the period. MRR Retention will decrease as paying contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.sum_mrr_retained} / nullif(${elijah_churn_and_retention.sum_mrr_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "MRR Retention by CSM"  url: "{{ csm_mrr_retention_details._link }}&sorts=elijah_churn_and_retention.mrr_retention+desc"}
    link: {label: "MRR Retention by Organization"  url: "{{ org_mrr_retention_details._link }}&sorts=elijah_churn_and_retention.mrr_retention+desc"}
    link: {label: "Organization MRR Details"  url: "{{ organization_mrr_details._link }}&sorts=elijah_churn_and_retention.sum_mrr_retained+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_mrr_details._link }}&f[elijah_churn_and_retention.contract_activity_type]<>\"no payment\""}
  }

  measure: csm_mrr_retention_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, mrr_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_mrr_retention_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, mrr_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    group_label: "Retention Measures"
    description: "Percentage of MRR that churned, out of the MRR present at the beginning of the period. Churn accounts for MRR lost by no payment contracts."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.sum_mrr_no_payment} / nullif(${elijah_churn_and_retention.sum_mrr_expected},0)   ;;
    link: {label: "MRR Churn by CSM"  url: "{{ csm_mrr_churn_details._link }}&sorts=elijah_churn_and_retention.mrr_churn+desc"}
    link: {label: "MRR Churn by Organization"  url: "{{ org_mrr_churn_details._link }}&sorts=elijah_churn_and_retention.mrr_churn+desc"}
    link: {
      label: "MRR Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ mrr_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=elijah_churn_and_retention.contract_type_group+desc&pivots=elijah_churn_and_retention.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Organization MRR Details"  url: "{{ organization_mrr_details._link }}&sorts=elijah_churn_and_retention.sum_mrr_no_payment+asc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_mrr_details._link }}&f[elijah_churn_and_retention.contract_activity_type]=\"no payment\"&sorts=elijah_churn_and_retention.sum_mrr_no_payment+asc"}
  }

  measure: csm_mrr_churn_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, mrr_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_mrr_churn_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, mrr_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    group_label: "Retention Measures"
    description: "Percentage of expected MRR that was realized. This accounts for all changes in revenue (such as at risk contracts and FX changes)."
    type:  number
    value_format_name: percent_2
    sql:
    (${elijah_churn_and_retention.sum_mrr_expected} + ${elijah_churn_and_retention.sum_mrr_upsell} + ${elijah_churn_and_retention.sum_mrr_price_up} - ${elijah_churn_and_retention.sum_mrr_price_down} + ${elijah_churn_and_retention.sum_mrr_flat} - ${elijah_churn_and_retention.sum_mrr_no_payment} - ${elijah_churn_and_retention.sum_mrr_at_risk})
    / nullif(${elijah_churn_and_retention.sum_mrr_expected},0);;
    link: {label: "NRR by CSM"  url: "{{ csm_nrr_details._link }}&sorts=elijah_churn_and_retention.net_revenue_retention+desc"}
    link: {label: "NRR by Organization"  url: "{{ org_nrr_details._link }}&sorts=elijah_churn_and_retention.net_revenue_retention+desc"}
    link: {
      label: "NRR by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\", \"show_value_labels\" : true}' %}
      {{ nrr_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=elijah_churn_and_retention.contract_type_group+desc&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Organization MRR Details"  url: "{{ organization_mrr_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_mrr_details._link }}"}
  }

  measure: csm_nrr_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, net_revenue_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_nrr_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, net_revenue_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: nrr_by_contract_type_group {
    drill_fields: [contract_type_group, sum_mrr_upsell, sum_mrr_price_up, sum_mrr_flat, sum_mrr_price_down, sum_mrr_at_risk, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  # organization Level Churn and Retention Measures
  measure: logo_retention {
    label: "% Logo Retention"
    group_label: "Retention Measures"
    description: "Percentage of organization that are retained, out of the organizatons present at the beginning of the period."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.count_orgs_retained} / nullif(${elijah_churn_and_retention.count_orgs_expected},0)   ;;
    link: {label: "Logo Retention by CSM"  url: "{{ csm_logo_retention_details._link }}&sorts=elijah_churn_and_retention.logo_retention+desc"}
    link: {label: "Logo Retention by Organization"  url: "{{ org_logo_retention_details._link }}&sorts=elijah_churn_and_retention.logo_retention+desc"}
    link: {label: "Retained Organization MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]<>\"churn\"&sorts=elijah_churn_and_retention.sum_mrr_retained+desc"}
  }

  measure: csm_logo_retention_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, logo_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_logo_retention_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, logo_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: logo_churn {
    label: "% Logo Churn"
    group_label: "Retention Measures"
    description: "Percentage of organization that are churned, out of the organizatons present at the beginning of the period."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.count_orgs_churned} / nullif(${elijah_churn_and_retention.count_orgs_expected},0)   ;;
    link: {label: "Logo Churn by CSM"  url: "{{ csm_logo_churn_details._link }}&sorts=elijah_churn_and_retention.logo_churn+desc"}
    link: {label: "Logo Churn by Organization"  url: "{{ org_logo_churn_details._link }}&sorts=elijah_churn_and_retention.logo_churn+desc"}
    link: {
      label: "Logo Churn by CS Tier"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ orgs_churn_by_cs_tier._link }}&vis_config={{ vis_config | encode_uri }}&sorts=dim_organization.account_csm_segment+desc&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Churned Organization MRR Details"      url: "{{ organization_mrr_details._link }}&f[elijah_churn_and_retention.organization_activity_type]=\"churn\"&sorts=elijah_churn_and_retention.sum_mrr_no_payment+asc"}
  }

  measure: orgs_churn_by_cs_tier {
    drill_fields: [dim_organization.account_csm_segment, count_orgs_churned]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: csm_logo_churn_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, logo_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_logo_churn_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, logo_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_upsell_pct {
    label: "% MRR Upsell"
    group_label: "MRR Measures"
    description: "Percentage of MRR upsell out of MRR Expected. In turn, this represents the percentage of growth in an existing account, caused from new contracts generating revenues."
    type:  number
    value_format_name: percent_2
    sql: ${elijah_churn_and_retention.sum_mrr_upsell} / nullif(${elijah_churn_and_retention.sum_mrr_expected},0)   ;;
    link: {label: "Upsell % by CSM"  url: "{{ csm_mrr_upsell_pct_details._link }}&sorts=elijah_churn_and_retention.mrr_upsell_pct+desc"}
    link: {label: "Upsell % by Organization"  url: "{{ org_mrr_upsell_pct_details._link }}&sorts=elijah_churn_and_retention.mrr_upsell_pct+desc"}
  }

  measure: csm_mrr_upsell_pct_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, sum_mrr_expected, sum_mrr_upsell, mrr_upsell_pct]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_mrr_upsell_pct_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, sum_mrr_expected, sum_mrr_upsell, mrr_upsell_pct]
    hidden:yes
    sql: 1=1 ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Retention Metrics end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------










# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn Reasons start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: has_churned_reason_or_sub_reason {
    group_label: "Organization Dimensions"
    type: yesno
    hidden: no
    sql: ${churned_reason} is not null or ${churned_sub_reason} is not null ;;
  }

  dimension: is_churned_reason_addressable {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${churned_addressable} = 'Addressable' ;;
  }

  measure: count_orgs_churned_onboarding {
    label: "Count Orgs Churned Onboarding"
    description: "This is the count of organizations that have a churn event and are currently assigned to an 'Onboarding' manager. Utilizing the has_onboarding_assignment field."
    group_label: "Organization Measures"
    filters: [has_onboarding_assignment: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: count_orgs_churned_onboarding_w_addressable_reason {
    label: "Count Orgs Churned Onboarding with Addressable Reason"
    description: "This is the count of organizations that have a churn event, are currently assigned to an 'Onboarding' manager, and have an Addressable churn reason. Utilizing the has_onboarding_assignment field."
    group_label: "Organization Measures"
    filters: [has_onboarding_assignment: "yes", has_churned_reason_or_sub_reason: "yes", is_churned_reason_addressable: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: pct_orgs_churned_onboarding_w_addressable_reason {
    group_label: "Organization Measures"
    label: "% Orgs Churned Onboarding with Addressable Reason"
    description: "This is the percent of churned organization instances that both, happened with a current onboarding assignment and recorded with an addressable churn reason."
    type: number
    value_format_name: percent_2
    sql: ${count_orgs_churned_onboarding_w_addressable_reason} / nullif(${count_orgs_churned_onboarding}, 0) ;;
    link: {label: "Addressable Onboarding Churn by CSM"  url: "{{ csm_onboarding_addressable_churn_details._link }}&sorts=elijah_churn_and_retention.pct_orgs_churned_onboarding_w_addressable_reason+desc"}
    link: {label: "Addressable Onboarding Churn by Organization"  url: "{{ org_onboarding_addressable_churn_details._link }}&sorts=customer_success_manager.user_name+asc"}
  }

  measure: csm_onboarding_addressable_churn_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, count_orgs_churned_onboarding, count_orgs_churned_onboarding_w_addressable_reason, pct_orgs_churned_onboarding_w_addressable_reason ]
    filters: [organization_activity_type: "churn", has_onboarding_assignment: "yes"]
    hidden:yes
    type: sum
    sql: 1 ;;
  }

  measure: org_onboarding_addressable_churn_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, organization_id, dim_organization.company_name, organization_activity_type, is_churned_reason_addressable, analysed_month_month]
    filters: [organization_activity_type: "churn", has_onboarding_assignment: "yes"]
    hidden:yes
    type: sum
    sql: 1 ;;
  }

  measure: count_orgs_churned_w_reason {
    label: "Count Orgs Churned with Churn Reason"
    group_label: "Organization Measures"
    description: "This is the count of organizations that have either a churn reason or churn sub reason that is not null."
    filters: [has_churned_reason_or_sub_reason: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: count_orgs_churned_w_addressable_reason {
    label: "Count Orgs Churned with Addressable Reason"
    group_label: "Organization Measures"
    description: "This is the count of organizations that have an addressable churn reason."
    filters: [has_churned_reason_or_sub_reason: "yes", is_churned_reason_addressable: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: sum_mrr_churned_w_reason {
    label: "Sum MRR No Payment with Churn Reason"
    group_label: "MRR Measures"
    description: "This is the sum of MRR that churned during an organization churn, and we recorded either a churn reason or churn sub reason."
    hidden: yes
    filters: [has_churned_reason_or_sub_reason: "yes"]
    type: sum
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: pct_churned_mrr_reasons_provided {
    group_label: "MRR Measures"
    label: "% MRR Churned with Churn Reason"
    description: "This is the percent of churned MRR that occurred during an organization churn and we recorded either a churn reason or subreason provided."
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_churned_w_reason} / nullif(${sum_mrr_no_payment}, 0) ;;
  }

  measure: pct_orgs_churned_w_reason {
    group_label: "Organization Measures"
    label: "% Orgs Churned with Churn Reason"
    description: "This is the percent of churned organization instances that we have a churn reason or subreason provided."
    type: number
    value_format_name: percent_2
    sql: ${count_orgs_churned_w_reason} / nullif(${count_orgs_churned}, 0) ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn Reason end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------









# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Cohort start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: month_since_start {
    group_label: "Organization Dimensions"
    description: "Dimension to show the number of months since the organization's first month. If the first month is January, then January has a value of 0, February has a value of 1, and March has a value of 2."
    type: number
    sql: datediff(month, ${org_first_month}, ${analysed_month_month});;
  }

  dimension: month_since_start_groups {
    hidden:  yes
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 3 then '2) Onboarding Phase (1-3)' when ${month_since_start} >= 4 and ${month_since_start} <= 6 then '3) Invest Phase (4-6)' when ${month_since_start} >= 7 and ${month_since_start} <= 12 then '4) Grow Phase (7-12)' else '5) Year 2+ Phase' end;;
  }

  dimension: month_since_start_groups_sales {
    hidden: yes
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 2 then '2) Onboarding Phase (1-2)' when ${month_since_start} >= 3 and ${month_since_start} <= 4 then '3) Invest Phase (3-4)' when ${month_since_start} >= 5 and ${month_since_start} <= 12 then '4) Grow Phase (5-12)' else '5) Year 1+ Phase' end;;
  }

  # -------------- Cohort Parameters ---------------

  parameter: cohort_value_type {
    group_label: "Parameters"
    description: "Parameter utilized to switch between Logo Retention, Contract Retention, and MRR Retention."
    type: unquoted
    allowed_value: { label: "Logo Retention" value: "Logo_Retention"}
    allowed_value: { label: "Contract Retention" value: "Contract_Retention"}
    allowed_value: {label: "Revenue Retention" value: "Revenue_Retention"}
  }

  parameter: cohort_phase_type {
    group_label: "Parameters"
    description: "Parameter utilized to switch between cohort phasing. This contains monthly grouping, and custom grouping by CS and Sales."
    type: string
    allowed_value: { value: "Monthly" }
    allowed_value: { value: "CS Phases" }
    allowed_value: { value: "Sales Phases" }
  }

  # -------------- Cohort Dynamic Fields ---------------

  measure: cohort_field_numer {
    group_label: "Retention Measures - Cohort"
    label: "Cohort Numer Dynamic"
    description: "Dynamic field based on cohort_value_type parameter. Will show either count_contracts_realized, sum_mrr_realized, or count_orgs_active."
    label_from_parameter: cohort_value_type
    type: number
    sql:  {% if cohort_value_type._parameter_value == 'Contract_Retention' %}
            ${count_contracts_realized}
          {% elsif cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${sum_mrr_realized}
          {% elsif cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${count_orgs_active}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  measure: cohort_field_denom {
    group_label: "Retention Measures - Cohort"
    label: "Cohort Denom Dynamic"
    description: "Dynamic field based on cohort_value_type parameter. Will show either count_contracts_new, sum_mrr_new, or count_orgs_new."
    label_from_parameter: cohort_value_type
    type: number
    sql:  {% if cohort_value_type._parameter_value == 'Contract_Retention' %}
            ${count_contracts_new}
          {% elsif cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${sum_mrr_new}
          {% elsif cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${count_orgs_new}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  dimension: monthly_ordering {
    hidden: yes
    type:  number
    label_from_parameter: cohort_phase_type
    sql:
          {% if cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% else %}
            NULL
          {% endif %} ;;
  }

  dimension: month_since_param {
    group_label: "Dynamic Fields"
    label: "Month Since Start Dynamic"
    description: "Dynamic field based on cohort_phase_type parameter. Will show either months_since_start, month_since_start_groups, or month_since_start_groups_sales."
    label_from_parameter: cohort_phase_type
    sql:
          {% if cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% elsif cohort_phase_type._parameter_value == "'CS Phases'" %}
            ${month_since_start_groups}
          {% elsif cohort_phase_type._parameter_value == "'Sales Phases'" %}
            ${month_since_start_groups_sales}
          {% else %}
            NULL
          {% endif %} ;;
    order_by_field: monthly_ordering
  }


# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Cohort end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------














# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn/Return start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: count_orgs_churn_and_return{
    group_label: "Retention Measures - Churn/Return"
    label: "Count Churn and Return Orgs"
    description: "Count of churn instances that were NOT the organizations final churn event."
    filters: [is_org_churn_final: "no", organization_activity_type: "churn"]
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
  }
  measure: count_orgs_churn_final {
    group_label: "Retention Measures - Churn/Return"
    description: "Count of churn instances that were the organizations final churn event."
    label: "Count Churn Final Orgs"
    filters: [is_org_churn_final: "yes", organization_activity_type: "churn"]
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
  }

  measure: org_churn_and_return_rate{
    label: "% Logo Churn and Return"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of NON-final churn instances, out of all instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_and_return} / nullif(${count_orgs_expected},0)   ;;
  }
  measure: org_churn_final_rate {
    label: "% Logo Churn Final"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of final churn instances, out of all instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_final} / nullif(${count_orgs_expected},0)   ;;
  }

  measure: org_churn_and_return_rate_adjusted{
    label: "% Logo Churn and Return Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of NON-final churn instances, out of churn instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_and_return} / nullif(${count_orgs_churned},0)   ;;
  }
  measure: org_churn_final_rate_adjusted {
    label: "% Logo Churn Final Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of final churn instances, out of churn instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_final} / nullif(${count_orgs_churned},0)   ;;
  }

  measure: sum_mrr_churn_and_return{
    group_label: "Retention Measures - Churn/Return"
    label: "Sum Churn and Return MRR"
    description: "Sum of MRR no payment, for instances where the contract returned at a later date."
    filters: [is_contract_churn_final: "no", contract_activity_type: "no payment"]
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }
  measure: sum_mrr_churn_final {
    group_label: "Retention Measures - Churn/Return"
    label: "Sum Churn Final MRR"
    description: "Sum of MRR no payment, for instances where the contract does NOT return at a later date."
    filters: [is_contract_churn_final: "yes", contract_activity_type: "no payment"]
    type: sum
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: mrr_churn_and_return_rate{
    label: "% MRR Churn and Return"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract DOES NOT have a final churn, out of MRR expected."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_and_return} / nullif(${sum_mrr_expected},0)   ;;
  }
  measure: mrr_churn_final_rate {
    label: "% MRR Churn Final"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_final} / nullif(${sum_mrr_expected},0)   ;;
  }

  measure: mrr_churn_and_return_rate_adjusted{
    label: "% MRR Churn and Return Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract DOES NOT have a final churn, out of MRR no payment."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_and_return} / nullif(${sum_mrr_no_payment},0)   ;;
  }
  measure: mrr_churn_final_rate_adjusted {
    label: "% MRR Churn Final Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract has a final churn, out of MRR no payment."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_final} / nullif(${sum_mrr_no_payment},0)   ;;
  }

  dimension: months_to_return_after_churn {
    group_label: "Churn/Return Dimensions"
    description: "Number of months between the previous churn event and the month that an organization returns."
    hidden: yes
    type: number
    sql: datediff(month, ${prev_org_churn_month_date}, ${analysed_month_month});;
  }
  measure: avg_month_to_return_after_churn {
    group_label: "Retention Measures - Churn/Return"
    description: "Average number of months between the previous churn event and the month that an organization returns."
    type: average_distinct
    sql_distinct_key: ${org_key} ;;
    value_format:"0.00"
    sql: ${months_to_return_after_churn} ;;
  }

  dimension_group: org_final_churn {
    group_label: "Churn/Return Dimensions"
    label: "Org Final Churn Date"
    hidden: yes
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: case when ${is_org_churn_final} = 'yes' then ${TABLE}.analysed_month_month end ;;
  }

  dimension: months_to_final_churn{
    group_label: "Churn/Return Dimensions"
    description: "Number of months between the organization's firt month, and their final churn event."
    hidden: yes
    type: number
    sql: datediff(month, ${org_first_month_date}, ${org_final_churn_date});;
  }
  measure: avg_month_to_final_churn {
    group_label: "Retention Measures - Churn/Return"
    description: "Average number of months between the organization's firt month, and their final churn event."
    type: average_distinct
    sql_distinct_key: ${org_key} ;;
    value_format:"0.00"
    sql: ${months_to_final_churn} ;;
  }

  measure: avg_churn_and_return_mrr {
    group_label: "Retention Measures - Churn/Return"
    description: "Average MRR loss for instances of contract churn (no payment), where the contract returns at a later date."
    type: average
    filters: [is_contract_churn_final: "no", contract_activity_type: "no payment"]
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }
  measure: avg_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return"
    description: "Average MRR loss for instances of contract final churn (no payment)."
    type: average
    filters: [is_contract_churn_final: "yes", contract_activity_type: "no payment"]
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

# --------------------------- START FORECASTING ---------------------

  filter: is_date_recent_3_months{
    description: "Date filter to return yes where the date is in between 7 months ago and 3 months ago."
    type: yesno
    hidden: yes
    sql: ${TABLE}.analysed_month_month > DATE_TRUNC('month', GETDATE()) - interval '7 month' and ${TABLE}.analysed_month_month" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  # ------------- "Recent" fields are for performing table calculations ------------------------------------
  measure: recent_count_distinct_months {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of unique months included in filtered date range. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes"]
    type: count_distinct
    sql: ${analysed_month_month} ;;
  }

  measure: recent_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum of MRR loss due to contract final churn. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes", is_contract_churn_final: "yes"]
    type: sum
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: recent_churn_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum of MRR loss due to contract churn (final and not final). This only accounts for between 7 months ago and 3 months ago."
    type: sum
    filters: [is_date_recent_3_months: "yes"]
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: recent_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of organizations that had a final churn. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_org_churn_final: "yes", is_date_recent_3_months: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: recent_churn_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of organizations that had a churn (final or not final). This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }
  # ---------------------------------------------------------------------------------------------------------

  # --- MRR

  measure: prior_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR loss for contract final churn. This accounts for date ranges excluding the last 3 months."
    hidden: yes
    filters: [is_contract_churn_final: "yes", is_excluding_last_3_months: "yes"]
    type: sum
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: prior_mrr_at_the_beginning_adjusted {
    description: "Sum MRR present at the beginning of a period. This accounts for date ranges excluding the last 3 months."
    group_label: "Retention Measures - Churn/Return - Forecast"
    hidden: yes
    filters: [is_excluding_last_3_months: "yes"]
    type: sum
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_EXPECTED" ;;
  }

  measure: prior_churn_final_mrr_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected. This accounts for date ranges excluding the last 3 months."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${prior_churn_final_mrr} / nullif(${prior_mrr_at_the_beginning_adjusted},0) ;;
  }

  measure: forecast_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR loss for contract final churn. This only accounts for the last 3 months ago."
    hidden: yes
    filters: [is_contract_churn_final: "yes", is_excluding_last_3_months: "no"]
    type: sum
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: forecast_mrr_at_the_beginning_adjusted {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR present at the beginning of a period. This only accounts for the last 3 months ago."
    hidden: yes
    filters: [is_excluding_last_3_months: "no"]
    type: sum
    precision: 2
    value_format_name: decimal_2
    sql: ${TABLE}."MRR_EXPECTED" ;;
  }

  measure: forecast_churn_final_mrr_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected. This only accounts for the last 3 months ago."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${forecast_churn_final_mrr} / nullif(${forecast_mrr_at_the_beginning_adjusted},0) ;;
  }

  # --- LOGO

  measure: prior_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of instances where organization has a final churn. This accounts for date ranges excluding the last 3 months."
    filters: [is_excluding_last_3_months: "yes", is_org_churn_final: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: prior_orgs_at_the_beginning {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of orgnanizations at the beginning of a period. This accounts for date ranges excluding the last 3 months."
    filters: [is_excluding_last_3_months: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
  }

  measure: prior_churn_final_logo_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of instances where organization has a final churn, out of expected orgs. This accounts for date ranges excluding the last 3 months."
    type:  number
    hidden: yes
    value_format_name: percent_2
    sql: ${prior_churn_final_logo} / nullif(${prior_orgs_at_the_beginning},0)   ;;
  }

  measure: forecast_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of instances where organization has a final churn. This only accounts for the last 3 months ago."
    filters: [is_excluding_last_3_months: "no", is_org_churn_final: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: forecast_orgs_at_the_beginning {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of orgnanizations at the beginning of a period. This only accounts for the last 3 months ago."
    filters: [is_excluding_last_3_months: "no"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
  }

  measure: forecast_churn_final_logo_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of instances where organization has a final churn, out of expected orgs. This only accounts for the last 3 months ago."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${forecast_churn_final_logo} / nullif(${forecast_orgs_at_the_beginning},0)   ;;
  }

  measure: churn_return_graph_logo_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 1 Dynamic"
    description: "Dynamic value for to show logo churn only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${logo_churn}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${logo_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_logo_2 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 2 Dynamic"
    description: "Dynamic value for to show logo churn, during months prior to last 3, only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${prior_churn_final_logo_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_logo_3 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 3 Dynamic"
    description: "Dynamic value for to show logo churn, during last 3 months, only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${forecast_churn_final_logo_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_months_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Months 1 Dynamic"
    description: "Dynamic value for to average months to return after churn, only when churn_metric_param is set to monthstillreturn. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00"
    sql:  {% if churn_metric_param._parameter_value == 'monthstillreturn' %}
            ${avg_month_to_return_after_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 1 Dynamic"
    description: "Dynamic value for to show MRR churn only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${mrr_churn}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${mrr_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_2 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 2 Dynamic"
    description: "Dynamic value for to show MRR churn, during months prior to last 3, only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${prior_churn_final_mrr_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_3 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 3 Dynamic"
    description: "Dynamic value for to show MRR churn, during last 3 months, only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${forecast_churn_final_mrr_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  parameter: churn_metric_param {
    group_label: "Parameters"
    label: "Churn and Return Value Type"
    description: "Parameter utilized to switch beteen metrics. Metrics include logo measure, MRR measures, and Months till return after churn."
    type: unquoted
    allowed_value: {label: "Logo & MRR" value: "logomrr"}
    allowed_value: {label: "Logo" value: "logo"}
    allowed_value: {label: "MRR" value: "mrr"}
    allowed_value: {label: "Avg Months till Return" value: "monthstillreturn"}
  }

# --------------------------- END FORECASTING ---------------------

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn/Return end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------














# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Parameters
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  parameter: grouping {
    group_label: "Parameters"
    label: "CS Grouping"
    description: "Parameter utilized to switch beteen various dimensions based on CS use case."
    type: unquoted
    allowed_value: {label: "Aggregate" value: "none"}
    allowed_value: {label: "Account CSM Segment" value: "account_csm_segment"}
    allowed_value: {label: "Company Segment" value: "org_segment"}
    allowed_value: {label: "Company Size" value: "org_size"}
    allowed_value: {label: "CSM" value: "csm"}
    allowed_value: {label: "Contract Type" value: "contract_type"}
    allowed_value: {label: "Contract Type Group" value: "contract_type_group"}
  }

  parameter: date_grouping {
    group_label: "Parameters"
    description: "Parameter utilized to switch date granularity between month, quarter, and year."
    type: unquoted
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: dynamic_date_field{
    label: "Date Field Dynamic"
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'month' %}
            ${analysed_month_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${analysed_month_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${analysed_month_year}
          {% else %}
            ${analysed_month_month}
          {% endif %} ;;
  }

  dimension: dynamic_grouping {
    group_label: "Dynamic Fields"
    label: "CS Grouping Dynamic"
    description: "Dimension field used to change the grouping field by parameter selection."
    label_from_parameter: grouping
    sql:
          {% if grouping._parameter_value == 'contract_type_group' %}
            ${contract_type_group}
          {% elsif grouping._parameter_value == 'contract_type' %}
            ${contract_type}
          {% elsif grouping._parameter_value == 'org_segment' %}
            ${dim_organization.company_segment}
          {% elsif grouping._parameter_value == 'org_size' %}
            ${dim_organization.company_size}
          {% elsif grouping._parameter_value == 'account_csm_segment' %}
            ${dim_organization.account_csm_segment}
          {% elsif grouping._parameter_value == 'none' %}
            'Aggregate'
          {% else %}
            NULL
          {% endif %} ;;
  }




# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Drill Fields and Sets
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

# ---------------- Dummy Fields ----------------

  measure: contract_mrr_details {
    drill_fields: [contract_mrr_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: contract_monthly_MRR_details {
    drill_fields: [contract_monthly_MRR_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: organization_mrr_details {
    drill_fields: [organization_mrr_details*]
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

# ---------------- Drill Sets ----------------
  set: contract_mrr_details {
    fields: [
      customer_success_manager.user_name,
      contract_id,
      contract_oid,
      organization_id,
      dim_organization.company_name,
      count_distinct_months,
      sum_mrr_expected,
      sum_mrr_realized,
      sum_mrr_diff,
      sum_mrr_retained,
      contracts_retention,
      mrr_retention,
      net_revenue_retention
    ]
  }

  set: contract_monthly_MRR_details {
    fields: [
      customer_success_manager.user_name,
      contract_id,
      contract_oid,
      contract_type_group,
      organization_id,
      dim_organization.company_name,
      contract_activity_type,
      contract_completed_date,
      contract_end_type,
      analysed_month_month,
      sum_mrr_expected,
      sum_mrr_realized,
      sum_mrr_diff,
      sum_mrr_retained,
      contracts_retention,
      mrr_retention,
      net_revenue_retention
    ]
  }

  set: organization_mrr_details {
    fields: [
      customer_success_manager.user_name,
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
      sum_mrr_realized,
      logo_retention,
      mrr_retention,
      net_revenue_retention
    ]
  }

  set: organization_monthly_MRR_details {
    fields: [
      customer_success_manager.user_name,
      organization_id,
      dim_organization.company_name,
      organization_activity_type,
      analysed_month_month,
      sum_mrr_new,
      sum_mrr_expected,
      sum_mrr_upsell,
      sum_mrr_price_up,
      sum_mrr_flat,
      sum_mrr_price_down,
      sum_mrr_at_risk,
      sum_mrr_no_payment,
      sum_mrr_retained,
      sum_mrr_realized,
      logo_retention,
      mrr_retention,
      net_revenue_retention
    ]
  }

  set: organization_contract_details {
    fields: [
      customer_success_manager.user_name,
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
      count_contracts_retained,
      logo_retention,
      contracts_retention,
      net_revenue_retention
    ]
  }

  set: organization_monthly_contract_details {
    fields: [
      customer_success_manager.user_name,
      organization_id,
      dim_organization.company_name,
      organization_activity_type,
      analysed_month_month,
      count_contracts_new,
      count_contracts_expected,
      count_contracts_upsell,
      count_contracts_price_up,
      count_contracts_flat,
      count_contracts_price_down,
      count_contracts_at_risk,
      count_contracts_no_payment,
      count_contracts_retained,
      logo_retention,
      contracts_retention,
      net_revenue_retention
    ]
  }



}
