include: "../base/fact_success_organization_monthly.view.lkml"

view: +fact_success_organization_monthly {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: engagement_strength_vlooker {
    group_label: "Organization Dimensions"
    label: "Engagement Strength"
    type: string
    sql:
      case
        when ${engagement_strength} = 'Disengaged' then '1. disengaged'
        when ${engagement_strength} = 'Low Engagement' then '2. low engagement'
        when ${engagement_strength} = 'High Engagement' then '3. high engagement'
        when ${engagement_strength} = 'Slack Engagement' then '4. slack engagement'
      end
    ;;
  }

  dimension: engagement_strength_2m_vlooker {
    group_label: "Organization Dimensions"
    label: "Engagement Strength 2M"
    type: string
    sql:
      case
        when ${engagement_strength_2m} = 'Disengaged' then '1. disengaged'
        when ${engagement_strength_2m} = 'Low Engagement' then '2. low engagement'
        when ${engagement_strength_2m} = 'High Engagement' then '3. high engagement'
        when ${engagement_strength_2m} = 'Slack Engagement' then '4. slack engagement'
      end
    ;;
  }
#}

##################
#----MEASURES----#
##################

#{
  measure: mrr_at_risk {
    label: "MRR At Risk"
    description: "MRR flagged as at risk, indicating revenue from orgs/products at risk compared to the previous month."
    sql: ${mrr_at_risk_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_churned {
    label: "MRR Churned"
    description: "MRR lost due to organizations/products churned, compared to the previous month."
    sql: ${mrr_churned_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_contracted {
    label: "MRR Contracted"
    description: "MRR reduction from current customers compared to the previous month."
    sql: ${mrr_contracted_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_expanded {
    label: "MRR Expanded"
    description: "MRR expansion among existing customers compared to the previous month."
    sql: ${mrr_expanded_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_new {
    label: "MRR New"
    description: "MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month."
    sql: ${mrr_new_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_returned {
    label: "MRR Returned"
    description: "MRR returned, reflecting revenue from organizations/products that returned to active SaaS this month after previously being at risk. Compared to the previous month."
    sql: ${mrr_returned_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_won_back {
    label: "MRR Won Back"
    description: "MRR regained from won-back organizations/products, compared to the previous month."
    sql: ${mrr_won_back_mom};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr {
    label: "MRR"
    description: "Monthly Recurring Revenue - Sum of all SaaS Revenue in USD."
    sql: ${saas_revenue_usd_0m};;
    type: sum
    value_format_name: usd_0
  }

  measure: arr {
    label: "ARR"
    description: "Annual Recurring Revenue - MRR multiplied by 12 (months)."
    sql: ${mrr} * 12;;
    type: number
    value_format_name: usd_0
  }

  measure: sum_saas_revenue_0m {
    label: "Sum SaaS Revenue 0M"
    description: "Total SaaS revenue in the Reporting Month, for all organizations that had revenue 12 months before."
    sql: ${saas_revenue_usd_0m};;
    type: sum
    value_format_name: usd_0
  }

  measure: sum_saas_revenue_12m {
    label: "Sum SaaS Revenue 12M"
    description: "Total SaaS revenue 12 months prior to the Reporting Month."
    sql: ${saas_revenue_usd_12m};;
    type: sum
    value_format_name: usd_0
  }

  measure: nrr {
    label: "% NRR"
    description: "Net revenue retention (NRR) is calculated by comparing the saas revenue at the start of a period with the saas revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    sql: ${sum_saas_revenue_0m} / nullif(${sum_saas_revenue_12m},0) ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_organizations {
    label: "Count Organizations"
    description: "Number of organizations."
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_500_active_start_of_month {
    label: "Count Organizations >$500 Active Start Of Month"
    description: "Number of organizations that with revenue higher than $500 that were active at the beginning of the month."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_under_500_usd: "No"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_500_churned {
    label: "Count Organizations >$500 Churned"
    description: "Number of churned organizations with revenue higher than $500."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_under_500_usd: "No", is_churning_end_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_churned {
    label: "% Organizations >$500 Churned"
    description: "Percentage of churned organizations with revenue higher than $500."
    sql: ${count_organizations_500_churned} / nullif(${count_organizations_500_active_start_of_month},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_overdue_invoices {
    label: "Count Overdue Invoices"
    description: "Number of overdue invoices due on the Reporting Month."
    sql: ${overdue_invoices_count};;
    type: sum
    value_format_name: decimal_0
  }

  measure: amount_overdue_invoices {
    label: "Amount Overdue Invoices"
    description: "Amount of overdue invoices due on the Reporting Month."
    sql: ${overdue_invoices_amount};;
    type: sum
    value_format_name: usd_0
  }

  measure: count_total_escalations {
    label: "Count Total Escalations"
    description: "Number of total escalations created on the Reporting Month."
    sql: ${total_escalations};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_open_escalations {
    label: "Count Open Escalations"
    description: "Number of open escalations created on the Reporting Month."
    sql: ${open_escalations};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_closed_escalations {
    label: "Count Closed Escalations"
    description: "Number of closed escalations created on the Reporting Month."
    sql: ${closed_escalations};;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_closed_escalations {
    label: "% Closed Escalations"
    description: "Percentage of closed escalations out of all escalations created on the Reporting Month."
    sql: ${count_closed_escalations} / nullif(${count_total_escalations},0);;
    type: number
    value_format_name: decimal_2
  }

  measure: total_time_to_close_escalations {
    label: "Total Time To Close Escalations"
    description: "Total amount of time spent (in days) to close the escalations created on the Reporting Month."
    sql: ${closed_escalations};;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: avg_time_to_close_escalations {
    label: "AVG Time To Close Escalations"
    description: "Average amount of time spent (in days) to close the escalations created on the Reporting Month."
    sql: ${total_time_to_close_escalations} / nullif(${count_closed_escalations},0);;
    type: number
    value_format_name: decimal_1
  }

#}

}
