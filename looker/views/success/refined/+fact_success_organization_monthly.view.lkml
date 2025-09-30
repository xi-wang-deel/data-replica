include: "../base/fact_success_organization_monthly.view.lkml"

view: +fact_success_organization_monthly {

##################
#---PARAMETERS---#
##################

#{
  parameter: engagement_charts_dimension_parameter {
    type: unquoted
    allowed_value: {
      label: "Engagement Strength"
      value: "engagement_strength"
    }
    allowed_value: {
      label: "Engagement Strength 2M Before"
      value: "engagement_strength_2m"
    }
    allowed_value: {
      label: "Engagement Status"
      value: "engagement_status"
    }
    allowed_value: {
      label: "Engagement Status 2M Before"
      value: "engagement_status_2m"
    }
    allowed_value: {
      label: "Engagement Framework Status"
      value: "engagement_framework_status"
    }
    allowed_value: {
      label: "Engagement Framework Status 2M Before"
      value: "engagement_framework_status_2m"
    }
    default_value: "engagement_framework_status_2m"
    description: "Select an option for the CS Engagement charts."
  }

  parameter: tech_stack_charts_dimension_parameter {
    type: unquoted
    allowed_value: {
      label: "Data Score"
      value: "data_score"
    }
    allowed_value: {
      label: "Data Score 2M Before"
      value: "data_score_2m"
    }
    allowed_value: {
      label: "Risk Score"
      value: "risk_score"
    }
    allowed_value: {
      label: "Risk Score 2M Before"
      value: "risk_score_2m"
    }
    allowed_value: {
      label: "Consolidation Score"
      value: "consolidation_score"
    }
    allowed_value: {
      label: "Consolidation Score 2M Before"
      value: "consolidation_score_2m"
    }
    allowed_value: {
      label: "Tech Stack Score"
      value: "tech_stack_score"
    }
    allowed_value: {
      label: "Tech Stack Score 2M Before"
      value: "tech_stack_score_2m"
    }
    default_value: "data_score_2m"
    description: "Select an option for the CS Tech Stack charts."
  }

  parameter: high_growth_client_definition_parameter {
    type: unquoted
    allowed_value: {
      label: "3M - Initial Segment"
      value: "3m_initial_segment"
    }
    allowed_value: {
      label: "3M - Final Segment"
      value: "3m_final_segment"
    }
    allowed_value: {
      label: "6M - Initial Segment"
      value: "6m_initial_segment"
    }
    allowed_value: {
      label: "6M - Final Segment"
      value: "6m_final_segment"
    }
    allowed_value: {
      label: "12M - Initial Segment"
      value: "12m_initial_segment"
    }
    allowed_value: {
      label: "12M - Final Segment"
      value: "12m_final_segment"
    }
    default_value: "12m_final_segment"
    description: "Select an option for the high growth client definition (should the comparison look at 3, 6 or 12m; should the growth threshold be based on the segment at the beginning / end of the comparison timeframe)."
  }

  parameter: breakdown_dimension_parameter {
    type: unquoted
    allowed_value: {
      label: "Account Owner Region"
      value: "account_owner_region"
    }
    allowed_value: {
      label: "Account Owner Sub Region"
      value: "account_owner_sub_region"
    }
    allowed_value: {
      label: "CSM Segment (Reporting Date)"
      value: "csm_client_segment"
    }
    allowed_value: {
      label: "CSM Segment (Current Date)"
      value: "csm_client_segment_current"
    }
    allowed_value: {
      label: "CSM Segment (12M)"
      value: "csm_client_segment_12m"
    }
    allowed_value: {
      label: "CSM (Reporting Date)"
      value: "csm_name"
    }
    allowed_value: {
      label: "CSM (Current Date)"
      value: "csm_name_current"
    }
    allowed_value: {
      label: "CSM Manager (Reporting Date)"
      value: "csm_manager_name"
    }
    allowed_value: {
      label: "CSM Manager (Current Date)"
      value: "csm_manager_name_current"
    }
    allowed_value: {
      label: "Golden Status (Reporting Date)"
      value: "golden_status"
    }
    allowed_value: {
      label: "Golden Status (12M)"
      value: "golden_status_12m"
    }
    default_value: "account_owner_region"
    description: "Select a dimension for the chart breakdowns."
  }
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

  dimension: client_engagement_status_vlooker {
    group_label: "Organization Dimensions"
    label: "Client Engagement Status"
    type: string
    sql:
      case
        when ${client_engagement_status} = 'disengaged' then '1. disengaged'
        when ${client_engagement_status} = 'low_engagement' then '2. low engagement'
        when ${client_engagement_status} = 'high_engagement' then '3. high engagement'
        when ${client_engagement_status} = 'golden_flat' then '4. golden flat'
        when ${client_engagement_status} = 'golden_growing' then '5. golden growing'
        when ${client_engagement_status} = 'golden_expanding' then '6. golden expanding'
      end
    ;;
  }

  dimension: client_engagement_status_2m_vlooker {
    group_label: "Organization Dimensions"
    label: "Client Engagement Status 2M"
    type: string
    sql:
      case
        when ${client_engagement_status_2m} = 'disengaged' then '1. disengaged'
        when ${client_engagement_status_2m} = 'low_engagement' then '2. low engagement'
        when ${client_engagement_status_2m} = 'high_engagement' then '3. high engagement'
        when ${client_engagement_status_2m} = 'golden_flat' then '4. golden flat'
        when ${client_engagement_status_2m} = 'golden_growing' then '5. golden growing'
        when ${client_engagement_status_2m} = 'golden_expanding' then '6. golden expanding'
      end
    ;;
  }

  dimension: data_score_group {
    group_label: "Organization Dimensions"
    label: "Data Score Group"
    type: string
    sql:
      case
        when ${data_score_} <= 1 then '1. 0 - 1 points'
        when ${data_score_} <= 3 then '2. 1 - 3 points'
        when ${data_score_} <= 5 then '3. 3 - 5 points'
      end
    ;;
  }

  dimension: data_score_2m_group {
    group_label: "Organization Dimensions"
    label: "Data Score 2M Group"
    type: string
    sql:
      case
        when ${data_score_2m_} <= 1 then '1. 0 - 1 points'
        when ${data_score_2m_} <= 3 then '2. 1 - 3 points'
        when ${data_score_2m_} <= 5 then '3. 3 - 5 points'
      end
    ;;
  }

  dimension: risk_score_group {
    group_label: "Organization Dimensions"
    label: "Risk Score Group"
    type: string
    sql:
      case
        when ${risk_score_} < 2 then '1. 0 - 2 points'
        when ${risk_score_} < 3 then '2. 2 - 3 points'
        when ${risk_score_} <= 4 then '3. 3 - 4 points'
      end
    ;;
  }

  dimension: risk_score_2m_group {
    group_label: "Organization Dimensions"
    label: "Risk Score 2M Group"
    type: string
    sql:
      case
        when ${risk_score_2m_} < 2 then '1. 0 - 2 points'
        when ${risk_score_2m_} < 3 then '2. 2 - 3 points'
        when ${risk_score_2m_} <= 4 then '3. 3 - 4 points'
      end
    ;;
  }

  dimension: tech_stack_score_group {
    group_label: "Organization Dimensions"
    label: "Tech Stack Score Group"
    type: string
    sql:
      case
        when ${tech_stack_score_} < 3 then '1. 0 - 3 points'
        when ${tech_stack_score_} < 6 then '2. 3 - 6 points'
        when ${tech_stack_score_} <= 9 then '3. 6 - 9 points'
      end
    ;;
  }

  dimension: tech_stack_score_2m_group {
    group_label: "Organization Dimensions"
    label: "Tech Stack Score 2M Group"
    type: string
    sql:
      case
        when ${tech_stack_score_2m_} < 3 then '1. 0 - 3 points'
        when ${tech_stack_score_2m_} < 6 then '2. 3 - 6 points'
        when ${tech_stack_score_2m_} <= 9 then '3. 6 - 9 points'
      end
    ;;
  }

  dimension: engagement_charts_dimension {
    group_label: "Dashboard Dimensions"
    label: "CS Engagement Charts Dimension"
    type: string
    sql:
      case
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_strength' then ${engagement_strength_vlooker}
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_status' then ${client_engagement_status_vlooker}
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_framework_status' then ${csm_engagement_framework_status}
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_strength_2m' then ${engagement_strength_2m_vlooker}
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_status_2m' then ${client_engagement_status_2m_vlooker}
        when '{% parameter engagement_charts_dimension_parameter %}' = 'engagement_framework_status_2m' then ${csm_engagement_framework_status_2m}
      end
    ;;
  }

  dimension: tech_stack_charts_dimension {
    group_label: "Dashboard Dimensions"
    label: "CS Tech Stack Charts Dimension"
    type: string
    sql:
      case
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'data_score' then ${data_score_group}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'risk_score' then ${risk_score_group}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'consolidation_score' then ${consolidation_score_}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'tech_stack_score' then ${tech_stack_score_group}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'data_score_2m' then ${data_score_2m_group}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'risk_score_2m' then ${risk_score_2m_group}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'consolidation_score_2m' then ${consolidation_score_2m_}
        when '{% parameter tech_stack_charts_dimension_parameter %}' = 'tech_stack_score_2m' then ${tech_stack_score_2m_group}
      end
    ;;
  }

  dimension: is_high_growth_client {
    group_label: "Organization Flags"
    label: "Is High Growth"
    type: yesno
    sql:
      case
        when '{% parameter high_growth_client_definition_parameter %}' = '3m_initial_segment' then ${is_high_growth_client_3m_based_on_initial_segment}
        when '{% parameter high_growth_client_definition_parameter %}' = '6m_initial_segment' then ${is_high_growth_client_6m_based_on_initial_segment}
        when '{% parameter high_growth_client_definition_parameter %}' = '12m_initial_segment' then ${is_high_growth_client_12m_based_on_initial_segment}
        when '{% parameter high_growth_client_definition_parameter %}' = '3m_final_segment' then ${is_high_growth_client_3m_based_on_final_segment}
        when '{% parameter high_growth_client_definition_parameter %}' = '6m_final_segment' then ${is_high_growth_client_6m_based_on_final_segment}
        when '{% parameter high_growth_client_definition_parameter %}' = '12m_final_segment' then ${is_high_growth_client_12m_based_on_final_segment}
      end
    ;;
  }

  dimension: breakdown_dimension {
    group_label: "Dashboard Dimensions"
    label: "Breakdown Dimension"
    type: string
    sql:
      case
        when '{% parameter breakdown_dimension_parameter %}' = 'account_owner_region' then ${dim_organization.account_owner_region}
        when '{% parameter breakdown_dimension_parameter %}' = 'account_owner_sub_region' then ${dim_organization.account_owner_sub_region}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_client_segment' then ${fact_success_organization_monthly.csm_client_segment}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_client_segment_current' then ${fact_success_organization_monthly.csm_client_segment_current}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_client_segment_12m' then ${fact_success_organization_monthly.csm_client_segment_12m}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_name' then ${fact_success_organization_monthly.csm_name}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_name_current' then ${fact_success_organization_monthly.csm_name_current}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_manager_name' then ${fact_success_organization_monthly.csm_manager_name}
        when '{% parameter breakdown_dimension_parameter %}' = 'csm_manager_name_current' then ${fact_success_organization_monthly.csm_manager_name_current}
        when '{% parameter breakdown_dimension_parameter %}' = 'golden_status' then ${fact_success_organization_monthly.is_golden_organization}
        when '{% parameter breakdown_dimension_parameter %}' = 'golden_status_12m' then ${fact_success_organization_monthly.is_golden_organization_12m}
      end
    ;;
  }
#}

##################
#----MEASURES----#
##################

#{
  ### GENERAL ###
  measure: count_organizations {
    group_label: "General Metrics"
    label: "Count Organizations"
    description: "Number of organizations."
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_active_start_of_month {
    group_label: "General Metrics"
    label: "Count Organizations Active Start Of Month"
    description: "Number of organizations that were active at the start of the month."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_active_start_of_12m_ago {
    group_label: "General Metrics"
    label: "Count Organizations Active Start Of 12M Ago"
    description: "Number of organizations that were active at the start of the month, 12 months prior to the Reporting Month."
    sql: ${organization_id};;
    filters: [is_active_start_of_12m_ago: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_500_active_start_of_month {
    group_label: "General Metrics"
    label: "Count Organizations >$500 Active Start Of Month"
    description: "Number of organizations with revenue higher than $500 that were active at the start of the month."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_under_500_usd: "No"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_workers_active_start_of_month {
    group_label: "General Metrics"
    label: "Count Workers Active Start Of Month"
    description: "Number of active workers at the start of the Reporting Month."
    sql: ${workers_active_start_of_month_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_golden_organizations {
    group_label: "General Metrics"
    label: "Count Golden Organizations"
    description: "Number of organizations that are Golden in the reporting month."
    sql: ${organization_id};;
    filters: [is_golden_organization: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_golden_organizations_active_start_of_month {
    group_label: "General Metrics"
    label: "Count Golden Organizations Active Start of Month"
    description: "Number of active organizations that are Golden in the reporting month."
    sql: ${organization_id};;
    filters: [is_golden_organization: "Yes", is_active_start_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_golden_organizations {
    group_label: "General Metrics"
    label: "% Golden Organizations"
    description: "% of organizations that are Golden in the reporting month."
    sql: ${count_golden_organizations} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: perc_golden_organizations_active_start_of_month {
    group_label: "General Metrics"
    label: "% Golden Organizations Active Start of Month"
    description: "% of active organizations that are Golden in the reporting month."
    sql: ${count_golden_organizations_active_start_of_month} / nullif(${count_organizations_active_start_of_month}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  ### CHURN ###
  measure: count_organizations_churning {
    group_label: "Churn Metrics"
    label: "Count Organizations Churning"
    description: "Number of churning organizations (active at the start of the month)."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_churning_end_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_churning {
    group_label: "Churn Metrics"
    label: "% Organizations Churning"
    description: "Percentage of churning organizations (active at the start of the month)."
    sql: ${count_organizations_churning} / nullif(${count_organizations_active_start_of_month},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_organizations_churned_annually {
    group_label: "Churn Metrics"
    label: "Count Organizations Churned Annually"
    description: "Number of churned organizations (active at the start of the month, 12 months prior to the Reporting Month)."
    sql: ${organization_id};;
    filters: [is_active_start_of_12m_ago: "Yes", is_churned_end_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_churned_annually {
    group_label: "Churn Metrics"
    label: "% Organizations Churned Annually"
    description: "Percentage of churned organizations (active at the start of the month, 12 months prior to the Reporting Month)."
    sql: ${count_organizations_churned_annually} / nullif(${count_organizations_active_start_of_12m_ago},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_organizations_500_churning {
    group_label: "Churn Metrics"
    label: "Count Organizations >$500 Churning"
    description: "Number of churning organizations (active at the start of the month, with revenue higher than $500)."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_under_500_usd: "No", is_churning_end_of_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_500_churning {
    group_label: "Churn Metrics"
    label: "% Organizations >$500 Churning"
    description: "Percentage of churning organizations (active at the start of the month, with revenue higher than $500)."
    sql: ${count_organizations_500_churning} / nullif(${count_organizations_500_active_start_of_month},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_organizations_missing_churn_main_reason {
    group_label: "Churn Metrics"
    label: "Count Organizations Missing Churn Main Reason"
    description: "Number of churned organizations (active at the start of the month) for which we haven't captured the Churn Main Reason."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_churning_end_of_month: "Yes", is_missing_churn_main_reason: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_missing_churn_main_reason {
    group_label: "Churn Metrics"
    label: "% Organizations Missing Churn Main Reason"
    description: "Percentage of churned organizations (active at the start of the month) for which we haven't captured the Churn Main Reason."
    sql: ${count_organizations_missing_churn_main_reason} / nullif(${count_organizations_churning},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_organizations_missing_churn_sub_reason {
    group_label: "Churn Metrics"
    label: "Count Organizations Missing Churn Sub Reason"
    description: "Number of churned organizations (active at the start of the month) for which we haven't captured the Churn Sub-Reason."
    sql: ${organization_id};;
    filters: [is_active_start_of_month: "Yes", is_churning_end_of_month: "Yes", is_missing_churn_sub_reason: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_missing_churn_sub_reason {
    group_label: "Churn Metrics"
    label: "% Organizations Missing Churn Sub-Reason"
    description: "Percentage of churned organizations (active at the start of the month) for which we haven't captured the Churn Sub-Reason."
    sql: ${count_organizations_missing_churn_sub_reason} / nullif(${count_organizations_churning},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_organizations_surprise_churn {
    group_label: "Churn Metrics"
    label: "Count Organizations Surprise Churn"
    description: "Count of organizations that had a surprise churn (organization had at least 1 escalation created 3 months prior to the Reporting Month and churned within the last 4 months - including the Reporting Month)."
    sql: ${organization_id};;
    filters: [is_surprise_churn: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_organizations_with_escalations_3m_ago {
    group_label: "Churn Metrics"
    label: "Count Organizations With Escalations 3M Ago"
    description: "Count of organizations that had escalations 3 months prior to the Reporting Month."
    sql: ${organization_id};;
    filters: [had_escalations_3m_ago: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_organizations_surprise_churn {
    group_label: "Churn Metrics"
    label: "% Surprise Churn"
    description: "Percentage of organizations that had a surprise churn (organization had at least 1 escalation created 3 months prior to the Reporting Month and churned within the last 4 months - including the Reporting Month), out of all organizations that had at least 1 escalation created in the previous Reporting Month."
    sql: ${count_organizations_surprise_churn} / nullif(${count_organizations_with_escalations_3m_ago},0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_workers_churning {
    group_label: "Churn Metrics"
    label: "Count Workers Churning"
    description: "Number of churning workers on the Reporting Month."
    sql: ${workers_churn_mom_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_workers_churning {
    group_label: "Churn Metrics"
    label: "% Workers Churning"
    description: "Percentage of churning workers."
    sql: ${count_workers_churning} / nullif(${count_workers_active_start_of_month},0) ;;
    type: number
    value_format_name: percent_2
  }

  ### REVENUE ###
  measure: mrr_mom {
    group_label: "Revenue Metrics"
    label: "MRR MoM"
    description: "Reflects SaaS revenue compared to the previous month."
    sql: ${mrr_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_at_risk_mom {
    group_label: "Revenue Metrics"
    label: "MRR At Risk MoM"
    description: "MRR flagged as at risk, indicating revenue from orgs/products at risk compared to the previous month."
    sql: ${mrr_at_risk_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_churned_mom {
    group_label: "Revenue Metrics"
    label: "MRR Churned MoM"
    description: "MRR lost due to organizations/products churned, compared to the previous month."
    sql: ${mrr_churned_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_contracted_mom {
    group_label: "Revenue Metrics"
    label: "MRR Contracted MoM"
    description: "MRR reduction from current customers compared to the previous month."
    sql: ${mrr_contracted_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_expanded_mom {
    group_label: "Revenue Metrics"
    label: "MRR Expanded MoM"
    description: "MRR expansion among existing customers compared to the previous month."
    sql: ${mrr_expanded_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_new_mom {
    group_label: "Revenue Metrics"
    label: "MRR New MoM"
    description: "MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month."
    sql: ${mrr_new_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_returned_mom {
    group_label: "Revenue Metrics"
    label: "MRR Returned MoM"
    description: "MRR returned, reflecting revenue from organizations/products that returned to active SaaS this month after previously being at risk. Compared to the previous month."
    sql: ${mrr_returned_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_won_back_mom {
    group_label: "Revenue Metrics"
    label: "MRR Won Back MoM"
    description: "MRR regained from won-back organizations/products, compared to the previous month."
    sql: ${mrr_won_back_mom_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_expanded_yoy {
    group_label: "Revenue Metrics"
    label: "MRR Expanded YoY"
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year. Only applies to organizations generating SaaS Revenue 12 months before the reprting date"
    sql: ${mrr_expanded_yoy_};;
    type: sum
    value_format_name: usd_0
  }

  measure: perc_mrr_expanded_yoy {
    group_label: "Revenue Metrics"
    label: "% MRR Expanded YoY"
    type: number
    sql: ${mrr_expanded_yoy} / nullif(${saas_revenue_usd_12m},0)  ;;
    description: "Percentage of NRR variance attributed to Expansion of existing products."
    value_format_name: percent_1
  }

  measure: mrr_contracted_yoy {
    group_label: "Revenue Metrics"
    label: "MRR Contracted YoY"
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    sql: ${mrr_contracted_yoy_};;
    type: sum
    value_format_name: usd_0
  }

  measure: perc_mrr_contracted_yoy {
    group_label: "Revenue Metrics"
    label: "% MRR Contracted YoY"
    type: number
    sql: -${mrr_contracted_yoy} / nullif(${saas_revenue_usd_12m},0)  ;;
    description: "Percentage of NRR variance attributed to Contraction of existing products."
    value_format_name: percent_1
  }

  measure: mrr_churned_yoy {
    group_label: "Revenue Metrics"
    label: "MRR Churned YoY"
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    sql: ${mrr_churned_yoy_};;
    type: sum
    value_format_name: usd_0
  }

  measure: perc_mrr_churned_yoy {
    group_label: "Revenue Metrics"
    label: "% MRR Churned YoY"
    type: number
    sql: -${mrr_churned_yoy} / nullif(${saas_revenue_usd_12m},0)  ;;
    description: "Percentage of NRR variance attributed to Churned products."
    value_format_name: percent_1
  }

  measure: mrr_cross_sell_yoy {
    group_label: "Revenue Metrics"
    label: "MRR Cross-Sell YoY"
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    sql: ${mrr_cross_sell_yoy_};;
    type: sum
    value_format_name: usd_0
  }

  measure: perc_mrr_cross_sell_yoy {
    group_label: "Revenue Metrics"
    label: "% MRR Cross-Sell YoY"
    type: number
    sql: ${mrr_cross_sell_yoy} / nullif(${saas_revenue_usd_12m},0)  ;;
    description: "Percentage of NRR variance attributed to Cross-Selling products."
    value_format_name: percent_1
  }

  measure: revenue_usd {
    group_label: "Revenue Metrics"
    label: "Revenue USD"
    description: "Total revenue."
    sql: ${revenue_usd_};;
    type: sum
    value_format_name: usd_0
  }

  measure: revenue_usd_0m {
    group_label: "Revenue Metrics"
    label: "Revenue USD 0M"
    description: "Total revenue in the Reporting Month, for all organizations that had revenue 12 months before."
    sql: ${revenue_usd_0m_};;
    type: sum
    value_format_name: usd_0
  }

  measure: revenue_usd_12m {
    group_label: "Revenue Metrics"
    label: "Revenue USD 12M"
    description: "Total revenue 12 months prior to the Reporting Month."
    sql: ${revenue_usd_12m_};;
    type: sum
    value_format_name: usd_0
  }

  measure: saas_revenue_usd {
    group_label: "Revenue Metrics"
    label: "SaaS Revenue USD"
    description: "Total SaaS revenue."
    sql: ${saas_revenue_usd_};;
    type: sum
    value_format_name: usd_0
  }

  measure: saas_revenue_usd_0m {
    group_label: "Revenue Metrics"
    label: "SaaS Revenue USD 0M"
    description: "Total SaaS revenue in the Reporting Month, for all organizations that had revenue 12 months before."
    sql: ${saas_revenue_usd_0m_};;
    type: sum
    value_format_name: usd_0
  }

  measure: saas_revenue_usd_12m {
    group_label: "Revenue Metrics"
    label: "SaaS Revenue USD 12M"
    description: "Total SaaS revenue 12 months prior to the Reporting Month."
    sql: ${saas_revenue_usd_12m_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr {
    group_label: "Revenue Metrics"
    label: "MRR"
    description: "Monthly Recurring Revenue - Sum of all SaaS Revenue in USD."
    sql: ${saas_revenue_usd_};;
    type: sum
    value_format_name: usd_0
  }

  measure: mrr_golden_organizations {
    group_label: "Revenue Metrics"
    label: "MRR Golden Organizations"
    description: "Monthly Recurring Revenue corresponding to Golden organizations."
    sql: ${saas_revenue_usd_};;
    filters: [is_golden_organization: "Yes"]
    type: sum
    value_format_name: usd_0
  }

  measure: nrr {
    group_label: "Revenue Metrics"
    label: "% NRR"
    description: "Net Revenue Retention (NRR) is calculated by comparing the revenue at the start of a period with the revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    sql: ${revenue_usd_0m} / nullif(${revenue_usd_12m},0) ;;
    type: number
    value_format_name: percent_1
  }

  measure: saas_nrr {
    group_label: "Revenue Metrics"
    label: "% SaaS NRR"
    description: "SaaS Net Revenue Retention (SaaS NRR) is calculated by comparing the SaaS revenue at the start of a period with the SaaS revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    sql: ${saas_revenue_usd_0m} / nullif(${saas_revenue_usd_12m},0) ;;
    type: number
    value_format_name: percent_1
  }

  measure: arr {
    group_label: "Revenue Metrics"
    label: "ARR"
    description: "Annual Recurring Revenue -MRR multiplied by 12 (months)."
    sql: ${mrr} * 12;;
    type: number
    value_format_name: usd_0
  }

  measure: avg_arr_per_org {
    group_label: "Revenue Metrics"
    label: "AVG ARR per Organization"
    description: "Average ARR per organization (active in month)."
    sql: ${arr} / nullif(${count_organizations_active_start_of_month}, 0);;
    type: number
    value_format_name: usd_0
  }

  measure: avg_arr_per_org_500 {
    group_label: "Revenue Metrics"
    label: "AVG ARR per Organization >$500"
    description: "Average ARR per organization (>$500 and active in month)."
    sql: ${arr} / nullif(${count_organizations_500_active_start_of_month}, 0);;
    type: number
    value_format_name: usd_0
  }

  measure: arr_golden_organizations {
    group_label: "Revenue Metrics"
    label: "ARR Golden Organizations"
    description: "Annual Recurring Revenue corresponding to Golden organizations."
    sql: ${mrr_golden_organizations} * 12;;
    type: number
    value_format_name: usd_0
  }

  measure: perc_arr_golden_organizations {
    group_label: "Revenue Metrics"
    label: "% ARR Golden Organizations"
    description: "% of ARR corresponding to Golden organizations."
    sql: ${arr_golden_organizations} / nullif(${arr}, 0);;
    type: number
    value_format_name: percent_2
  }

  ### CS ###
  measure: count_active_organizations_high_risk_competitor {
    group_label: "CS Metrics"
    label: "Count Active Organizations w/ High Risk Competitor"
    description: "Count of organizations that are active in the Reporting Month and have at least one High Risk Competitor across their Tech Stack."
    sql: ${organization_id} ;;
    filters: [is_active_start_of_month: "Yes", has_high_risk_competitor: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_active_organizations_high_risk_competitor {
    group_label: "CS Metrics"
    label: "% Active Organizations w/ High Risk Competitor"
    description: "Percentage of organizations that are active in the Reporting Month and have at least one High Risk Competitor across their Tech Stack."
    sql: ${count_active_organizations_high_risk_competitor} / nullif(${count_organizations_active_start_of_month}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_overdue_invoices {
    group_label: "CS Metrics"
    label: "Count Overdue Invoices"
    description: "Number of overdue invoices due on the Reporting Month."
    sql: ${overdue_invoices_count_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: amount_overdue_invoices {
    group_label: "CS Metrics"
    label: "Amount Overdue Invoices"
    description: "Amount of overdue invoices due on the Reporting Month."
    sql: ${overdue_invoices_amount_};;
    type: sum
    value_format_name: usd_0
  }

  measure: count_total_escalations {
    group_label: "CS Metrics"
    label: "Count Total Escalations"
    description: "Number of total escalations created on the Reporting Timeframe."
    sql: ${total_escalations_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_cumulative_total_escalations_6m_rolling {
    group_label: "CS Metrics"
    label: "Count Cumulative Total Escalations (6M Rolling)"
    description: "Total count of escalations created within 6 months (and including) of the Reporting Timeframe."
    sql: ${cumulative_total_escalations_6m_rolling_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_open_escalations {
    group_label: "CS Metrics"
    label: "Count Open Escalations"
    description: "Number of open escalations created on the Reporting Timeframe."
    sql: ${open_escalations_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_closed_escalations {
    group_label: "CS Metrics"
    label: "Count Closed Escalations"
    description: "Number of closed escalations created on the Reporting Timeframe."
    sql: ${closed_escalations_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: total_time_to_close_escalations {
    group_label: "CS Metrics"
    label: "Total Time To Close Escalations"
    description: "Total amount of time spent (in days) to close the escalations created on the Reporting Timeframe."
    sql: ${total_days_to_close_};;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: perc_closed_escalations {
    group_label: "CS Metrics"
    label: "% Closed Escalations"
    description: "Percentage of closed escalations out of all escalations created on the Reporting Timeframe."
    sql: ${count_closed_escalations} / nullif(${count_total_escalations},0);;
    type: number
    value_format_name: decimal_2
  }

  measure: avg_csm_engagement_framework_score {
    group_label: "CS Metrics"
    label: "AVG Engagement Score"
    description: "Average Engagement Score."
    sql: ${csm_engagement_framework_score_} ;;
    type: average
    value_format_name: decimal_2
  }

  measure: avg_data_score {
    group_label: "CS Metrics"
    label: "AVG Data Score"
    description: "Average Data Score."
    sql: ${data_score_} ;;
    type: average
    value_format_name: decimal_1
  }

  measure: avg_risk_score {
    group_label: "CS Metrics"
    label: "AVG Risk Score"
    description: "Average Risk Score."
    sql: ${risk_score_} ;;
    type: average
    value_format_name: decimal_1
  }

  measure: avg_consolidation_score {
    group_label: "CS Metrics"
    label: "AVG Consolidation Score"
    description: "Average Consolidation Score."
    sql: ${consolidation_score_} ;;
    type: average
    value_format_name: decimal_1
  }

  measure: avg_tech_stack_score {
    group_label: "CS Metrics"
    label: "AVG Tech Stack Score"
    description: "Average Tech Stack Score."
    sql: ${tech_stack_score_} ;;
    type: average
    value_format_name: decimal_1
  }

  measure: avg_time_to_close_escalations {
    group_label: "CS Metrics"
    label: "AVG Time To Close Escalations"
    description: "Average amount of time spent (in days) to close the escalations created on the Reporting Month."
    sql: ${total_time_to_close_escalations} / nullif(${count_closed_escalations},0);;
    type: number
    value_format_name: decimal_1
  }

  measure: avg_csat_score {
    group_label: "CS Metrics"
    label: "AVG CSAT Score"
    description: "Rolling average (12 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to the Reporting Month."
    sql: ${avg_csat_score_} ;;
    type: average
    value_format_name: decimal_0
  }

  measure: avg_csat_score_2m {
    group_label: "CS Metrics"
    label: "AVG CSAT Score 2M"
    description: "Rolling average (12 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to 2 months prior to the Reporting Month."
    sql: ${avg_csat_score_2m_} ;;
    type: average
    value_format_name: decimal_0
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

#}

}
