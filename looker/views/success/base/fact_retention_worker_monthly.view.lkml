view: fact_retention_worker_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.fact_retention_worker_monthly
   -- if prod -- analytics.customer_success.fact_retention_worker_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIANO_GARCIA' ;;
## Created date:12/09/24;;
## Updated date:12/09/24;;
## Description:'Temp model to surface the initial worker retention metrics to the CS stakeholders. The worker retention metric will later be integrated into a refactore overal Retention model';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden: yes
    description: "This is a unique key on month, organization_id and hris_profile_id."
    group_label: "_Support"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    hidden: yes
    description: "Deel organization identifier that the revenue activity is attributed to"
    group_label: "_Support"
  }

  dimension: hris_profile_id {
    type: string
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to profile on hris_profiles table"
    group_label: "Worker Dimensions"
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year, raw, date]
    sql: ${TABLE}.reporting_month ;;
    description: "Month that the organization's revenue activity occurred"
  }

  dimension: saas_revenue_activity_type {
    type: string
    sql: ${TABLE}.saas_revenue_activity_type ;;
    description: "This field describes the status of an organization's SaaS revenue activity.
It categorizes organizations monthly based on their SaaS revenue patterns into the following types:

    *Pre-SaaS: The organization hasn't generated any SaaS revenue yet.
    *New Business: The organization has generated its first SaaS revenue.
    *At Risk: The organization has stopped generating SaaS revenue for the first month or is in the first month without revenue and the month is not over yet.
    *Churn: The organization has not generated SaaS revenue for two consecutive months.
    *Churned: The organization has not generated SaaS revenue for more than two months.
    *Flat: The organization's SaaS revenue is the same as the previous month.
    *Price Up: The organization's SaaS revenue has increased compared to the previous month.
    *Price Down: The organization's SaaS revenue has decreased compared to the previous month.
    *Win Back: The organization has returned to generating SaaS revenue after being churned.
    *Return: The organization has returned to generating SaaS revenue after being at risk."
    group_label: "Worker Dimensions"
  }

  dimension: product_activity_type {
    type: string
    sql: ${TABLE}.product_activity_type ;;
    description: "This field describes the type of product activity for an organization's worker in a given month. The possible activity types are:

    *New Business: The worker has generated its first SaaS revenue.
    *At Risk: The worker has stopped generating SaaS revenue for the first month or is in the first month without revenue and the month is not over yet.
    *Churn: The worker has not generated SaaS revenue for two consecutive months.
    *Churned: The worker has not generated SaaS revenue for more than two months.
    *Flat: The worker's product remains unchanged compared to the previous month.
    *Upgrade: The worker has upgraded to a product with higher weight (e.g., IC to EOR) compared to the previous month.
    *Downgrade: The worker has downgraded to a product with lower weight (e.g., EOR to IC) compared to the previous month.
    *Win Back: The worker's product activity resumed after being marked as churned.
    *Return: The worker's product activity resumed after being at risk."
    group_label: "Worker Dimensions"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The primary product code assigned to the higest tier contract active for the worker in the reporting month."
    group_label: "Worker Dimensions"
  }

  dimension: prev_primary_product_code_1mth {
    type: string
    sql: ${TABLE}.prev_primary_product_code_1mth ;;
    description: "The primary product code from the previous month."
    group_label: "Worker Dimensions"
  }

  dimension: is_churning_end_of_month {
    type: yesno
    sql: ${TABLE}.is_churning_end_of_month ;;
    description: "Returns TRUE for hris profiles that completes their 2nd consecutive month with no SaaS revenue in a given month."
    group_label: "Worker Booleans"
  }

  dimension: is_churned_end_of_month {
    type: yesno
    sql: ${TABLE}.is_churned_end_of_month ;;
    description: "Returns TRUE for hris profiles that completes 2 or more consecutive months with no SaaS revenue in a given month."
    group_label: "Worker Booleans"
  }

  dimension: is_active_start_of_month {
    type: yesno
    sql: ${TABLE}.is_active_start_of_month ;;
    description: "Returns TRUE for hris profiles that starts as active in a given month."
    group_label: "Worker Booleans"
  }

  dimension: is_active_end_of_month {
    type: yesno
    sql: ${TABLE}.is_active_end_of_month ;;
    description: "Returns TRUE for hris profiles that are or become active in a given month."
    group_label: "Worker Booleans"
  }

  dimension: workers_active_start_of_month {
    type: number
    sql: ${TABLE}.workers_active_start_of_month ;;
    hidden: yes
    description: "The number of workers which are active at the start of the reporting month."
    group_label: "_Support"
  }

  dimension: workers_new_business_mom {
    type: number
    sql: ${TABLE}.workers_new_business_mom ;;
    hidden: yes
    description: "Number of workers categorized as new business this month, based on generating their first SaaS revenue. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_flat_mom {
    type: number
    sql: ${TABLE}.workers_flat_mom ;;
    hidden: yes
    description: "Number of workers with the same product compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_win_back_mom {
    type: number
    sql: ${TABLE}.workers_win_back_mom ;;
    hidden: yes
    description: "Number of workers whose product activity resumed this month after previously being marked as churned. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_retained_mom {
    type: number
    sql: ${TABLE}.workers_retained_mom ;;
    hidden: yes
    description: "Number of workers that should have continued into this month, if no new, upsell or saved activity occurred."
    group_label: "_Support"
  }

  dimension: workers_expected_mom {
    type: number
    sql: ${TABLE}.workers_expected_mom ;;
    hidden: yes
    description: "Number of workers that should be present this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades."
    group_label: "_Support"
  }

  dimension: workers_upgrade_mom {
    type: number
    sql: ${TABLE}.workers_upgrade_mom ;;
    hidden: yes
    description: "Number of workers who upgraded to a product with higher weight (e.g., IC to EOR) this month. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_downgrade_mom {
    type: number
    sql: ${TABLE}.workers_downgrade_mom ;;
    hidden: yes
    description: "Number of workers who downgraded to a product with lower weight (e.g., EOR to IC) this month. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_at_risk_mom {
    type: number
    sql: ${TABLE}.workers_at_risk_mom ;;
    hidden: yes
    description: "Number of workers marked as at risk this month, based on stopping SaaS revenue generation for the first month. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_return_mom {
    type: number
    sql: ${TABLE}.workers_return_mom ;;
    hidden: yes
    description: "Number of workers whose product activity resumed this month after previously being at risk. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: workers_churn_mom {
    type: number
    sql: ${TABLE}.workers_churn_mom ;;
    hidden: yes
    description: "Number of workers who churned this month, defined as two consecutive months without SaaS revenue. Compared to the previous month."
    group_label: "_Support"
  }

  dimension: mrr_expected_mom {
    type: number
    sql: ${TABLE}.mrr_expected_mom ;;
    hidden: yes
    description: "MRR the account should have generated this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades."
    group_label: "_Support"
  }

  dimension: mrr_retained_mom {
    type: number
    sql: ${TABLE}.mrr_retained_mom ;;
    hidden: yes
    description: "MRR that should have continued into this month, if no new, upsell or saved activity occurred."
    group_label: "_Support"
  }

  dimension: mrr_new_mom {
    type: number
    sql: ${TABLE}.mrr_new_mom ;;
    hidden: yes
    description: "MRR gained from new business, reflecting revenue from new workers compared to the previous month."
    group_label: "_Support"
  }

  dimension: mrr_expanded_mom {
    type: number
    sql: ${TABLE}.mrr_expanded_mom ;;
    hidden: yes
    description: "MRR expansion among existing workers, reflecting growth in revenue compared to the previous month."
    group_label: "_Support"
  }

  dimension: mrr_contracted_mom {
    type: number
    sql: ${TABLE}.mrr_contracted_mom ;;
    hidden: yes
    description: "MRR reduction from current workers, indicating a decrease in revenue compared to the previous month."
    group_label: "_Support"
  }

  dimension: mrr_at_risk_mom {
    type: number
    sql: ${TABLE}.mrr_at_risk_mom ;;
    hidden: yes
    description: "MRR flagged as at risk, reflecting revenue from workers at risk of churn compared to the previous month."
    group_label: "_Support"
  }

  dimension: mrr_returned_mom {
    type: number
    sql: ${TABLE}.mrr_returned_mom ;;
    hidden: yes
    description: "MRR returned, reflecting revenue from workers who returned to active status this month after previously being at risk."
    group_label: "_Support"
  }

  dimension: mrr_won_back_mom {
    type: number
    sql: ${TABLE}.mrr_won_back_mom ;;
    hidden: yes
    description: "MRR regained from workers who were won back."
    group_label: "_Support"
  }

  dimension: mrr_churned_mom {
    type: number
    sql: ${TABLE}.mrr_churned_mom ;;
    hidden: yes
    description: "MRR lost due to workers who churned."
    group_label: "_Support"
  }

  dimension: revenue_usd {
    type: number
    sql: ${TABLE}.revenue_usd ;;
    hidden: yes
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
    group_label: "_Support"
  }

  dimension: saas_revenue_usd {
    type: number
    sql: ${TABLE}.saas_revenue_usd ;;
    hidden: yes
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
    group_label: "_Support"
  }

  dimension: num_of_contracts {
    type: number
    sql: ${TABLE}.num_of_contracts ;;
    hidden: yes
    description: "The count of distinct contracts per worker per month, which may involve different products."
    group_label: "_Support"
  }

#}

}
