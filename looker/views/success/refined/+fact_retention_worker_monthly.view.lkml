include: "../base/fact_retention_worker_monthly.view.lkml"

view: +fact_retention_worker_monthly {

##################
#----MEASURES----#
##################

#{

  measure: num_workers {
    label: "# Workers"
    description: "Number of Workers. Distinct HRIS Profile IDs."
    sql: ${hris_profile_id};;
    type: count_distinct
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_active {
    label: "# Workers Active"
    description: "Number of Active Workers at the end of the reporting month. An active worker is a worker that has started generating SaaS revenue and is not churned in the reporting month."
    sql: ${hris_profile_id};;
    filters: [is_active_end_of_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_active_start_of_month {
    label: "# Workers Active at Start of Month"
    description: "Number of Workers active / not-churned that were active at the start of the reporting month."
    sql: ${workers_active_start_of_month};;
    type: sum
    hidden: yes
    value_format_name: decimal_0
    group_label: "_Support"
  }

  measure: num_workers_new_business_mom {
    label: "# New Workers"
    description: "Number of workers categorized as new business this month, based on generating their first SaaS revenue. Compared to the previous month."
    sql: ${workers_new_business_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_flat_mom {
    label: "# Flat Workers"
    description: "Number of workers with the same product compared to the previous month."
    sql: ${workers_flat_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_upgrade_mom {
    label: "# Upgraded Workers"
    description: "Number of workers who upgraded to a product with higher weight (e.g., IC to EOR) this month. Compared to the previous month."
    sql: ${workers_upgrade_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_downgrade_mom {
    label: "# Downgraded Workers"
    description: "Number of workers who downgraded to a product with lower weight (e.g., EOR to IC) this month. Compared to the previous month."
    sql: ${workers_downgrade_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_at_risk_mom {
    label: "# At Risk Workers"
    description: "Number of workers marked as at risk this month, based on stopping SaaS revenue generation for the first month. Compared to the previous month."
    sql: ${workers_at_risk_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_return_mom {
    label: "# Returned Workers"
    description: "Number of workers whose product activity resumed this month after previously being at risk. Compared to the previous month."
    sql: ${workers_return_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_churn_mom {
    label: "# Churned Workers"
    description: "Number of workers who churned this month, defined as two consecutive months without SaaS revenue. Compared to the previous month."
    sql: ${workers_churn_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_win_back_mom {
    label: "# Won Back Workers"
    description: "Number of workers whose product activity resumed this month after previously being marked as churned. Compared to the previous month."
    sql: ${workers_win_back_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_expected_mom {
    label: "# Expected Workers"
    description: "Number of workers that should be present this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades."
    sql: ${workers_expected_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: num_workers_retained_mom {
    label: "# Retained Workers"
    description: "Number of workers that should have continued into this month, if no new, upsell or saved activity occurred."
    sql: ${workers_retained_mom};;
    type: sum
    value_format_name: decimal_0
    group_label: "Worker Counts"
  }

  measure: sum_mrr_expected_mom {
    label: "$ MRR Expected Workers"
    description: "MRR the account should have generated this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades."
    sql: ${mrr_expected_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_retained_mom {
    label: "$ MRR Retained Workers"
    description: "MRR that should have continued into this month, if no new, upsell or saved activity occurred."
    sql: ${mrr_retained_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_new_mom {
    label: "$ MRR New Workers"
    description: "MRR gained from new business, reflecting revenue from new workers compared to the previous month."
    sql: ${mrr_new_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_expanded_mom {
    label: "$ MRR Expanded Workers"
    description: "MRR expansion among existing workers, reflecting growth in revenue compared to the previous month."
    sql: ${mrr_expanded_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_contracted_mom {
    label: "$ MRR Contracted Workers"
    description: "MRR reduction from current workers, indicating a decrease in revenue compared to the previous month."
    sql: ${mrr_contracted_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_at_risk_mom {
    label: "$ MRR At Risk Workers"
    description: "MRR flagged as at risk, reflecting revenue from workers at risk of churn compared to the previous month."
    sql: ${mrr_at_risk_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_returned_mom {
    label: "$ MRR Returned Workers"
    description: "MRR returned, reflecting revenue from workers who returned to active status this month after previously being at risk."
    sql: ${mrr_returned_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_won_back_mom {
    label: "$ MRR Won Back Workers"
    description: "MRR regained from workers who were won back."
    sql: ${mrr_won_back_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_mrr_churned_mom {
    label: "$ MRR Churned Workers"
    description: "MRR lost due to workers who churned."
    sql: ${mrr_churned_mom};;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: sum_revenue_usd {
    label: "$ Revenue in USD"
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
    sql: ${revenue_usd};;
    type: sum
    value_format_name: usd
    group_label: "Worker Revenue"
  }

  measure: sum_saas_revenue_usd {
    label: "$ SaaS Revenue in USD"
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
    sql: ${saas_revenue_usd};;
    type: sum
    value_format_name: usd
    group_label: "Worker Revenue"
  }

  measure: sum_num_of_contracts {
    label: "# Contracts"
    description: "The count of distinct contracts per worker per month, which may involve different products."
    hidden: yes
    sql: ${num_of_contracts};;
    type: sum
    value_format_name: decimal_0
    group_label: "_Support"
  }

  measure: avg_num_of_contracts {
    label: "Avg Contracts per Worker"
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
    sql: div0(${sum_num_of_contracts}, ${num_workers});;
    type: number
    value_format_name: decimal_1
    group_label: "Worker Rates"
  }

  measure: rate_worker_churn_mom {
    label: "% Worker Churn MoM"
    description: "Worker churn rate month-over-month."
    sql: div0(${num_workers_churn_mom}, ${num_workers_active_start_of_month});;
    type: number
    value_format_name: percent_2
    group_label: "Worker Rates"
  }

  measure: rate_worker_upgrade_mom {
    label: "% Worker Upgrade MoM"
    description: "Worker upgrade rate month-over-month."
    sql: div0(${num_workers_upgrade_mom}, ${num_workers_active_start_of_month});;
    type: number
    value_format_name: percent_2
    group_label: "Worker Rates"
  }

  measure: rate_worker_downgrade_mom {
    label: "% Worker Downgrade MoM"
    description: "Worker downgrade rate month-over-month."
    sql: div0(${num_workers_downgrade_mom}, ${num_workers_active_start_of_month});;
    type: number
    value_format_name: percent_2
    group_label: "Worker Rates"
  }

  measure: net_mrr_change_from_upgrades_mom {
    label: "$ Net MRR Change from Upgrades"
    description: "Total MRR expansion reduced by contraction from upgrading Workers."
    sql: iff(product_activity_type = 'upgrade', ${mrr_expanded_mom} - ${mrr_contracted_mom}, 0) ;;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: net_mrr_change_from_downgrades_mom {
    label: "$ Net MRR Change from Downgrades"
    description: "Total MRR expansion reduced by contraction from upgrading Workers."
    sql: iff(product_activity_type = 'downgrade', ${mrr_expanded_mom} - ${mrr_contracted_mom}, 0) ;;
    type: sum
    value_format_name: usd
    group_label: "Worker MRR"
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    group_label: "Retention Measures"
    description: "Percentage of expected MRR that was realized. This accounts for all changes in revenue (such as at risk workers and FX changes)."
    type:  number
    value_format_name: percent_2
    sql:
    (${sum_mrr_expected_mom} + ${sum_mrr_expanded_mom} - ${sum_mrr_churned_mom} - ${sum_mrr_contracted_mom})
    / nullif(${sum_mrr_expected_mom},0);;
    link: {label: "NRR by CSM"  url: "{{ csm_nrr_details._link }}&sorts=fact_retention_worker_monthly.net_revenue_retention+desc"}
    link: {label: "NRR by Organization"  url: "{{ org_nrr_details._link }}&sorts=fact_retention_worker_monthly.net_revenue_retention+desc"}
    link: {label: "Organization MRR Details"  url: "{{ organization_mrr_details._link }}"}
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    group_label: "Retention Measures"
    description: "Percentage of MRR that is retained at the end of a period, out of the MRR present at the beginning of the period. MRR Retention will decrease as paying workers move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_retained_mom} / nullif(${sum_mrr_expected_mom},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "MRR Retention by CSM"  url: "{{ csm_mrr_retention_details._link }}&sorts=fact_retention_worker_monthly.mrr_retention+desc"}
    link: {label: "MRR Retention by Organization"  url: "{{ org_mrr_retention_details._link }}&sorts=fact_retention_worker_monthly.mrr_retention+desc"}
    link: {label: "Organization MRR Details"  url: "{{ organization_mrr_details._link }}&sorts=fact_retention_worker_monthly.sum_mrr_retained_mom+desc"}
  }

  measure: workers_retention {
    label: "% Workers Retention"
    group_label: "Retention Measures"
    description: "Percentage of workers that are retained at the end of a period, out of the workers present at the beginning of the period. Worker Retention will decrease as workers move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${num_workers_retained_mom} / nullif(${num_workers_expected_mom},0)   ;;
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

  dimension: dynamic_date_field {
    label: "Date Field Dynamic"
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'month' %}
            ${reporting_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${reporting_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${reporting_year}
          {% else %}
            ${reporting_month}
          {% endif %} ;;
  }

  dimension: dynamic_grouping {
    group_label: "Dynamic Fields"
    label: "CS Grouping Dynamic"
    description: "Dimension field used to change the grouping field by parameter selection."
    label_from_parameter: grouping
    sql:
          {% if grouping._parameter_value == 'org_segment' %}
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

# ---------------- Dummy Fields ----------------

  measure: organization_mrr_details {
    drill_fields: [organization_mrr_details*]
    hidden:yes
    sql: 1=1 ;;
  }

# ---------------- Drill Sets ----------------
  set: organization_mrr_details {
    fields: [
      customer_success_manager.user_name,
      organization_id,
      dim_organization.company_name,
      sum_mrr_new_mom,
      sum_mrr_expected_mom,
      sum_mrr_at_risk_mom,
      sum_mrr_retained_mom,
      net_revenue_retention
    ]
  }

#}

}
