view: rpt_ic_eor_offboardings {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.rpt_ic_eor_offboardings
    -- if prod -- analytics.dbt_success.rpt_ic_eor_offboardings
    ;;

##################
#---DESCRIPTION---#
##################
## Owner: DENNIS_LUO
## Created date:12/08/23
## Updated date:12/08/23
## Data Owner: Dennis Luo, Revenue & Growth
## Slack Channel ID: D059V4XUXFW
## This model is for providing eor/ic terminations and associated revenue,jira,vitally,gainsight and csm org data.
## Specifically, this model is designed to provide a monthly report in looker on ic & eor terminations to the customer success team for the board slide deck.
## A row in this model represents an ic or eor contract data + revenue data.
## The vitally, gainsight and jira columns per row represent the contract's organization level jira tickets/vitally notes.


##################
#---DIMENSIONS---#
##################

  dimension_group: completion_month {
    group_label: "Date Dimensions"
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.completion_month_date ;;
    description: "End month of contract i.e. completion month"
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: organization_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of organization"
  }

  dimension: csm {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm ;;
    description: "User name of the CSM agent"
  }

  dimension: account_csm_segment {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "Classification of the account for CS purposes"
  }

  dimension: csm_manager {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_manager ;;
    description: "Manager of that organization's CSM"
  }

  dimension: account_owner {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_owner ;;
    description: "Name of the account's owner at Deel"
  }

  dimension: contract_id {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID"
  }

  dimension: contract_oid {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Admin contract oid"
  }

  dimension: contract_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: eor_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.eor_type ;;
    description: "Type of an EOR - deel, partner or affiliate. Returns null if not EOR contract"
  }

  dimension: eor_contract_id {
    type: number
    group_label: "Contract Dimensions"
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR contract ID that allows to join to dim_eor_contracts table."
  }

  dimension: termination_id {
    group_label: "Termination Dimensions"
    type: number
    sql: ${TABLE}.termination_id ;;
    description: "Termination details primary key"
  }

  dimension: is_terminated {
    group_label: "Termination Dimensions"
    type: yesno
    sql: ${TABLE}.is_terminated ;;
    description: "Boolean to see if contract has been terminated - True | False"
  }

  dimension: is_internal {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.is_internal ;;
    description: "Boolean flag to identify if contract is internal deel eor contract. Returns null if not EOR contract"
  }

  dimension: is_addressable {
    group_label: "Termination Dimensions"
    type: yesno
    sql: ${TABLE}.is_addressable ;;
    description: "True if the IC termination is addressable "
  }

  dimension: is_shielded {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded. Only IC contracts can be shielded. "
  }

  dimension_group: end_date {
    group_label: "Date Dimensions"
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
    sql: ${TABLE}.end_date ;;
    description: "End date for a terminated contracts."
  }

  dimension_group: termination_created_date {
    group_label: "Date Dimensions"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_created_date ;;
    description: "Date that the IC or EOR termination was created"
  }

  dimension_group: desired_end {
    group_label: "Date Dimensions"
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
    sql: ${TABLE}.desired_end_date ;;
    description: "Expected end date from client input"
  }

  dimension_group: completion {
    group_label: "Date Dimensions"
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
    sql: ${TABLE}.completion_date ;;
    description: "Date of (estimated) contract completion"
  }

  dimension_group: eor_anticipated_or_realized_end_date {
    group_label: "Date Dimensions"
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
    sql: ${TABLE}.eor_anticipated_or_realized_end_date ;;
    description: "Termination date of EOR if empty then use last SOW end date from dim_eor_contracts"
  }

  dimension: request_step_reason {
    group_label: "Termination Dimensions"
    type: string
    sql: ${TABLE}.request_step_reason ;;
    description: "Reason why termination was requested"
  }

  dimension: employment_country {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.employment_country ;;
    description: "Country of the employment"
  }

  dimension: management_fee_usd {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}.management_fee_usd ;;
    description: "Monthly management fee amount [USD]."
  }

  dimension: eor_management_commission {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.eor_management_commission ;;
    description: "Management commission %."
  }

  dimension: saas_revenue {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.saas_revenue ;;
    description: "The amount of saas revenue generated in the latest completed month anchored on current month"
  }

  dimension: avg_6month_saas_revenue {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.avg_6month_saas_revenue ;;
    description: "The average saas revenue generated in the last 6 completed months anchored on current month"
  }

  dimension: count_5_month_jira_esc {
    group_label: "Jira Dimensions"
    type: number
    sql: ${TABLE}.count_5_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 5 completed months anchored on current month"
  }

  dimension: count_5_month_jira_feedback {
    group_label: "Jira Dimensions"
    type: number
    sql: ${TABLE}.count_5_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 5 completed months anchored on current month"
  }

  dimension: count_6_month_jira_esc {
    group_label: "Jira Dimensions"
    type: number
    sql: ${TABLE}.count_6_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 6 completed months anchored on current month"
  }

  dimension: count_6_month_jira_feedback {
    group_label: "Jira Dimensions"
    type: number
    sql: ${TABLE}.count_6_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 6 completed months anchored on current month"
  }

  dimension: activity_timeline_5_month_category_names {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_5_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 5 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_5_month_subjects {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_5_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 5 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_5_month_descriptions {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_5_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 5 completed months explaining the org's  requested termination anchored on current month"
  }

  dimension: activity_timeline_6_month_category_names {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_6_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 6 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_6_month_subjects {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_6_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 6 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_6_month_descriptions {
    group_label: "Gainsight Dimensions"
    type: string
    sql: ${TABLE}.activity_timeline_6_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 6 completed months explaining the org's  requested termination anchored on current month"
  }

##################
#----MEASURES----#
##################

  measure: sum_saas_revenue {
    group_label: "Revenue Measures"
    type: sum
    sql: ${TABLE}.saas_revenue;;
    description: "The sum amount of saas revenue generated in the latest completed month anchored on current month"
    drill_fields: [contract_id]
  }

  measure: sum_avg_6month_saas_revenue {
    group_label: "Revenue Measures"
    type: sum
    sql: ${TABLE}.avg_6month_saas_revenue ;;
    description: "The sum of average saas revenue generated in the last 6 completed months anchored on current month"
    drill_fields: [contract_id]
  }

  measure: count_eor_offboardings {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.contract_id ;;
    description: "The number of eor offboardings"
    filters: [contract_type: "eor"]
    drill_fields: [contract_id]
  }

  measure: count_ic_offboardings {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.contract_id ;;
    description: "The number of ic offboardings"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones"]
    drill_fields: [contract_id]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_5month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 5 months"
    filters: [contract_type: "eor", activity_timeline_5_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_5month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines in last 5 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_5month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 5 months"
    filters: [is_shielded: "yes", activity_timeline_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_6month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 6 months"
    filters: [contract_type: "eor", activity_timeline_6_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_6month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines in last 6 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_6month_org {
    group_label: "Offboarding Measures"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 6 months"
    filters: [is_shielded: "yes", activity_timeline_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

# #}

}
