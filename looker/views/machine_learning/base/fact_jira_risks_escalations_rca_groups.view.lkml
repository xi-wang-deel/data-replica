view: fact_jira_risks_escalations_rca_groups {
  sql_table_name:
   -- if dev -- dev_analytics.data_science.fact_jira_risks_escalations_rca_groups
   -- if prod -- analytics.data_science.fact_jira_risks_escalations_rca_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:'This Table surfaces the analyses performed by Data_science Team for JIRA Risks & Escalations RCA(Root Cause Analysis)';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    label: "Case ID"
    group_label: "1 - Case Details"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "Primary Key."
  }

  dimension: jira_issue_id {
    label: "Jira Issue ID"
    group_label: "1 - Case Details"
    hidden: yes
    type: number
    sql: ${TABLE}.jira_issue_id ;;
    description: "Unique identifier for the JIRA issue associated with the escalation or risk that was analyzed to provide an AI Summary."
  }

  dimension: jira_issue_key {
    label: "Issue Key"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.jira_issue_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    description: "JIRA Issue Key "
  }

  dimension: group_id {
    label: "Group ID"
    group_label: "2 - RCA Group Details"
    hidden: yes
    type: string
    sql: ${TABLE}.group_id ;;
    description: "Unique identifier for the group or cohort of escalations analyzed together."
  }

  dimension: gtm_product_vertical {
    label: "GTM Product Vertical"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_vertical ;;
    description: "Product vertical related to the escalation or risk, categorizing the affected area."
  }

  dimension: gtm_engineering_manager {
    label: "GTM Engineering Manager"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_engineering_manager ;;
    description: "Engineering manager responsible for the product area related to the issue."
  }

  dimension: gtm_product_head {
    label: "GTM Product Head"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_head ;;
    description: "Head of the product division overseeing the affected product area."
  }

  dimension: gtm_product_director {
    label: "GTM Product Director"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_director ;;
    description: "Director responsible for strategic decisions regarding the affected product."
  }

  dimension: gtm_lead_product_ops {
    label: "GTM Lead Product Ops"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_lead_product_ops ;;
    description: "Lead of product operations overseeing risk and escalation management."
  }

  dimension: gtm_product_ops_manager {
    label: "GTM Product Ops Manager"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_ops_manager ;;
    description: "Product operations manager responsible for managing escalations and risk tracking."
  }

  dimension: gtm_this_ticket_is_related_to {
    label: "GTM This Ticket is Related to?"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_this_ticket_is_related_to ;;
    description: "Description of the product, feature, or initiative related to the escalation."
  }

  dimension: gtm_product_feature {
    label: "GTM Product feature"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_feature ;;
    description: "Specific product feature that is the subject of the escalation or risk analysis."
  }

  dimension: group_summary {
    label: "Group Summary"
    group_label: "2 - RCA Group Details"
    type: string
    sql: ${TABLE}.group_summary ;;
    description: "AI-generated summary of the group's escalations or risks, providing insights and trends."
  }

  dimension: escalation_or_risk {
    label: "Escalation or Risk"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.escalation_or_risk ;;
    description: "Indicator of whether the issue is categorized as an escalation or a risk."
  }

  dimension: gtm_product_team {
    label: "GTM Product Team"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_team ;;
    description: "Product team responsible for handling and resolving the escalation or risk."
  }

  dimension: issue_type {
    label: "Issue Type"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.issue_type ;;
    description: "Type of JIRA issue associated with the escalation (e.g., Bug, Task, Improvement)."
  }

  dimension: analysed_month {
    label: "Analyzed Month"
    group_label: "1 - Case Details"
    type: date
    sql: ${TABLE}.analysed_month ;;
    description: "The month in which the analysis for the group was conducted."
  }

  dimension: gtm_product_designer {
    label: "GTM Product Designer"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.gtm_product_designer ;;
    description: "Product designer involved in the product area affected by the escalation or risk."
  }

  dimension: group_cohort_number {
    label: "Group Cohort Number"
    group_label: "2 - RCA Group Details"
    type: number
    sql: ${TABLE}.group_cohort_number ;;
    description: "Numeric identifier for the cohort grouping similar escalations or risks together."
  }

  dimension_group: analysis_saved_at {
    label: "Saved"
    group_label: "0 - Saved At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.analysis_saved_at ;;
    description: "Saved at in the warehouse Timestamp"
  }

#}

}
