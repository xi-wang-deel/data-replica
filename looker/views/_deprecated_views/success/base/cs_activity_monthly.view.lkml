view: cs_activity_monthly {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.cs_activity_monthly
    -- if prod -- analytics.customer_success.cs_activity_monthly
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:02/26/24;;
## Updated date:02/26/24;;
## Description:
      # This model is intended to present a record per month | organization | owner (differs across data objects).

      # The goal of this table is to define KPIs for CS monthly tracking, and aggregate different objects together on a single granularity. This include objects like Gainsight, Revenue, Terminations, JIRA, and more. In order to this, we import various activity models and aggregate to the monthly level per organization and given owner.

      # Note:
      # * This model is currently IN DEVELOPMENT
      # * This table will have iterations/addition in the forseeable future, more documentation to come as we progress through development;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      date_month,
      organization_id,
      organization_name,
      sf_owner_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier for a row. Surrogate key from month, organization, and owner combination"
  }

  dimension_group: date {
    group_label: "CS Activity Dates"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: "Month that the activity occurred in. This field is standardized across a number of data objects, meaning different fields are utilized to observed metrics over time. Refer to the metric documentation page for exact mapping. "
  }

  ##################
  #---HELPER DATE DIMENSIONS---#
  ##################

  #{

  dimension: next_month {
    hidden: yes
    group_label: "CS Activity Dates"
    type: date
    sql: ${TABLE}.date + interval '1 month';;
    description: "This field is used to get the following month of the current record. This value can be passed to external Looks for filter values."
  }

  dimension: current_date {
    hidden: yes
    group_label: "CS Activity Dates"
    type: date
    sql: current_date()::date;;
    description: "This field is used to get the value for the current date (today). This value can be passed to external Looks for filter values."
  }

  dimension: last_date_of_month {
    hidden: yes
    group_label: "CS Activity Dates"
    type: date
    sql: last_day(${TABLE}.date, month);;
    description: "This field is used to get the last day of the month of the current record's month. This value can be passed to external Looks for filter values."
  }

  #}


  #-- Orginizations

  dimension: organization_id {
    group_label: "CS Activity FK"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID from the Deel platform"
  }

  dimension: sf_owner_id {
    group_label: "CS Activity FK"
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "SF User ID for the owner of the given activity. This can differ across metrics, please refer to metrics definitions for specific mapping."
  }

  dimension: orgs_assigned_csm {
    group_label: "CS Assignment Dimensions"
    type: number
    sql: ${TABLE}.orgs_assigned_csm ;;
    description: "The number of organizations assigned to a CSM in a given month"
  }

  dimension: orgs_assigned_obm {
    group_label: "CS Assignment Dimensions"
    type: number
    sql: ${TABLE}.orgs_assigned_obm ;;
    description: ""
  }

  dimension: gs_company_id {
    group_label: "CS Assignment Dimensions"
    type: string
    sql: ${TABLE}.gs_company_id ;;
    description: "Gainsight company unique identifier"
  }

  dimension: organization_name {
    group_label: "CS Assignment Dimensions"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
  }

  #-- Success Plans

  dimension: sp_created {
    group_label: "GS SP Dimensions"
    type: number
    sql: ${TABLE}.sp_created ;;
    description: ""
  }

  dimension: sp_open {
    group_label: "GS SP Dimensions"
    type: number
    sql: ${TABLE}.sp_open ;;
    description: ""
  }

  dimension: sp_due {
    group_label: "GS SP Dimensions"
    type: number
    sql: ${TABLE}.sp_due ;;
    description: ""
  }

  dimension: sp_overdue {
    group_label: "GS SP Dimensions"
    type: number
    sql: ${TABLE}.sp_overdue ;;
    description: ""
  }

  dimension: sp_closed {
    group_label: "GS SP Dimensions"
    type: number
    sql: ${TABLE}.sp_closed ;;
    description: ""
  }

  #-- activity timeline

  dimension: act_client_business_reviews {
    group_label: "GS Activity Timeline Dimensions"
    type: number
    sql: ${TABLE}.act_client_business_reviews ;;
    description: "The number of Client Business Reviews held by a CS team member in given month. See hover for link to detailed view."
    link: {
      label: "View Activity Timeline Details"
      url: "https://deel.cloud.looker.com/looks/6241?
        &f[gainsight_activity_timeline.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_activity_timeline.type_name]=Client Business Review
        &f[gainsight_activity_timeline.reporting_category]=Business Review
        &f[gainsight_activity_timeline.activity_date]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: act_meetings {
    group_label: "GS Activity Timeline Dimensions"
    type: number
    sql: ${TABLE}.act_meetings ;;
    description: "The number of Meetings held by a CS team member in given month. See hover for link to detailed view."
    link: {
      label: "View Activity Timeline Details"
      url: "https://deel.cloud.looker.com/looks/6241?
        &f[gainsight_activity_timeline.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_activity_timeline.type_name]=Meeting
        &f[gainsight_activity_timeline.activity_date]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  #-- cta

  dimension: cta_expected {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_expected ;;
    description: ""
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
        &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
        &f[gainsight_call_to_action.closed_date]={{ cs_activity_monthly.date_month._value }}
        &f[gainsight_call_to_action.created_date]= {{ cs_activity_monthly.date_month._value }}, before {{ cs_activity_monthly.date_month._value }}
        &f[gainsight_call_to_action.closed_date]=after {{ cs_activity_monthly.next_month._value }}, NULL
        "
    }
  }

  dimension: cta_created {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_created ;;
    description: ""
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
        &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
        &f[gainsight_call_to_action.created_date]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: cta_open {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_open ;;
    description: ""
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
        &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
        &f[gainsight_call_to_action.created_date]= {{ cs_activity_monthly.date_month._value }}, before {{ cs_activity_monthly.date_month._value }}
        &f[gainsight_call_to_action.closed_date]=after {{ cs_activity_monthly.next_month._value }}, NULL
        "
    }
  }

  dimension: cta_overdue {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_overdue ;;
    description: ""
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
      &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
      &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
      &f[gainsight_call_to_action.created_date]= {{ cs_activity_monthly.date_month._value }}, before {{ cs_activity_monthly.date_month._value }}
      &f[gainsight_call_to_action.due_date]= {{ cs_activity_monthly.date_month._value }}, before {{ cs_activity_monthly.date_month._value }}
      &f[gainsight_call_to_action.due_date]= before {{ cs_activity_monthly.last_date_of_month._value }}
      &f[gainsight_call_to_action.closed_date]=after {{ cs_activity_monthly.next_month._value }}, NULL
      "
    }
  }

  dimension: cta_closed {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_closed ;;
    description: ""
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
      &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
      &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
      &f[gainsight_call_to_action.closed_date]={{ cs_activity_monthly.date_month._value }}
      "
    }
  }

  dimension: cta_due {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_due ;;
    description: "The number of CTAs that are due in the given month"
    link: {
      label: "View Call to Action Details"
      url: "https://deel.cloud.looker.com/looks/6253?
        &f[gainsight_call_to_action.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[gainsight_call_to_action.sf_owner_id]={{ cs_activity_monthly.sf_owner_id._value }}
        &f[gainsight_call_to_action.due_date]= {{ cs_activity_monthly.last_date_of_month._value }}
        "
    }
  }

  dimension: cta_due_closed_non_overdue {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_due_closed_non_overdue ;;
    description: "The number of CTAs that have a due date in the given month and were closed before the due date"
  }

  dimension: cta_due_closed_overdue {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_due_closed_overdue ;;
    description: "The number of CTAs that have a due date in the given month and were closed after the due date"
  }

  dimension: cta_due_open_non_overdue {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_due_open_non_overdue ;;
    description: "The number of CTAs that have a due date in the given month and are open before the due date"
  }

  dimension: cta_due_open_overdue {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_due_open_overdue ;;
    description: "The number of CTAs that have a due date in the given month and are still open after the due date"
  }

  dimension: cta_created_closed_same_month {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_created_closed_same_month ;;
    description: "The number of CTAs was created and closed in the same month"
  }

  dimension: cta_avg_days_to_close {
    group_label: "GS CTA Dimensions"
    type: number
    sql: ${TABLE}.cta_avg_days_to_close ;;
    description: "The average days between creation until closed."
  }

  dimension: csat_submitted_total {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.csat_submitted_total ;;
    description: ""
  }

  #-- csat

  dimension: csat_submitted_obm {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.csat_submitted_obm ;;
    description: ""
  }

  dimension: csat_submitted_csm {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.csat_submitted_csm ;;
    description: "The total number of CSM CSAT survey submissions in a given month. See hover for link to detailed view."
    link: {
      label: "View CSM CSAT Details"
      url: "https://deel.cloud.looker.com/looks/6252?
        &f[csat_typeform.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[csat_typeform.endpoint]=dMKUxHlw
        &f[csat_typeform.submitted_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: csat_rate_csm {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.csat_rate_csm ;;
    description: "The sum of all ratings for CSM CSAT survey submissions in a given month. See hover for link to detailed view."
    link: {
      label: "View CSM CSAT Details"
      url: "https://deel.cloud.looker.com/looks/6252?
        &f[csat_typeform.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[csat_typeform.endpoint]=dMKUxHlw
        &f[csat_typeform.submitted_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  #-- contract active

  dimension: contracts_active_total {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_total ;;
    description: "The sum of all contracts that are active in a given month"
  }

  dimension: contracts_active_eor {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_eor ;;
    description: "The sum of all eor contracts that are active in a given month"
  }

  dimension: contracts_active_ic {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_ic ;;
    description: "The sum of all ic contracts that are active in a given month"
  }

  dimension: contracts_active_shielded {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_shielded ;;
    description: "The sum of all shielded ic-contracts that are active in a given month"
  }

  dimension: has_active_gp_contracts {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}.has_active_gp_contracts ;;
    description: "This column indicates whether a organization has active GP contracts in a given month"
  }

  dimension: has_active_hris_contracts {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}.has_active_hris_contracts ;;
    description: "This column indicates whether a organization has active HRIS contracts in a given month"
  }

  #-- contract active

  dimension: terminations_eor {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_eor ;;
    description: "The sum of all eor contracts that are terminated in a given month"
  }

  dimension: terminations_eor_addressable {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_eor_addressable ;;
    description: "The sum of all eor contracts that are terminated with addressable reasons in a given month"
  }

  dimension: terminations_ic {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_ic ;;
    description: "The sum of all ic contracts that are terminated in a given month"
  }

  dimension: terminations_ic_addressable {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_ic_addressable ;;
    description: "The sum of all ic contracts that are terminated with addressable reasons in a given month"
  }

  dimension: terminations_shielded {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_shielded ;;
    description: "The sum of all shielded ic-contracts that are terminated in a given month"
  }

  dimension: terminations_shielded_addressable {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_shielded_addressable ;;
    description: "The sum of all shielded ic-contracts that are terminated with addressable reasons in a given month"
  }

  dimension: terminations_total_addressable {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_total_addressable ;;
    description: "The sum of all contracts that are terminated with addressable reasons in a given month"
  }

  dimension: terminations_total {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_total ;;
    description: "The total number of terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment. See hover for detailed view."
    link: {
      label: "View Termination Details"
      url: "https://deel.cloud.looker.com/looks/6240?
      &f[fact_contracts.organization_id]={{ cs_activity_monthly.organization_id._value }}
      &f[fact_contracts.is_contract_terminated]=Yes
      &f[fact_contracts.completed_at_month]={{ cs_activity_monthly.date_month._value }}
      "
    }
  }

  #-- jira

  dimension: jira_cs_esc_total {
    group_label: "JIRA Dimensions"
    type: number
    sql: ${TABLE}.jira_cs_esc_total ;;
    description: ""
    link: {
      label: "View JIRA Details"
      url: "https://deel.cloud.looker.com/looks/6265?
        &f[fact_jira_issues.opsf_org_id]={{ cs_activity_monthly.organization_id._value }}
        &f[fact_jira_issues.issue_project_key]=POST
        &f[fact_jira_issues.issue_type]=Client Escalation, Scale Client Escalations
        &f[fact_jira_issues.created_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: jira_cs_esc_high {
    group_label: "JIRA Dimensions"
    type: number
    sql: ${TABLE}.jira_cs_esc_high ;;
    description: ""
    link: {
      label: "View JIRA Details"
      url: "https://deel.cloud.looker.com/looks/6265?
        &f[fact_jira_issues.opsf_org_id]={{ cs_activity_monthly.organization_id._value }}
        &f[fact_jira_issues.issue_project_key]=POST
        &f[fact_jira_issues.opsf_churn_risk_score]=High
        &f[fact_jira_issues.issue_type]=Client Escalation, Scale Client Escalations
        &f[fact_jira_issues.created_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: jira_cs_esc_med {
    group_label: "JIRA Dimensions"
    type: number
    sql: ${TABLE}.jira_cs_esc_med ;;
    description: ""
    link: {
      label: "View JIRA Details"
      url: "https://deel.cloud.looker.com/looks/6265?
        &f[fact_jira_issues.opsf_org_id]={{ cs_activity_monthly.organization_id._value }}
        &f[fact_jira_issues.issue_project_key]=POST
        &f[fact_jira_issues.opsf_churn_risk_score]=Medium
        &f[fact_jira_issues.issue_type]=Client Escalation, Scale Client Escalations
        &f[fact_jira_issues.created_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: jira_cs_esc_low {
    group_label: "JIRA Dimensions"
    type: number
    sql: ${TABLE}.jira_cs_esc_low ;;
    description: ""
    link: {
      label: "View JIRA Details"
      url: "https://deel.cloud.looker.com/looks/6265?
        &f[fact_jira_issues.opsf_org_id]={{ cs_activity_monthly.organization_id._value }}
        &f[fact_jira_issues.issue_project_key]=POST
        &f[fact_jira_issues.opsf_churn_risk_score]=Low
        &f[fact_jira_issues.issue_type]=Client Escalation, Scale Client Escalations
        &f[fact_jira_issues.created_at_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: jira_cs_esc_avg_days_to_resolution {
    group_label: "JIRA Dimensions"
    type: number
    sql: ${TABLE}.jira_cs_esc_avg_days_to_resolution ;;
    description: "The average days between creation until resolved."
  }

  #-- revenue & retention

  dimension: mrr_expected {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_expected ;;
    description: ""
    link: {
      label: "View Retention Details"
      url: "https://deel.cloud.looker.com/looks/6244?
        &f[churn_and_retention.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[churn_and_retention.analysed_month_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: mrr_growth {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_growth ;;
    description: "The sum of MRR Upsell (Saas Revenue mapped to contracts) during the month that the CSM was assigned to the account. MRR Upsell represents all SaaS revenue that contracts generate due to an organization bringing on new contract-revenue AFTER their first month of revenue. This is only reported for CSM assignments. See hover for detailed view."    link: {
      label: "View Retention Details"
      url: "https://deel.cloud.looker.com/looks/6244?
        &f[churn_and_retention.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[churn_and_retention.analysed_month_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: mrr_contraction {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_contraction ;;
    description: "The sum of MRR was lost due to cancellations or contractions (Saas Revenue mapped to contracts) during the month that the CSM was assigned to the account. This is only reported for CSM assignments. See hover for detailed view."
    link: {
      label: "View Retention Details"
      url: "https://deel.cloud.looker.com/looks/6244?
        &f[churn_and_retention.organization_id]={{ cs_activity_monthly.organization_id._value }}
        &f[churn_and_retention.analysed_month_month]={{ cs_activity_monthly.date_month._value }}
        "
    }
  }

  dimension: arr_in_usd {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.arr_in_usd ;;
    description: ""
  }

  dimension: mrr_upsell {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_upsell ;;
    description: ""
  }

  dimension: mrr_price_up {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_price_up ;;
    description: ""
  }

  dimension: mrr_price_down {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_price_down ;;
    description: ""
  }

  dimension: mrr_flat {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_flat ;;
    description: ""
  }

  dimension: mrr_at_risk {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_at_risk ;;
    description: ""
  }

  dimension: mrr_no_payment {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_no_payment ;;
    description: ""
  }

  dimension: mrr_realized {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_realized ;;
    description: ""
  }

  dimension: mrr_churned {
    group_label: "Revenue & Retention Dimensions"
    type: number
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}.mrr_churned ;;
    description: ""
  }

  dimension: orgs_churned {
    group_label: "Logo & Retention Dimensions"
    type: number
    sql: ${TABLE}.orgs_churned ;;
    description: "The count of logos was lost due to cancellations during the month that the CSM was assigned to the account. This is only reported for CSM assignments. See hover for detailed view."
    link: {
      label: "View Retention Details"
      url: "https://deel.cloud.looker.com/looks/6244?
      &f[churn_and_retention.organization_id]={{ cs_activity_monthly.organization_id._value }}
      &f[churn_and_retention.analysed_month_month]={{ cs_activity_monthly.date_month._value }}
      "
    }
  }

  dimension: orgs_expected {
    group_label: "Logo & Retention Dimensions"
    type: number
    sql: ${TABLE}.orgs_expected ;;
    description: ""
  }

  dimension: orgs_retained {
    group_label: "Logo & Retention Dimensions"
    type: number
    sql: ${TABLE}.orgs_retained ;;
    description: ""
  }

  #-- golden deel
  dimension: is_golden_organization {
    group_label: "Golden Deel Dimensions"
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Flag (T/F) indicating if an organization is Golden organization. Golden organization has at least 10 points collected from features, products and integratios"
  }

  dimension: total_points {
    group_label: "Golden Deel Dimensions"
    type: number
    sql: ${TABLE}.total_points ;;
    description: "Part of CSM scoring system - sum of feature, product and integration points"
  }


#}

}
