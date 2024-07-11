view: sales_activities_daily {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales.sales_activities_daily
    -- if prod -- analytics.dbt_sales.sales_activities_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/16/24;;
## Updated date:01/16/24;;
## Description:'View for activities by our sales team, on user (opportunity owner) + date level';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: activity {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      day_of_month,
      day_of_week_index,
      day_of_year
    ]
    sql: ${TABLE}.activity_date ;;
    description: "The date when the activity happened. Note: for Events, this is the date of the created_at timestamp, but the Task
    object has its own field (also called activity_date) which is used here, and can deviate from created_at"
    html:
      {% if is_current_period._value == "Yes" %}
         <p style="background-color: lightgrey">{{ rendered_value }}</p>
       {% else %}
        {{ rendered_value }}
       {% endif %};;
  }

  dimension_group: activity_join {
    hidden: yes
    description: "Date field to get user info for the correct time period from the salesforce users daily table (partition_date for past dates, current info for future periods)"
    type: time
    timeframes: [date]
    sql: case when ${sales_activities_daily.activity_date} < current_date then ${sales_activities_daily.activity_date} else current_date - 1 end ;;
  }


  dimension: is_current_period {
    type: yesno
    hidden: yes
    sql: date_trunc(${date_granularity}, ${TABLE}.activity_date) = date_trunc(${date_granularity}, current_date) ;;
  }

  dimension: date_granularity {
    hidden: yes
    type: string
    sql: {% if activity_date._is_selected %}
          'day'
        {% elsif activity_week._is_selected %}
          'week'
        {% elsif activity_month._is_selected %}
          'month'
        {% elsif activity_quarter._is_selected %}
          'quarter'
        {% elsif activity_year._is_selected %}
          'year'
        {% else %}
          null
        {% endif %} ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "User ID from Salesforce for the owner of the activity"
  }

  measure: num_opportunities_created {
    group_label: "Opportunity Creation"
    label: "# Opportunities Created"
    type: sum
    sql: ${TABLE}.num_opportunities_created ;;
    description: "The number of opportunities created, by Opportunity Created At::Date"
  }

  measure: num_opportunities_inbound_qualified {
    group_label: "Opportunity Creation"
    label: "# Opportunities - Inbound Qualified"
    type: sum
    sql: ${TABLE}.num_opportunities_inbound_qualified ;;
    description: "The number of opportunities qualified by Inbound, by Opportunity Created At::Date"
  }

  measure: num_opportunities_sdr_qualified {
    group_label: "Opportunity Creation"
    label: "# Opportunities - SDR Qualified"
    type: sum
    sql: ${TABLE}.num_opportunities_sdr_qualified ;;
    description: "The number of opportunities qualified by SDR, by Opportunity Created At::Date"
  }

  measure: num_opportunities_partner_qualified {
    group_label: "Opportunity Creation"
    label: "# Opportunities - Partner Qualified"
    type: sum
    sql: ${TABLE}.num_opportunities_partner_qualified ;;
    description: "The number of opportunities qualified by Partners, by Opportunity Created At::Date"
  }

  measure: num_opportunities_ae_qualified {
    group_label: "Opportunity Creation"
    label: "# Opportunities - AE Qualified"
    type: sum
    sql: ${TABLE}.num_opportunities_ae_qualified ;;
    description: "The number of opportunities qualified by AE, by Opportunity Created At::Date"
  }

  measure: num_accounts_created {
    group_label: "Accounts"
    label: "# Accounts Created"
    type: sum
    sql: ${TABLE}.num_accounts_created ;;
    description: "The number of accounts created,by Account Created At::Date"
  }

  measure: num_accounts_closed_won {
    group_label: "Accounts"
    label: "# Accounts Closed Won"
    type: sum
    sql: ${TABLE}.num_accounts_closed_won ;;
    description: "The number of distinct accounts that had a Closed Won Opportunity. If an account has multiple opportunities that close on different days, they will be counted multiple times"
  }

  measure: num_contacts_created {
    group_label: "Accounts"
    label: "# Contacts Created"
    type: sum
    sql: ${TABLE}.num_contacts_created ;;
    description: "The number of distinct accounts that had a Closed Won Opportunity. If an account has multiple opportunities that close on different days, they will be counted multiple times"
  }

  measure: num_opportunities_sales_qualified {
    group_label: "Opportunity Creation"
    label: "# SQOs - Total"
    type: sum
    sql: ${TABLE}.num_opportunities_sales_qualified ;;
    description: "The number of opportunities that were qualified by our sales team, by Opportunity Creation Date"
  }

  measure: num_opportunities_closed_won {
    group_label: "Opportunity Closure"
    label: "# Opportunities Closed Won"
    type: sum
    sql: ${TABLE}.num_opportunities_closed_won ;;
    description: "The number of opportunities that were Closed Won, by Opportunity Close Date"
  }

  measure: num_opportunities_closed_lost {
    group_label: "Opportunity Closure"
    label: "# Opportunities Closed Lost"
    type: sum
    sql: ${TABLE}.num_opportunities_closed_lost ;;
    description: "The number of opportunities that were Closed Lost, by Opportunity Close Date"
  }

  measure: num_opportunities_due_to_close {
    group_label: "Opportunity Closure"
    label: "# Opportunities Due to Close"
    type: sum
    sql: ${TABLE}.num_opportunities_due_to_close ;;
    description: "The number of opportunities by Close Date (may not actually have closed)"
  }

  measure: num_opportunities_not_yet_closed {
    group_label: "Opportunity Closure"
    label: "# Opportunities Not Yet Closed"
    type: sum
    sql: ${TABLE}.num_opportunities_due_to_close ;;
    description: "Out of all opportunities due to close in the observed month, the number of them that are still open as of now"
  }

  measure: mrr_closed_won {
    group_label: "Revenue"
    label: "$ Closed Won MRR"
    type: sum
    sql: ${TABLE}.mrr_closed_won ;;
    description: "The sum of AMRR forecasts for all closed won opportunities"
    value_format_name: usd_0
  }

  measure: mrr_closed_lost {
    group_label: "Revenue"
    label: "$ Closed Lost MRR"
    type: sum
    sql: ${TABLE}.mrr_closed_lost ;;
    description: "The sum of MRR forecasts for all closed lost opportunities"
    value_format_name: usd_0
  }

  measure: realized_revenue {
    group_label: "Revenue"
    label: "$ Realized Revenue"
    type: sum
    sql: ${TABLE}.realized_revenue ;;
    description: "Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of MRR forecast for the
    opportunity"
    value_format_name: usd_0
  }

  measure: total_sales_cycle_days {
    hidden: yes
    type: sum
    sql: ${TABLE}.total_sales_cycle_days ;;
  }

