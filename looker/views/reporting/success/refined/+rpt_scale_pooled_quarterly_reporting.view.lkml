include: "../base/rpt_scale_pooled_quarterly_reporting.view.lkml"

view: +rpt_scale_pooled_quarterly_reporting {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

  set: drill_set_1 {
    fields: [
      rpt_scale_pooled_quarterly_reporting.reporting_quarter,
      rpt_scale_pooled_quarterly_reporting.organization_id,
      dim_organization.company_name,
      rpt_scale_pooled_quarterly_reporting.csm_name,
      rpt_scale_pooled_quarterly_reporting.csm_manager_name,
      rpt_scale_pooled_quarterly_reporting.base_csm_client_segment,
      rpt_scale_pooled_quarterly_reporting.base_arr_usd,
      rpt_scale_pooled_quarterly_reporting.csm_client_segment,
      rpt_scale_pooled_quarterly_reporting.arr_usd,
      rpt_scale_pooled_quarterly_reporting.count_csqls_generated,
      rpt_scale_pooled_quarterly_reporting.scale_movement,
      rpt_scale_pooled_quarterly_reporting.scale_movement_simplified,
      rpt_scale_pooled_quarterly_reporting.is_churned,
      rpt_scale_pooled_quarterly_reporting.churn_main_reason_current,
      rpt_scale_pooled_quarterly_reporting.count_emails_sent_in_quarter_rolling,
      rpt_scale_pooled_quarterly_reporting.count_emails_opened_in_quarter_rolling,
      rpt_scale_pooled_quarterly_reporting.count_emails_clicked_in_quarter_rolling,
      rpt_scale_pooled_quarterly_reporting.count_norah_tickets_in_quarter_rolling,
      rpt_scale_pooled_quarterly_reporting.count_ai_conversations_in_quarter_rolling,
      rpt_scale_pooled_quarterly_reporting.count_emails_sent_3m_rolling,
      rpt_scale_pooled_quarterly_reporting.count_emails_opened_3m_rolling,
      rpt_scale_pooled_quarterly_reporting.count_emails_clicked_3m_rolling,
      rpt_scale_pooled_quarterly_reporting.count_norah_tickets_3m_rolling,
      rpt_scale_pooled_quarterly_reporting.count_ai_conversations_3m_rolling
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#----MEASURES----#
##################

#{

  ###---GENERAL---###
  measure: count_organizations {
    group_label: "General Metrics"
    label: "Count Organizations"
    description: "Count of unique organizations."
    sql: ${organization_id} ;;
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  ###---SCALE CS---###
  measure: count_organizations_graduated {
    group_label: "Scale CS Metrics"
    label: "Count Organizations Graduated"
    description: "Count of unique graduated organizations."
    sql: ${organization_id} ;;
    filters: [has_graduated: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_graduated {
    group_label: "Scale CS Metrics"
    label: "% Organizations Graduated"
    description: "% of graduated organizations."
    sql: ${count_organizations_graduated} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_autopay_enabled {
    group_label: "Scale CS Metrics"
    label: "Count Organizations AutoPay"
    description: "Count of unique organizations with AutoPay enabled."
    sql: ${organization_id} ;;
    filters: [dim_organization.is_autopay_enabled: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_autopay_enabled {
    group_label: "Scale CS Metrics"
    label: "% Organizations AutoPay"
    description: "% of organizations with AutoPay enabled."
    sql: ${count_organizations_autopay_enabled} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: count_csqls_generated {
    group_label: "Scale CS Metrics"
    label: "Count CSQLs Generated"
    description: "Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Month."
    sql: ${count_csqls_generated_} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: count_csqls_generated_in_quarter {
    group_label: "Scale CS Metrics"
    label: "Count CSQLs Generated in Quarter"
    description: "Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Quarter."
    sql: ${count_csqls_generated_in_quarter_} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_with_digital_engagement_in_quarter_rolling {
    group_label: "Scale CS Metrics"
    label: "Count Organizations W/ Digital Engagement In Quarter (Rolling)"
    description: "Count of unique organizations with Digital Engagement in the Reporting Quarter."
    sql: ${organization_id} ;;
    filters: [has_digital_engagement_in_quarter_rolling: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_with_digital_engagement_in_quarter_rolling {
    group_label: "Scale CS Metrics"
    label: "% Organizations W/ Digital Engagement In Quarter (Rolling)"
    description: "% of organizations with Digital Engagement in the Reporting Quarter."
    sql: ${count_organizations_with_digital_engagement_in_quarter_rolling} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_with_digital_engagement_3m_rolling {
    group_label: "Scale CS Metrics"
    label: "Count Organizations W/ Digital Engagement (3M Rolling)"
    description: "Rolling count of unique organizations with Digital Engagement over the last 3 months."
    sql: ${organization_id} ;;
    filters: [has_digital_engagement_3m_rolling: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_with_digital_engagement_3m_rolling {
    group_label: "Scale CS Metrics"
    label: "% Organizations W/ Digital Engagement (3M Rolling)"
    description: "% of organizations with Digital Engagement in the Reporting Quarter."
    sql: ${count_organizations_with_digital_engagement_3m_rolling} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  ###---REVENUE---###
  measure: base_arr_usd {
    group_label: "Revenue Metrics"
    label: "Base ARR USD"
    description: "Sum of ARR at Locking Month."
    sql: ${base_arr_usd_} ;;
    type: sum
    value_format_name: usd_0
    drill_fields: [drill_set_1*]
  }

  measure: arr_usd {
    group_label: "Revenue Metrics"
    label: "ARR USD"
    description: "Sum of ARR at Reporting Month."
    sql: ${arr_usd_} ;;
    type: sum
    value_format_name: usd_0
    drill_fields: [drill_set_1*]
  }

  measure: snrr {
    group_label: "Revenue Metrics"
    label: "Scale NRR"
    description: "Ratio between ARR at Reporting Month and ARR at Locking Month."
    sql: ${arr_usd} / nullif(${base_arr_usd}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: base_arr_usd_excluding_churn_after_contracting_in {
    group_label: "Revenue Metrics"
    label: "Base ARR USD (exc. Churned after contracting-in)"
    description: "Sum of ARR at Locking Month, excluding organizations whose Scale Movement in the Reporting Month is '1. Churned (after contracting-in)'."
    sql: sum(case when ${scale_movement} <> '1. Churned (after contracting-in)' then ${base_arr_usd_} end);;
    type: number
    value_format_name: usd_0
    drill_fields: [drill_set_1*]
  }
  measure: arr_usd_excluding_churn_after_contracting_in {
    group_label: "Revenue Metrics"
    label: "ARR USD (exc. Churned after contracting-in)"
    description: "Sum of ARR at Reporting Month, excluding organizations whose Scale Movement in the Reporting Month is '1. Churned (after contracting-in)'."
    sql: sum(case when ${scale_movement} <> '1. Churned (after contracting-in)' then ${arr_usd_} end);;
    type: number
    value_format_name: usd_0
    drill_fields: [drill_set_1*]
  }
  measure: snrr_excluding_churn_after_contracting_in {
    group_label: "Revenue Metrics"
    label: "Scale NRR (exc. Churned after contracting-in)"
    description: "Ratio between ARR at Reporting Month and ARR at Locking Month, excluding organizations whose Scale Movement in the Reporting Month is '1. Churned (after contracting-in)'."
    sql: ${arr_usd_excluding_churn_after_contracting_in} / nullif(${base_arr_usd_excluding_churn_after_contracting_in}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  ###---RETENTION---###
  measure: count_organizations_churned {
    group_label: "Retention Metrics"
    label: "Count Organizations Churned"
    description: "Count of unique churned organizations."
    sql: ${organization_id} ;;
    filters: [is_churned: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_churned {
    group_label: "Retention Metrics"
    label: "% Organizations Churned"
    description: "% of churned organizations."
    sql: ${count_organizations_churned} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_1
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_churned_excl_contracting_in {
    group_label: "Retention Metrics"
    label: "Count Organizations Churned (excl. contracting-in)"
    description: "Count of unique churned organizations, excluding the ones that have contracted-in."
    sql: ${organization_id} ;;
    filters: [is_churned: "Yes", has_contracted_in: "No"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_churned_excl_contracting_in {
    group_label: "Retention Metrics"
    label: "% Organizations Churned (excl. contracting-in)"
    description: "% of churned organizations, excluding the ones that have contracted-in."
    sql: ${count_organizations_churned_excl_contracting_in} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_1
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_churned_after_contracting_in {
    group_label: "Retention Metrics"
    label: "Count Organizations Churned (after contracting-in)"
    description: "Count of unique churned organizations that have contracted-in."
    sql: ${organization_id} ;;
    filters: [is_churned: "Yes", has_contracted_in: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: share_organizations_churned_after_contracting_in {
    group_label: "Retention Metrics"
    label: "Share of Organizations Churned (After Contracting-In)"
    description: "Share of organizations that have churned after contracting-in, out of all churned organizations."
    sql: ${count_organizations_churned_after_contracting_in} / nullif(${count_organizations_churned}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_churned_with_main_reason {
    group_label: "Retention Metrics"
    label: "Count Organizations Churned (With Main Reason)"
    description: "Count of unique churned organizations that have a churn main reason associated."
    sql: ${organization_id} ;;
    filters: [is_churned: "Yes", has_churn_main_reason: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: share_organizations_churned_with_main_reason {
    group_label: "Retention Metrics"
    label: "Share of Organizations Churned (With Main Reason)"
    description: "Share of organizations that have churned and have a churn main reason associated, out of all churned organizations."
    sql: ${count_organizations_churned_with_main_reason} / nullif(${count_organizations_churned}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_churning {
    group_label: "Retention Metrics"
    label: "Count Organizations Churning"
    description: "Count of unique churning organizations."
    sql: ${organization_id} ;;
    filters: [is_churning: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_churning {
    group_label: "Retention Metrics"
    label: "% Organizations Churning"
    description: "% of churning organizations."
    sql: ${count_organizations_churning} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_1
    drill_fields: [drill_set_1*]
  }

  measure: count_organizations_churning_excl_contracting_in {
    group_label: "Retention Metrics"
    label: "Count Organizations Churning (excl. contracting-in)"
    description: "Count of unique churning organizations, excluding the ones that have contracted-in."
    sql: ${organization_id} ;;
    filters: [is_churning: "Yes", has_contracted_in: "No"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [drill_set_1*]
  }

  measure: perc_organizations_churning_excl_contracting_in {
    group_label: "Retention Metrics"
    label: "% Organizations Churning (excl. contracting-in)"
    description: "% of churning organizations, excluding the ones that have contracted-in."
    sql: ${count_organizations_churning_excl_contracting_in} / nullif(${count_organizations}, 0) ;;
    type: number
    value_format_name: percent_1
    drill_fields: [drill_set_1*]
  }

#}

}
