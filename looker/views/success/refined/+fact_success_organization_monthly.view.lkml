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
  dimension: engagement_strength_2m {
    group_label: "Organization Dimensions"
    label: "Engagement Strength 2 Months Before"
    description: "Classification of the level of engagement strength for each Organization between 'Disengaged', 'Low Engagement', 'High Engagement' and 'Slack Engagement', 2 months prior to the reporting month."
    type: string
    sql:
      lag(${engagement_strength}, 2)
        over (
          partition by ${organization_id}
          order by ${reporting_month} asc
        )
    ;;
  }
#}

##################
#----MEASURES----#
##################

#{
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

  measure: count_organizations {
    label: "Count Organizations"
    description: "Number of organizations."
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_churned {
    label: "Count Organizations Churned"
    description: "Number of churned organizations."
    sql: ${organization_id};;
    filters: [is_churn: "1"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_churned {
    label: "% Organizations Churned"
    description: "Percentage of churned organizations."
    sql: ${count_organizations_churned} / nullif(${count_organizations},0) ;;
    type: number
    value_format_name: percent_2
  }
#}

}
