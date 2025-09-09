view: fact_organization_monthly {

  fields_hidden_by_default: yes
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_organization_monthly
   -- if prod -- analytics.core.fact_organization_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:07/17/24;;
## Updated date:09/20/24;;
## Description:'

# We have prepared a model at the granularity of month and organization.
# This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.
# This model contains non-additive GTM metrics to support the Fact Organization Product Monthly model.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden:  yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code."
    group_label: "IDs"
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    description: "Month that the activity happened for a given organization"
    sql: ${TABLE}.reporting_month ;;
    group_label: "Activity dates"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
    group_label: "IDs"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "The account id of the organization"
    group_label: "IDs"
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: "The id of the owner of the account"
    group_label: "IDs"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
    group_label: "Account owner info"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "The sub_region (sub_region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
    group_label: "Account owner info"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
    group_label: "Account owner info"
  }

  dimension: products_w_saas_revenue {
    type: number
    hidden: no
    label: "# Products w/ SaaS Revenue"
    view_label: ">> Core Monthly KPIs - by Org / BU / Product"
    sql: ${TABLE}.products_w_saas_revenue ;;
    description: "Number of products on which the organization has SaaS revenue in the observed month"
  }

  dimension: non_core_products_w_saas_revenue {
    type: number
    hidden: no
    label: "# Non Products w/ SaaS Revenue"
    view_label: ">> Core Monthly KPIs - by Org / BU / Product"
    sql: ${TABLE}.non_core_products_w_saas_revenue ;;
    description: "Number of non core products on which the organization has SaaS revenue in the observed month"
  }

  dimension: primary_product_code_list {
    type: string
    hidden: no
    view_label: ">>> Organization Dimensions"
    sql: ${TABLE}.primary_product_code_list ;;
    description: "List of primary products on which the organization has SaaS revenue in the observed month"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: opportunities_won {
    type: sum
    sql: ${TABLE}.opportunities_won ;;
    description: "Sum of opportunities won"
  }

  measure: opportunities_decided {
    type: sum
    sql: ${TABLE}.opportunities_decided ;;
    description: "Sum of opportunities decided"
  }

  measure: opportunities_new_logo_decided {
    type: sum
    sql: ${TABLE}.opportunities_new_logo_decided ;;
    description: "Sum of new business opportunities decided"
  }

  measure: opportunities_new_logo_won {
    type: sum
    sql: ${TABLE}.opportunities_new_logo_won ;;
    description: "Sum of new business opportunities won"
  }

  measure: opportunities_expansion_decided {
    type: sum
    sql: ${TABLE}.opportunities_expansion_decided ;;
    description: "Sum of expansion opportunities decided"
  }

  measure: opportunities_expansion_won {
    type: sum
    sql: ${TABLE}.opportunities_expansion_won ;;
    description: "Sum of expansion opportunities closed"
  }

  measure: opportunities_cross_sell_decided {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_decided ;;
    description: "Sum of cross sell opportunities decided"
  }

  measure: opportunities_cross_sell_won {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_won ;;
    description: "Sum of cross sell opportunities won"
  }

  dimension: is_churning_end_of_month_org_above_500_usd {
    type: yesno
    hidden: yes
    label: "Is Churning EOM (> $500)"
    sql: ${TABLE}.is_churning_end_of_month_org_above_500_usd ;;
  }

  dimension: is_active_start_of_month_org_above_500_usd {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_active_start_of_month_org_above_500_usd ;;
  }

  dimension: is_churned_end_of_month_after_active_12m_org_above_500_usd {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_churned_end_of_month_after_active_12m_org_above_500_usd ;;
  }

  dimension: was_active_12m_org_above_500_usd {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_active_12m_org_above_500_usd ;;
  }

  dimension: is_churned_in_next_12m_org_above_500_usd {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_churned_in_next_12m_org_above_500_usd ;;
  }

  dimension: is_won_back_in_next_12m_org_above_500_usd {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_won_back_in_next_12m_org_above_500_usd ;;
  }

  measure: orgs_churning_end_of_month_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      is_churning_end_of_month_org_above_500_usd: "Yes"
    ]
  }

  measure: orgs_active_start_of_month_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      is_active_start_of_month_org_above_500_usd: "Yes"
    ]
  }

  measure: orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      is_churned_end_of_month_after_active_12m_org_above_500_usd: "Yes"
    ]
  }

  measure: orgs_active_12m_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      was_active_12m_org_above_500_usd: "Yes"
    ]
  }

  measure: orgs_churned_in_next_12m_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      is_churned_in_next_12m_org_above_500_usd: "Yes"
    ]
  }

  measure: orgs_won_back_in_next_12m_orgs_above_500_usd {
    type: count
    hidden: yes
    filters: [
      is_won_back_in_next_12m_org_above_500_usd: "Yes"
    ]
  }

  measure: saas_revenue_usd_0m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: saas_revenue_usd_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  measure: least_saas_revenue_usd_0m_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.least_saas_revenue_usd_0m_12m ;;
    description: "Least SaaS revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_0m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  measure: least_revenue_usd_0m_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.least_revenue_usd_0m_12m ;;
    description: "Least all revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: contracts_generating_revenue {
    type: sum
    hidden: yes
    sql: ${TABLE}.contracts_generating_revenue ;;
    description: ""
  }

  measure: golden_deel_points {
    type: sum
    hidden: yes
    label: "Sum Golden Deel Points"
    group_label: "Golden Deel"
    sql: ${TABLE}.golden_deel_points ;;
    description: "Total Golden Deel points for an organization on the final day of the month."
  }

  dimension: is_organization_golden {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_golden ;;
    description: "Boolean field displaying TRUE when an organization is Golden on the final day of the month."
  }

  measure: organizations_golden_m {
    type: count
    hidden: yes
    group_label: "Golden Deel"
    label: "Organizations Golden"
    filters: [
      is_organization_golden: "Yes"
    ]
  }

  measure: mrr_expanded_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_yoy ;;
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year."
  }

  measure: mrr_contracted_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_yoy ;;
    description: "Contracted MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year."
  }

  measure: mrr_churned_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_yoy ;;
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year."
  }

  measure: mrr_cross_sell_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_cross_sell_yoy ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
  }

  measure: mrr_new_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_new_mom ;;
    description: "MRR gained from new business, reflecting revenue from new SaaS orgs compared to the previous month."
  }

  measure: mrr_expanded_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_mom ;;
    description: "MRR expansion among existing customers compared to the previous month."
  }

  measure: mrr_contracted_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_mom ;;
    description: "MRR reduction from current customers compared to the previous month."
  }

  measure: mrr_at_risk_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_at_risk_mom ;;
    description: "MRR flagged as at risk, indicating revenue from orgs at risk compared to the previous month."
  }

  measure: mrr_returned_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_returned_mom ;;
    description: "MRR returned, reflecting revenue from organizations that returned to active SaaS this month after previously being at risk."
  }

  measure: mrr_won_back_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_won_back_mom ;;
    description: "MRR regained from won-back organizations, compared to the previous month."
  }

  measure: mrr_churned_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_mom ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
  }

  measure: new_commit_acv {
    type: sum
    hidden: yes
    sql: ${TABLE}.new_commit_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Order Form's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
  }

  measure: renewal_acv {
    type: sum
    hidden: yes
    sql: ${TABLE}.renewal_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Order Form's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
  }

#}

}