# is_stage_date determines which date should be used for status info, based on the time dimension on the X axis (e.g. if week, use the first day of the week; if month use the first day of the month)
  dimension: is_stage_date {
    hidden: yes
    type: yesno
    sql: ${date_granularity} = 'day'
      or ${date_granularity} = 'week' and ${activity_day_of_week_index} = 1
      or ${date_granularity} = 'month' and ${activity_day_of_month} = 1
      or ${date_granularity} = 'quarter' and ${activity_day_of_month} = 1 and month(${TABLE}.activity_date) in (1,4,7,10)
      or ${date_granularity} = 'year' and ${activity_day_of_year} = 1
      or ${date_granularity} is null and ${activity_date} = current_date - 1 ;;
  }

  measure: num_opportunities_in_interest_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Interest by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_interest_by_close_date ;;
  }

  measure: num_opportunities_in_pre_qualification_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Pre-Qualification by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_pre_qualification_by_close_date ;;
  }

  measure: num_opportunities_in_sales_qualified_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Sales Qualified by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_sales_qualified_by_close_date ;;
  }

  measure: num_opportunities_in_evaluation_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Evaluation by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_evaluation_by_close_date ;;
  }

  measure: num_opportunities_in_proposal_negotiation_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Proposal / Negotiation by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_proposal_negotiation_by_close_date ;;
  }

  measure: num_opportunities_in_mutual_agreement_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Mutual Agreement by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_mutual_agreement_by_close_date ;;
  }

  measure: num_opportunities_in_onboarding_by_close_date {
    group_label: "Opportunity Closure"
    label: "# Opportunities in Onboarding by Close Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_onboarding_by_close_date ;;
  }

  measure: num_opportunities_in_interest_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Interest by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_interest_by_creation_date ;;
  }

  measure: num_opportunities_in_pre_qualification_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Pre-Qualification by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_pre_qualification_by_creation_date ;;
  }

  measure: num_opportunities_in_sales_qualified_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Sales Qualified by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_sales_qualified_by_creation_date ;;
  }

  measure: num_opportunities_in_evaluation_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Evaluation by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_evaluation_by_creation_date ;;
  }

  measure: num_opportunities_in_proposal_negotiation_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Proposal / Negotiation by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_proposal_negotiation_by_creation_date ;;
  }

  measure: num_opportunities_in_mutual_agreement_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Mutual Agreement by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_mutual_agreement_by_creation_date ;;
  }

  measure: num_opportunities_in_onboarding_by_creation_date {
    group_label: "Opportunity Creation"
    label: "# Opportunities in Onboarding by Creation Date "
    type: sum
    sql: ${TABLE}.num_opportunities_in_onboarding_by_creation_date ;;
  }

  measure: num_interest_opportunities {
    group_label: "Pipeline"
    label: "# Interest Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_interest_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: num_onboarding_opportunities {
    group_label: "Pipeline"
    label: "# Onboarding Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_onboarding_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_interest_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Interest"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_interest_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: mrr_in_onboarding_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Onboarding"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_onboarding_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_pre_qualification_opportunities {
    group_label: "Pipeline"
    label: "# Pre-Qualification Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_pre_qualification_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_pre_qualification_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Pre-Qualification"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_pre_qualification_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_sales_qualified_opportunities {
    group_label: "Pipeline"
    label: "# Sales Qualified Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_sales_qualified_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_sales_qualified_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Sales Qualified"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_sales_qualified_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_evaluation_opportunities {
    group_label: "Pipeline"
    label: "# Evaluation Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_evaluation_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_evaluation_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Evaluation"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_evaluation_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_proposal_negotiation_opportunities {
    group_label: "Pipeline"
    label: "# Proposal Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_proposal_negotiation_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_proposal_negotiation_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Proposal/Negotiation"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_proposal_negotiation_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_mutual_agreement_opportunities {
    group_label: "Pipeline"
    label: "# Mutual Agreement Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_mutual_agreement_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: mrr_in_mutual_agreement_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline in Mutual Agreement"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.mrr_in_mutual_agreement_pipeline end ;;
    description: "For each day, the sum of MRR for opportunities in that stage. For example, total_evaluation_mrr_pipeline = 1000
    means that the sum of MRR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_emails_sent {
    group_label: "Activities"
    label: "# Emails Sent"
    type: sum
    sql: ${TABLE}.num_emails_sent ;;
    description: "Total number of demos, according to the Salesforce Task object"
  }

  measure: num_emails_sent_outreach {
    group_label: "Activities"
    label: "# Emails Sent - Outreach"
    type: sum
    sql: ${TABLE}.num_emails_sent_outreach ;;
    description: "Total number of emails sent registered via Outreach, according to the Salesforce Task object"
  }

  measure: num_emails_responded_outreach {
    group_label: "Activities"
    label: "# Emails Responded - Outreach"
    type: sum
    sql: ${TABLE}.num_emails_responded_outreach ;;
    description: "Total number of emails responses via Outreach, according to the Salesforce Task object"
  }

  measure: num_calls {
    group_label: "Activities"
    label: "# Calls"
    type: sum
    sql: ${TABLE}.num_calls ;;
    description: "Total number of calls made, according to the Salesforce Task object"
  }

  measure: num_calls_outreach {
    group_label: "Activities"
    label: "# Calls - Outreach"
    type: sum
    sql: ${TABLE}.num_calls_outreach ;;
    description: "Total number of calls registered on Outreach, according to the Salesforce Task object"
  }

  measure: num_calls_answered_outreach {
    group_label: "Activities"
    label: "# Calls Answered - Outreach"
    type: sum
    sql: ${TABLE}.num_calls_answered_outreach ;;
    description: "Total number of calls from Outreach being answered, according to the Salesforce Task object"
  }

  measure: num_calls_voicemail_outreach {
    group_label: "Activities"
    label: "# Voicemails - Outreach"
    type: sum
    sql: ${TABLE}.num_calls_voicemail_outreach ;;
    description: "Total number of voicemails left from Outreach, according to the Salesforce Task object"
  }

  measure: num_calls_voicemail_gong {
    group_label: "Activities"
    label: "# Voicemails - Gong"
    type: sum
    sql: ${TABLE}.num_calls_voicemail_gong ;;
    description: "Total number of voicemails left from Gong, according to the Salesforce Task object"
  }

  measure: num_calls_gong {
    group_label: "Activities"
    label: "# Calls - Gong"
    type: sum
    sql: ${TABLE}.num_calls_gong ;;
    description: "Total number of calls registered on Outreach, according to the Salesforce Task object"
  }

  measure: num_calls_answered {
    group_label: "Activities"
    label: "# Calls Answered"
    type: sum
    sql: ${TABLE}.num_calls_answered ;;
    description: "Total number of calls where duration is set, according to the Salesforce Task object"
  }

  measure: num_meetings {
    group_label: "Activities"
    label: "# Meetings"
    type: sum
    sql: ${TABLE}.num_meetings ;;
  }

  measure: num_meetings_no_show {
    group_label: "Activities"
    label: "# No-Show Meetings"
    type: sum
    sql: ${TABLE}.num_meetings_no_show ;;
  }

  measure: num_demos {
    group_label: "Activities"
    label: "# Demos"
    type: sum
    sql: ${TABLE}.num_demos ;;
    description: "Total number of demos, according to the Salesforce Task object"
  }

  # Product

  measure: eor_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - EOR"
    type: sum
    sql: ${TABLE}.eor_mrr_closed_won ;;
    description: "The sum of MRR for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: eor_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - EOR"
    type: sum
    sql: ${TABLE}.eor_mrr_closed_lost ;;
    description: "The sum of MRR for the product in question, for Closed Lost opportunities"
    value_format_name: usd_0
  }

  measure: eor_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - EOR"
    type: sum
    sql: ${TABLE}.eor_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: eor_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - EOR"
    type: sum
    sql: ${TABLE}.eor_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: eor_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - EOR"
    type: sum
    sql: ${TABLE}.eor_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: eor_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - EOR"
    type: sum
    sql: ${TABLE}.eor_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_eor_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - EOR"
    type: sum
    sql: ${TABLE}.num_eor_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_eor_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - EOR"
    type: sum
    sql: ${TABLE}.mrr_eor_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: ic_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - IC"
    type: sum
    sql: ${TABLE}.ic_mrr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: ic_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - IC"
    type: sum
    sql: ${TABLE}.ic_mrr_closed_lost ;;
    description: "The sum of MRR for the product in question, for Closed Lost opportunities"
    value_format_name: usd_0
  }

  measure: ic_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - IC"
    type: sum
    sql: ${TABLE}.ic_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: ic_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - IC"
    type: sum
    sql: ${TABLE}.ic_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: ic_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - IC"
    type: sum
    sql: ${TABLE}.ic_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: ic_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - IC"
    type: sum
    sql: ${TABLE}.ic_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_ic_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - IC"
    type: sum
    sql: ${TABLE}.num_ic_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_ic_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - IC"
    type: sum
    sql: ${TABLE}.mrr_ic_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: gp_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - GP"
    type: sum
    sql: ${TABLE}.gp_mrr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: gp_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - GP"
    type: sum
    sql: ${TABLE}.gp_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: gp_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - GP"
    type: sum
    sql: ${TABLE}.gp_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: gp_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - GP"
    type: sum
    sql: ${TABLE}.gp_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: gp_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - GP"
    type: sum
    sql: ${TABLE}.gp_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: gp_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - GP"
    type: sum
    sql: ${TABLE}.gp_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_gp_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - GP"
    type: sum
    sql: ${TABLE}.num_gp_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_gp_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - GP"
    type: sum
    sql: ${TABLE}.mrr_gp_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: shd_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - Shield"
    type: sum
    sql: ${TABLE}.shd_mrr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: shd_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - Shield"
    type: sum
    sql: ${TABLE}.shd_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: shd_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - Shield"
    type: sum
    sql: ${TABLE}.shd_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: shd_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - Shield"
    type: sum
    sql: ${TABLE}.shd_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: shd_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - Shield"
    type: sum
    sql: ${TABLE}.shd_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: shd_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - Shield"
    type: sum
    sql: ${TABLE}.shd_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_shd_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - Shield"
    type: sum
    sql: ${TABLE}.num_shd_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_shd_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - Shield"
    type: sum
    sql: ${TABLE}.mrr_shd_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: usp_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MMR Closed Won - US Payroll"
    type: sum
    sql: ${TABLE}.usp_mrr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: usp_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - US Payroll"
    type: sum
    sql: ${TABLE}.usp_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: usp_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - US Payroll"
    type: sum
    sql: ${TABLE}.usp_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: usp_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - US Payroll"
    type: sum
    sql: ${TABLE}.usp_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: usp_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - US Payroll"
    type: sum
    sql: ${TABLE}.usp_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: usp_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - US Payroll"
    type: sum
    sql: ${TABLE}.usp_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_usp_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - US Payroll"
    type: sum
    sql: ${TABLE}.num_usp_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_usp_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - US Payroll"
    type: sum
    sql: ${TABLE}.mrr_usp_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: dhr_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_mrr_closed_won ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: dhr_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: dhr_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: dhr_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: dhr_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: dhr_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - Deel HR"
    type: sum
    sql: ${TABLE}.dhr_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_dhr_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - Deel HR"
    type: sum
    sql: ${TABLE}.num_dhr_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_dhr_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - Deel HR"
    type: sum
    sql: ${TABLE}.mrr_dhr_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: eng_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - Engage"
    type: sum
    sql: ${TABLE}.eng_mrr_closed_won ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: eng_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - Engage"
    type: sum
    sql: ${TABLE}.eng_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: eng_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - Engage"
    type: sum
    sql: ${TABLE}.eng_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: eng_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - Engage"
    type: sum
    sql: ${TABLE}.eng_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: eng_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - Engage"
    type: sum
    sql: ${TABLE}.eng_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: eng_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - Engage"
    type: sum
    sql: ${TABLE}.eng_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_eng_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - Engage"
    type: sum
    sql: ${TABLE}.num_eng_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_eng_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - Engage"
    type: sum
    sql: ${TABLE}.mrr_eng_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: peo_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - PEO"
    type: sum
    sql: ${TABLE}.peo_mrr_closed_won ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: peo_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - PEO"
    type: sum
    sql: ${TABLE}.peo_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: peo_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - PEO"
    type: sum
    sql: ${TABLE}.peo_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: peo_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - PEO"
    type: sum
    sql: ${TABLE}.peo_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: peo_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - PEO"
    type: sum
    sql: ${TABLE}.peo_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: peo_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - PEO"
    type: sum
    sql: ${TABLE}.peo_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_peo_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - PEO"
    type: sum
    sql: ${TABLE}.num_peo_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_peo_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - PEO"
    type: sum
    sql: ${TABLE}.mrr_peo_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }

  measure: mob_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - Mobility"
    type: sum
    sql: ${TABLE}.mob_mrr_closed_won ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: mob_mrr_closed_lost {
    group_label: "MRR by Product"
    label: "$ MRR Closed Lost - Mobility"
    type: sum
    sql: ${TABLE}.mob_mrr_closed_lost ;;
    description: "The sum of quantity for the product in question, for Lost opportunities"
    value_format_name: usd_0
  }

  measure: mob_quantity_closed_won {
    group_label: "Opportunity Closure"
    label: "# Quantity Closed Won - Mobility"
    type: sum
    sql: ${TABLE}.mob_quantity_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: mob_logos_closed_won {
    group_label: "Opportunity Closure"
    label: "# Logos Closed Won - Mobility"
    type: sum
    sql: ${TABLE}.mob_logos_closed_won ;;
    description: "The number of distinct accounts closed won including the product in question"
  }

  measure: mob_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - Mobility"
    type: sum
    sql: ${TABLE}.mob_mrr_pipeline_not_closed ;;
    description: "The sum of MRR for the product in question by Close Date, only counting opportunities that are not yet closed"
    value_format_name: usd_0
  }

  measure: mob_mrr_pipeline_expected_to_close {
    group_label: "MRR by Product"
    label: "$ MRR Expected to Close - Mobility"
    type: sum
    sql: ${TABLE}.mob_mrr_pipeline_expected_to_close ;;
    description: "The sum of MRR for the product in question by Close Date, multiplied by probability to close based on stage"
    value_format_name: usd_0
  }

  measure: num_mob_opportunities_pipeline {
    group_label: "Pipeline"
    label: "# Opportunities Pipeline - Mobility"
    type: sum
    sql: ${TABLE}.num_mob_opportunities_pipeline ;;
    description: "The number of open opportunities including the product in question by date"
  }

  measure: mrr_mob_pipeline {
    group_label: "Pipeline"
    label: "$ MRR Pipeline - Mobility"
    type: sum
    sql: ${TABLE}.mrr_mob_pipeline ;;
    description: "The sum of open MRR pipeline for the product in question by date"
    value_format_name: usd_0
  }


#}

##################
#----MEASURES----#
##################



}
