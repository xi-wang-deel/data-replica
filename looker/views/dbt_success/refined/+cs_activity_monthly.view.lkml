include: "/looker/views/dbt_success/base/cs_activity_monthly.view.lkml"

view: +cs_activity_monthly {


##################
#----MEASURES----#
##################
#{

  dimension: gainsight_profile {
    hidden: yes
    sql: ${TABLE}.gs_company_id ;;
    link: {
      label: "Bring me to Gainsight"
      url: "https://deel.eu.gainsightcloud.com/v1/ui/customersuccess360?cid={{ value }}"
    }
  }


##################
#----MEASURES----#
##################

#--CS Assignment Measures

  measure: sum_orgs_assigned_csm {
    group_label: "CS Assignment Measures"
    type: sum
    filters: [orgs_assigned_csm: ">0"]
    sql: ${orgs_assigned_csm} ;;
    description: "Sum of the number of organizations assigned to a CSM during a month."
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_orgs_assigned_obm {
    group_label: "CS Assignment Measures"
    type: sum
    sql: ${TABLE}.orgs_assigned_obm ;;
    description: ""
  }

#--GS SP Measures

  measure: sum_sp_created {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_created ;;
    description: ""
  }

  measure: sum_sp_expected {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_expected ;;
    description: ""
  }

  measure: sum_sp_open {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_open ;;
    description: ""
  }

  measure: sum_sp_due {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_due ;;
    description: ""
  }

  measure: sum_sp_overdue {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_overdue ;;
    description: ""
  }

  measure: sum_sp_closed {
    group_label: "GS SP Measures"
    type: sum
    sql: ${TABLE}.sp_closed ;;
    description: ""
  }

#--GS Activity Timeline Measures

  measure: sum_act_client_business_reviews {
    group_label: "GS Activity Timeline Measures"
    type: sum
    filters: [act_client_business_reviews: ">0"]
    sql: ${TABLE}.act_client_business_reviews ;;
    description: "The number of Client Business Reviews held by a CS team member"
    drill_fields: [detail*, act_client_business_reviews]
  }

  measure: sum_act_meetings {
    group_label: "GS Activity Timeline Measures"
    type: sum
    filters: [act_meetings: ">0"]
    sql: ${act_meetings} ;;
    description: "The number of Meeting activites held by a CS team member"
    drill_fields: [detail*, act_meetings]
  }

  measure: sum_cta_created {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_created: ">0"]
    sql: ${TABLE}.cta_created ;;
    description: "The number of CTAs that are created"
    drill_fields: [detail*, cta_expected, cta_created, cta_open, cta_due, cta_overdue, cta_closed, cta_created_closed_same_month]
  }

#--GS CTA Measures

  measure: sum_cta_expected {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_expected: ">0"]
    sql: ${TABLE}.cta_expected ;;
    description: "The number of CTAs that are created in a given month, plus the number of CTAs that were open and carried over from the previous month. This acts as a total for a monthly funnel of CTA activity."
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_open {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_open: ">0"]
    sql: ${TABLE}.cta_open ;;
    description: "The number of CTAs that were open at the end of the month or in the current day of the current month"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_overdue {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_overdue: ">0"]
    sql: ${TABLE}.cta_overdue ;;
    description: "The number of CTAs that were overdue at the end of the month or in the current day of the current month"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_closed {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_closed: ">0"]
    sql: ${TABLE}.cta_closed ;;
    description: "The number of CTAs that are closed"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_due {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_due: ">0"]
    sql: ${TABLE}.cta_due ;;
    description: "The number of CTAs that are due in the given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_due_closed_non_overdue {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_due_closed_non_overdue: ">0"]
    sql: ${TABLE}.cta_due_closed_non_overdue ;;
    description: "The number of CTAs that have a due date in the given month and were closed before the due date"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile, avg_cta_days_to_close]
  }

  measure: sum_cta_due_closed_overdue {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_due_closed_overdue: ">0"]
    sql: ${TABLE}.cta_due_closed_overdue ;;
    description: "The number of CTAs that have a due date in the given month and were closed after the due date"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile, avg_cta_days_to_close]
  }

  measure: sum_cta_due_open_non_overdue {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_due_open_non_overdue: ">0"]
    sql: ${TABLE}.cta_due_open_non_overdue ;;
    description: "The number of CTAs that have a due date in the given month and are open before the due date"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: sum_cta_due_open_overdue {
    group_label: "GS CTA Measures"
    type: sum
    filters: [cta_due_open_overdue: ">0"]
    sql: ${TABLE}.cta_due_open_overdue ;;
    description: "The number of CTAs that have a due date in the given month and are still open after the due date"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: avg_cta_days_to_close {
    group_label: "GS CTA Measures"
    type: average
    value_format: "0.0"
    sql: ${TABLE}.cta_avg_days_to_close ;;
    description: "The average days between creation until closed."
  }

  measure: sum_cta_created_closed_same_month {
    group_label: "GS CTA Measures"
    type: sum
    sql: ${TABLE}.cta_created_closed_same_month ;;
    description: "The number of CTAs that are created and closed in the same month"
    drill_fields: [detail*, dim_salesforce_user.user_name, gainsight_profile]
  }

  measure: pct_cta_close_rate {
    group_label: "GS CTA Measures"
    type: number
    value_format_name: percent_0
    sql:${sum_cta_created_closed_same_month} / nullif(${sum_cta_created},0) ;;
    description: "numbers of CTAs closed (and created in the same month) divided by numbers of CTA created"
  }

#--CSAT Measures

  measure: sum_csat_submitted_total {
    group_label: "CSAT Measures"
    type: sum
    filters: [csat_submitted_total: ">0"]
    sql: ${TABLE}.csat_submitted_total ;;
    description: "The total number of CSAT survey submission"
    drill_fields: [detail*, dim_salesforce_user.user_name, csat_submitted_csm, csat_submitted_obm, csat_submitted_total]
  }

  measure: sum_csat_submitted_obm {
    group_label: "CSAT Measures"
    type: sum
    sql: ${TABLE}.csat_submitted_obm ;;
    description: "The total number of OBM CSAT survey submissions"
  }

  measure: sum_csat_submitted_csm {
    group_label: "CSAT Measures"
    type: sum
    filters: [csat_submitted_csm: ">0"]
    sql: ${TABLE}.csat_submitted_csm ;;
    description: "The total number of CSM CSAT survey submissions"
    drill_fields: [detail*, dim_salesforce_user.user_name, csat_submitted_csm, csat_rate_csm, avg_csat_rate_csm]
  }

  measure: sum_csat_rate_csm {
    group_label: "CSAT Measures"
    type: sum
    filters: [csat_submitted_csm: ">0"]
    sql: ${TABLE}.csat_rate_csm ;;
    description: "The sum of all CSM ratings on CSM CSAT submissions"
    drill_fields: [detail*, dim_salesforce_user.user_name, csat_submitted_csm, csat_rate_csm, avg_csat_rate_csm]
  }

  measure: sum_csat_rate_obm {
    group_label: "CSAT Measures"
    type: sum
    sql: ${TABLE}.csat_rate_obm ;;
    description: "The sum of all OBM ratings on OBM CSAT submissions"
  }

  measure: avg_csat_rate_csm {
    group_label: "CSAT Measures"
    type: number
    value_format: "0.00"
    sql: ${sum_csat_rate_csm} / nullif(${sum_csat_submitted_csm},0) ;;
    description: "The average rating for CSM across CSM CSAT surveys submitted. We utilize the CSM assigned to the survey submission."
    drill_fields: [detail*, dim_salesforce_user.user_name, csat_submitted_csm, csat_rate_csm, avg_csat_rate_csm]
  }

  measure: avg_csat_rate_obm {
    group_label: "CSAT Measures"
    type: number
    value_format: "0.00"
    sql: ${sum_csat_rate_obm} / nullif(${sum_csat_submitted_obm},0) ;;
    description: "The average rating for OBM across CSM OBM surveys submitted. We utilize the OBM assigned to the survey submission."
  }

#--JIRA Measures

  measure: sum_jira_cs_esc_total {
    group_label: "JIRA Measures"
    type: sum
    filters: [jira_cs_esc_total: ">0"]
    sql: ${TABLE}.jira_cs_esc_total ;;
    description: "The total number of JIRA escalations created in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, jira_cs_esc_total, jira_cs_esc_high, jira_cs_esc_med, jira_cs_esc_low, avg_jira_cs_esc_days_to_resolution]
  }

  measure: sum_jira_cs_esc_high {
    group_label: "JIRA Measures"
    type: sum
    filters: [jira_cs_esc_high: ">0"]
    sql: ${TABLE}.jira_cs_esc_high ;;
    description: "The number of High Churn Risk JIRA escalations created in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, jira_cs_esc_high, avg_jira_cs_esc_days_to_resolution]
  }

  measure: sum_jira_cs_esc_med {
    group_label: "JIRA Measures"
    type: sum
    filters: [jira_cs_esc_med: ">0"]
    sql: ${TABLE}.jira_cs_esc_med ;;
    description: "The number of Medium Churn Risk JIRA escalations created"
    drill_fields: [detail*, dim_salesforce_user.user_name, jira_cs_esc_med, avg_jira_cs_esc_days_to_resolution]
  }

  measure: sum_jira_cs_esc_low {
    group_label: "JIRA Measures"
    type: sum
    filters: [jira_cs_esc_low: ">0"]
    sql: ${TABLE}.jira_cs_esc_low ;;
    description: "The number of Low Churn Risk JIRA escalations created"
    drill_fields: [detail*, dim_salesforce_user.user_name, jira_cs_esc_low, avg_jira_cs_esc_days_to_resolution]
  }

  measure: count_org_jira_cs_esc_high {
    group_label: "JIRA Measures"
    type: count_distinct
    filters: [jira_cs_esc_high: ">0"]
    sql: ${organization_id} ;;
    description: "The number of organization that has High Churn Risk JIRA escalations created in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, avg_jira_cs_esc_days_to_resolution]
  }

  measure: avg_jira_cs_esc_days_to_resolution {
    group_label: "JIRA Measures"
    type: average
    value_format: "0.0"
    sql: ${TABLE}.jira_cs_esc_avg_days_to_resolution ;;
    description: "The average days from creation until resolved"
  }

#--Contract Measures

  measure: sum_contracts_active_total {
    group_label: "Contract Measures"
    type: sum
    filters: [contracts_active_total: ">0"]
    sql: ${TABLE}.contracts_active_total ;;
    description: "The sum of all contracts that are active in a given month"
  }

  measure: sum_contracts_active_eor {
    group_label: "Contract Measures"
    type: sum
    filters: [contracts_active_eor: ">0"]
    sql: ${TABLE}.contracts_active_eor ;;
    description: "The sum of all eor contracts that are active in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_contracts_active_total, sum_contracts_active_eor, sum_contracts_active_ic, sum_contracts_active_shielded, gainsight_profile]
  }

  measure: sum_contracts_active_ic {
    group_label: "Contract Measures"
    type: sum
    filters: [contracts_active_ic: ">0"]
    sql: ${TABLE}.contracts_active_ic ;;
    description: "The sum of all ic contracts that are active in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_contracts_active_total, sum_contracts_active_eor, sum_contracts_active_ic, sum_contracts_active_shielded, gainsight_profile]
  }

  measure: sum_contracts_active_shielded {
    group_label: "Contract Measures"
    type: sum
    filters: [contracts_active_shielded: ">0"]
    sql: ${TABLE}.contracts_active_shielded ;;
    description: "The sum of all shielded ic-contracts that are active in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_contracts_active_total, sum_contracts_active_eor, sum_contracts_active_ic, sum_contracts_active_shielded, gainsight_profile]
  }

  measure: count_org_active_gp_contracts {
    group_label: "Contract Measures"
    type: count_distinct
    filters: [has_active_gp_contracts: "yes"]
    sql: ${TABLE}.organization_id ;;
    description: "The number of organization that has active gp contract in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, count_org_active_gp_contracts, gainsight_profile]
  }

  measure: count_org_active_hris_contracts {
    group_label: "Contract Measures"
    type: count_distinct
    filters: [has_active_hris_contracts: "yes"]
    sql: ${TABLE}.organization_id ;;
    description: "The number of organization that has active hris contract in a given month"
    drill_fields: [detail*, dim_salesforce_user.user_name, has_active_hris_contracts, gainsight_profile]
  }

#--Termination Measures

  measure: sum_terminations_total {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_total: ">0"]
    sql: ${TABLE}.terminations_total ;;
    description: "The total number of terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_eor, sum_terminations_ic, sum_terminations_shielded, sum_terminations_total, gainsight_profile]
  }

  measure: sum_terminations_eor {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_eor: ">0"]
    sql: ${TABLE}.terminations_eor ;;
    description: "The total number of EOR terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_eor, sum_terminations_eor_addressable, gainsight_profile]
  }

  measure: sum_terminations_eor_addressable {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_eor_addressable: ">0"]
    sql: ${TABLE}.terminations_eor_addressable ;;
    description: "The total number of EOR terminations that have addressable reason. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_eor_addressable, gainsight_profile]
  }

  measure: sum_terminations_ic {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_ic: ">0"]
    sql: ${TABLE}.terminations_ic ;;
    description: "The total number of IC terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_ic, sum_terminations_ic_addressable, gainsight_profile]
  }

  measure: sum_terminations_ic_addressable {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_eor_addressable: ">0"]
    sql: ${TABLE}.terminations_eor_addressable ;;
    description: "The total number of IC terminations that have addressable reason. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_ic_addressable, gainsight_profile]
  }

  measure: sum_terminations_shielded {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_shielded: ">0"]
    sql: ${TABLE}.terminations_shielded ;;
    description: "The total number of shielded IC terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_shielded, sum_terminations_shielded_addressable, gainsight_profile]
  }

  measure: sum_terminations_shielded_addressable {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_shielded_addressable: ">0"]
    sql: ${TABLE}.terminations_shielded_addressable ;;
    description: "The total number of shielded IC terminations that have addressable reason. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_shielded_addressable, gainsight_profile]
  }

  measure: sum_terminations_total_addressable {
    group_label: "Termination Measures"
    type: sum
    filters: [terminations_total_addressable: ">0"]
    sql: ${TABLE}.terminations_total_addressable ;;
    description: "The number of addressable terminations completed. We present termination data on the day of the contract completion. This only accounts for IC and EOR at the moment."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_total_addressable, gainsight_profile]
  }

  measure: pct_terminations_addressable_total {
    group_label: "Termination Measures"
    type: number
    value_format_name: percent_0
    sql: ${sum_terminations_total_addressable} / nullif(${sum_terminations_total},0) ;;
    description: "Out of all terminations, the percentage of terminations that have addressable reason"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_terminations_total, sum_terminations_total_addressable, pct_terminations_addressable_total]
  }

