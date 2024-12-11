include: "/looker/views/dbt_success/base/fact_retention_worker_monthly.view.lkml"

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


#}

}
