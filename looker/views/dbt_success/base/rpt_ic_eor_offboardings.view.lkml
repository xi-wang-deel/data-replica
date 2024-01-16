view: rpt_ic_eor_offboardings {
  sql_table_name: dbt_success.rpt_ic_eor_offboardings ;;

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
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.completion_month_date ;;
    description: "End month of contract i.e. completion month"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of organization"
  }

  dimension: csm {
    type: string
    sql: ${TABLE}.csm ;;
    description: "User name of the CSM agent"
  }

  dimension: account_csm_segment {
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "Classification of the account for CS purposes"
  }

  dimension: csm_manager {
    type: string
    sql: ${TABLE}.csm_manager ;;
    description: "Manager of that organization's CSM"
  }

  dimension: account_owner {
    type: string
    sql: ${TABLE}.account_owner ;;
    description: "Name of the account's owner at Deel"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Admin contract oid"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}.eor_type ;;
    description: "Type of an EOR - deel, partner or affiliate. Returns null if not EOR contract"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR contract ID that allows to join to fact_eor_contracts table."
  }

  dimension: termination_id {
    type: number
    sql: ${TABLE}.termination_id ;;
    description: "Termination details primary key"
  }

  dimension: is_terminated {
    type: yesno
    sql: ${TABLE}.is_terminated ;;
    description: "Boolean to see if contract has been terminated - True | False"
  }

  dimension: is_internal {
    type: string
    sql: ${TABLE}.is_internal ;;
    description: "Boolean flag to identify if contract is internal deel eor contract. Returns null if not EOR contract"
  }

  dimension: is_addressable {
    type: yesno
    sql: ${TABLE}.is_addressable ;;
    description: "True if the IC termination is addressable "
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded. Only IC contracts can be shielded. "
  }

  dimension_group: end_date {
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

  dimension_group: desired_end {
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
    description: "Termination date of EOR if empty then use last SOW end date from fact_eor_contracts"
  }

  dimension: request_step_reason {
    type: string
    sql: ${TABLE}.request_step_reason ;;
    description: "Reason why termination was requested"
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
    description: "Country of the employment"
  }

  dimension: management_fee_usd {
    type: string
    sql: ${TABLE}.management_fee_usd ;;
    description: "Monthly management fee amount [USD]."
  }

  dimension: eor_management_commission {
    type: number
    sql: ${TABLE}.eor_management_commission ;;
    description: "Management commission %."
  }

  dimension: saas_revenue {
    type: number
    sql: ${TABLE}.saas_revenue ;;
    description: "The amount of saas revenue generated in the latest completed month anchored on current month"
  }

  dimension: avg_6month_saas_revenue {
    type: number
    sql: ${TABLE}.avg_6month_saas_revenue ;;
    description: "The average saas revenue generated in the last 6 completed months anchored on current month"
  }

  dimension: count_3_month_jira_esc {
    type: number
    sql: ${TABLE}.count_3_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 3 completed months anchored on current month"
  }

  dimension: count_3_month_jira_feedback {
    type: number
    sql: ${TABLE}.count_3_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 3 completed months anchored on current month"
  }

  dimension: count_4_month_jira_esc {
    type: number
    sql: ${TABLE}.count_4_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 4 completed months anchored on current month"
  }

  dimension: count_4_month_jira_feedback {
    type: number
    sql: ${TABLE}.count_4_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 4 completed months anchored on current month"
  }

  dimension: count_5_month_jira_esc {
    type: number
    sql: ${TABLE}.count_5_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 5 completed months anchored on current month"
  }

  dimension: count_5_month_jira_feedback {
    type: number
    sql: ${TABLE}.count_5_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 5 completed months anchored on current month"
  }

  dimension: count_6_month_jira_esc {
    type: number
    sql: ${TABLE}.count_6_month_jira_esc ;;
    description: "Org level metric - The number of Jira escalation tickets raised by that organisation in the past 6 completed months anchored on current month"
  }

  dimension: count_6_month_jira_feedback {
    type: number
    sql: ${TABLE}.count_6_month_jira_feedback ;;
    description: "Org level metric - The number of Jira feedback tickets raised by that organisation in the past 6 completed months anchored on current month"
  }

  dimension: note_3_month_category_names {
    type: string
    sql: ${TABLE}.note_3_month_category_names ;;
    description: "Org level metric - The number of category types for vitally notes raised by that organisation in the past 3 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: note_3_month_subjects {
    type: string
    sql: ${TABLE}.note_3_month_subjects ;;
    description: "Org level metric - The detail within the vitally notes raised by that organisation in the past 3 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_3_month_descriptions {
    type: string
    sql: ${TABLE}.note_3_month_descriptions ;;
    description: "Org level metric - Further detail within the vitally note raised by that organisation in the past 3 completed months explaining the org's  requested termination anchored on current month"
  }

  dimension: note_4_month_category_names {
    type: string
    sql: ${TABLE}.note_4_month_category_names ;;
    description: "Org level metric - The number of category types for vitally notes raised by that organisation in the past 4 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: note_4_month_subjects {
    type: string
    sql: ${TABLE}.note_4_month_subjects ;;
    description: "Org level metric - The detail within the vitally notes raised by that organisation in the past 4 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_4_month_descriptions {
    type: string
    sql: ${TABLE}.note_4_month_descriptions ;;
    description: "Org level metric - Further detail within the vitally note raised by that organisation in the past 4 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_5_month_category_names {
    type: string
    sql: ${TABLE}.note_5_month_category_names ;;
    description: "Org level metric - The number of category types for vitally notes raised by that organisation in the past 5 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: note_5_month_subjects {
    type: string
    sql: ${TABLE}.note_5_month_subjects ;;
    description: "Org level metric - The detail within the vitally notes raised by that organisation in the past 5 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_5_month_descriptions {
    type: string
    sql: ${TABLE}.note_5_month_descriptions ;;
    description: "Org level metric - Further detail within the vitally note raised by that organisation in the past 5 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_6_month_category_names {
    type: string
    sql: ${TABLE}.note_6_month_category_names ;;
    description: "Org level metric - The number of category types for vitally notes raised by that organisation in the past 6 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: note_6_month_subjects {
    type: string
    sql: ${TABLE}.note_6_month_subjects ;;
    description: "Org level metric - The detail within the vitally notes raised by that organisation in the past 6 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: note_6_month_descriptions {
    type: string
    sql: ${TABLE}.note_6_month_descriptions ;;
    description: "Org level metric - Further detail within the vitally note raised by that organisation in the past 6 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_3_month_category_names {
    type: string
    sql: ${TABLE}.activity_timeline_3_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 3 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_3_month_subjects {
    type: string
    sql: ${TABLE}.activity_timeline_3_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 3 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_3_month_descriptions {
    type: string
    sql: ${TABLE}.activity_timeline_3_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 3 completed months explaining the org's  requested termination anchored on current month"
  }

  dimension: activity_timeline_4_month_category_names {
    type: string
    sql: ${TABLE}.activity_timeline_4_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 4 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_4_month_subjects {
    type: string
    sql: ${TABLE}.activity_timeline_4_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 4 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_4_month_descriptions {
    type: string
    sql: ${TABLE}.note_4_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 4 completed months explaining the org's  requested termination anchored on current month"
  }

  dimension: activity_timeline_5_month_category_names {
    type: string
    sql: ${TABLE}.activity_timeline_5_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 5 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_5_month_subjects {
    type: string
    sql: ${TABLE}.activity_timeline_5_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 5 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_5_month_descriptions {
    type: string
    sql: ${TABLE}.note_5_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 5 completed months explaining the org's  requested termination anchored on current month"
  }

  dimension: activity_timeline_6_month_category_names {
    type: string
    sql: ${TABLE}.activity_timeline_6_month_category_names ;;
    description: "Org level metric - The number of category types for Gainsight Activity Timelines raised by that organisation in the past 6 completed months e.g. Client Escalation | Contraction | Moving to own entity anchored on current month"
  }

  dimension: activity_timeline_6_month_subjects {
    type: string
    sql: ${TABLE}.activity_timeline_6_month_subjects ;;
    description: "Org level metric - The detail within the Gainsight Activity Timelines raised by that organisation in the past 6 completed months explaining the org's requested termination anchored on current month"
  }

  dimension: activity_timeline_6_month_descriptions {
    type: string
    sql: ${TABLE}.note_6_month_descriptions ;;
    description: "Org level metric - Further detail within the Gainsight Activity Timelines raised by that organisation in the past 6 completed months explaining the org's  requested termination anchored on current month"
  }

##################
#----MEASURES----#
##################

  measure: sum_saas_revenue {
    type: sum
    sql: ${TABLE}.saas_revenue;;
    description: "The sum amount of saas revenue generated in the latest completed month anchored on current month"
    drill_fields: [contract_id]
  }

  measure: sum_avg_6month_saas_revenue {
    type: sum
    sql: ${TABLE}.avg_6month_saas_revenue ;;
    description: "The sum of average saas revenue generated in the last 6 completed months anchored on current month"
    drill_fields: [contract_id]
  }

  measure: count_eor_offboardings {
    type: count_distinct
    sql: ${TABLE}.contract_id ;;
    description: "The number of eor offboardings"
    filters: [contract_type: "eor"]
    drill_fields: [contract_id]
  }

  measure: count_ic_offboardings {
    type: count_distinct
    sql: ${TABLE}.contract_id ;;
    description: "The number of ic offboardings"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones"]
    drill_fields: [contract_id]
  }

  measure: count_eor_offboardings_with_missing_notes_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing notes in last 3 months"
    filters: [contract_type: "eor", note_3_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_notes_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing notes in last 3 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", note_3_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_notes_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have missing notes in last 3 months"
    filters: [is_shielded: "yes", note_3_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_notes_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing notes in last 4 months"
    filters: [contract_type: "eor", note_4_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_notes_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing notes in last 4 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", note_4_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_notes_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have missing notes in last 4 months"
    filters: [is_shielded: "yes", note_4_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_notes_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing notes in last 5 months"
    filters: [contract_type: "eor", note_5_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_notes_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing notes in last 5 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", note_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_notes_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have missing notes in last 5 months"
    filters: [is_shielded: "yes", note_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_notes_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing notes in last 6 months"
    filters: [contract_type: "eor", note_6_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_notes_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing notes in last 6 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", note_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_notes_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have missing notes in last 6 months"
    filters: [is_shielded: "yes", note_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 3 months"
    filters: [contract_type: "eor", activity_timeline_3_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines  in last 3 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_3_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_3month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 3 months"
    filters: [is_shielded: "yes", activity_timeline_3_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 4 months"
    filters: [contract_type: "eor", activity_timeline_4_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type,]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines in last 4 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_4_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_4month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 4 months"
    filters: [is_shielded: "yes", activity_timeline_4_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 5 months"
    filters: [contract_type: "eor", activity_timeline_5_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines in last 5 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_5month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 5 months"
    filters: [is_shielded: "yes", activity_timeline_5_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_eor_offboardings_with_missing_activity_timelines_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with eor offboardings that have missing gainsight activity timelines in last 6 months"
    filters: [contract_type: "eor", activity_timeline_6_month_descriptions: "NULL, Empty Note Description" ]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_ic_offboardings_with_missing_activity_timelines_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with ic offboardings that have missing gainsight activity timelines in last 6 months"
    filters: [contract_type: "payg_tasks, ongoing_time_based, pay_as_you_go_time_based, payg_milestones", activity_timeline_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

  measure: count_shield_offboardings_with_missing_activity_timelines_6month_org {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of orgs with shield offboardings that have gainsight activity timelines in last 6 months"
    filters: [is_shielded: "yes", activity_timeline_6_month_descriptions: "NULL, Empty Note Description"]
    drill_fields: [organization_id, organization_name, contract_id, contract_type]
  }

# #}

}