#--Retention Measures

  measure: drill_fields_company {
    hidden: yes
    group_label: "Retention Measures"
    type: sum
    sql: 0;;
    description: "drill fields on the company level"
    drill_fields: [date_month, organization_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_growth_and_contraction, gainsight_profile]
  }

  measure: drill_fields_csm {
    hidden: yes
    group_label: "Retention Measures"
    type: sum
    sql: 0;;
    description: "drill fields on the csm level"
    drill_fields: [date_month, dim_salesforce_user.user_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_growth_and_contraction]
  }


  measure: sum_mrr_expected {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_expected: ">0"]
    sql: ${TABLE}.mrr_expected ;;
    description: "The sum of expected SaaS revenue for an organization in a given month"
  }

  measure: sum_mrr_growth {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_growth: ">0"]
    sql: ${TABLE}.mrr_growth ;;
    description: "The sum of MRR Upsell (Saas Revenue mapped to contracts) during the month that the CSM was assigned to the account. MRR Upsell represents all SaaS revenue that contracts generate due to an organization bringing on new contract-revenue AFTER their first month of revenue. This is only reported for CSM assignments."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_churned, sum_mrr_growth_and_contraction, gainsight_profile]
  }

  measure: sum_mrr_contraction {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_contraction: ">0"]
    sql: ${TABLE}.mrr_contraction ;;
    description: "The sum of MRR No Payment (Saas Revenue mapped to contracts) during the month that the CSM was assigned to the account. MRR No Payment represents all SaaS revenue that contracts loss due to 2-months of not generating revenue. This is only reported for CSM assignments."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_churned, sum_mrr_growth_and_contraction, gainsight_profile]
  }

  measure: neg_sum_mrr_contraction {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_contraction: ">0"]
    sql: ${TABLE}.mrr_contraction*-1 ;;
    description: "Measure to reflect sum_mrr_contraction converting positive values to negative."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_churned, sum_mrr_growth_and_contraction, gainsight_profile]
  }

  measure: sum_mrr_growth_and_contraction{
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_contraction - ${TABLE}.mrr_contraction ;;
    description: "Measure to reflect the sum of both sum_mrr_contraction and sum_mrr_growth"
    link: {
      label: "MRR growth by logo"
      url: "{{drill_fields_company._link}}"
    }
    link: {
      label: "MRR growth by csm"
      url: "{{drill_fields_csm._link}}"
    }
  }

  measure: sum_mrr_churned {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_churned: ">0"]
    sql: ${TABLE}.mrr_churned ;;
    description: "The sum of MRR was lost due to cancellations (Saas Revenue mapped to contracts) during the month that the CSM was assigned to the account. This is only reported for CSM assignments."
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_mrr_growth, sum_mrr_contraction, sum_mrr_churned, sum_mrr_growth_and_contraction, gainsight_profile]
  }

  measure: sum_mrr_expected {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [mrr_expected: ">0"]
    sql: ${TABLE}.mrr_expected ;;
    description: "The sum of expected SaaS revenue for an organization in a given month"
  }

  measure: sum_mrr_retained {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_retained ;;
    description: ""
  }

  measure: sum_mrr_upsell {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_upsell ;;
    description: ""
  }

  measure: sum_mrr_price_up {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_price_up ;;
    description: ""
  }

  measure: sum_mrr_price_down {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_price_down ;;
    description: ""
  }

  measure: sum_mrr_flat {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_flat ;;
    description: ""
  }

  measure: sum_mrr_at_risk {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_at_risk ;;
    description: ""
  }

  measure: sum_mrr_no_payment {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_no_payment ;;
    description: ""
  }

  measure: sum_mrr_realized {
    group_label: "Retention Measures"
    hidden: yes
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_realized ;;
    description: ""
  }

  measure: net_revenue_retention {
    group_label: "Retention Measures"
    type: number
    value_format_name: percent_1
    sql:
    (${sum_mrr_expected} + ${sum_mrr_upsell} + ${sum_mrr_price_up} - ${sum_mrr_price_down} + ${sum_mrr_flat} - ${sum_mrr_no_payment} - ${sum_mrr_at_risk})
    / nullif(${sum_mrr_expected},0);;
    description: ""
  }

  measure: sum_arr_in_usd {
    group_label: "Retention Measures"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.arr_in_usd ;;
    description: ""
  }

  measure: sum_orgs_churned {
    group_label: "Retention Measures"
    type: sum
    sql: ${TABLE}.orgs_churned ;;
    description: "The count of logos was lost due to cancellations during the month that the CSM was assigned to the account. This is only reported for CSM assignments."
  }

  measure: sum_orgs_expected {
    group_label: "Retention Measures"
    type: sum
    sql: ${TABLE}.orgs_expected ;;
    description: ""
  }

  measure: sum_orgs_retained {
    group_label: "Retention Measures"
    type: sum
    sql: ${TABLE}.orgs_retained ;;
    description: ""
  }

  measure: pct_logo_churn_rate {
    group_label: "Retention Measures"
    type: number
    value_format_name: percent_0
    sql:${sum_orgs_churned} / nullif(${sum_orgs_expected},0) ;;
    description: ""
  }

#--Golden Deel Measures

  measure: count_golden_organization {
    group_label: "Golden Deel Measures"
    type: count_distinct
    filters: [is_golden_organization: "yes"]
    sql:${organization_id};;
    description: "The count of orgs that has golden status according to Golden Deel framework"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_golden_deel_total_points, gainsight_profile]
  }

  measure: pct_golden_organization {
    group_label: "Golden Deel Measures"
    type: number
    value_format_name: percent_0
    sql:${count_golden_organization} / nullif(${sum_orgs_assigned_csm},0) ;;
    description: "Out of all orgs that were assigned to CSMs, the pct of orgs that has golden status according to Golden Deel framework"
    drill_fields: [detail*, dim_salesforce_user.user_name, count_golden_organization, sum_orgs_assigned_csm, gainsight_profile]
  }

  measure: sum_golden_deel_total_points {
    group_label: "Golden Deel Measures"
    type: sum
    sql: ${TABLE}.total_points ;;
    description: "Part of CSM scoring system - sum of feature, product and integration points"
    drill_fields: [detail*, dim_salesforce_user.user_name, sum_golden_deel_total_points, gainsight_profile]
  }

#}

}
