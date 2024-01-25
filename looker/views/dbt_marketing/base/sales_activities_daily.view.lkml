view: sales_activities_daily {
  sql_table_name: dbt_sales.sales_activities_daily ;;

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
    group_label: "Opportunities"
    label: "# Opportunities Created"
    type: sum
    sql: ${TABLE}.num_opportunities_created ;;
    description: "The number of opportunities created, by Opportunity Created At::Date"
  }

  measure: num_opportunities_sales_qualified {
    group_label: "Opportunities"
    label: "# Opportunities Sales Qualified"
    type: sum
    sql: ${TABLE}.num_opportunities_sales_qualified ;;
    description: "The number of opportunities that were qualified by our sales team, by Sales Qualified Date"
  }

  measure: num_opportunities_closed_won {
    group_label: "Opportunities"
    label: "# Opportunities Closed Won"
    type: sum
    sql: ${TABLE}.num_opportunities_closed_won ;;
    description: "The number of opportunities that were Closed Won, by Opportunity Close Date"
  }

  measure: num_opportunities_closed_lost {
    group_label: "Opportunities"
    label: "# Opportunities Closed Lost"
    type: sum
    sql: ${TABLE}.num_opportunities_closed_lost ;;
    description: "The number of opportunities that were Closed Lost, by Opportunity Close Date"
  }

#  Will be needed soon, not yet added to analytics table
  # measure: num_opportunities_due_to_close {
  #   group_label: "Opportunities"
  #   label: "# Opportunities Due to Close"
  #   type: sum
  #   sql: ${TABLE}.num_opportunities_due_to_close ;;
  #   description: "The number of opportunities by Close Date (may not actually have closed)"
  # }

  measure: arr_closed_won {
    group_label: "Revenue"
    label: "$ Closed Won ARR"
    type: sum
    sql: ${TABLE}.arr_closed_won ;;
    description: "The sum of ARR forecasts for all closed won opportunities"
    value_format_name: usd_0
  }

  measure: mrr_closed_won {
    group_label: "Revenue"
    label: "$ Closed Won MRR"
    type: sum
    sql: ${TABLE}.arr_closed_won / 12 ;;
    description: "The sum of MRR forecasts for all closed won opportunities"
    value_format_name: usd_0
  }

  measure: arr_closed_lost {
    group_label: "Revenue"
    label: "$ Closed Lost ARR"
    type: sum
    sql: ${TABLE}.arr_closed_lost ;;
    description: "The sum of ARR forecasts for all closed lost opportunities"
    value_format_name: usd_0
  }

  measure: mrr_closed_lost {
    group_label: "Revenue"
    label: "$ Closed Lost MRR"
    type: sum
    sql: ${TABLE}.arr_closed_lost / 12 ;;
    description: "The sum of ARR forecasts for all closed lost opportunities"
    value_format_name: usd_0
  }

  measure: realized_revenue {
    group_label: "Revenue"
    label: "$ Realized Revenue"
    type: sum
    sql: ${TABLE}.realized_revenue ;;
    description: "Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the
    opportunity"
    value_format_name: usd_0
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

  measure: num_interest_opportunities {
    group_label: "Pipeline"
    label: "# Interest Opportunities"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.num_interest_opportunities end ;;
    description: "For each day, the number of opportunities the owner in question had in that stage. For example,
    num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name =
    'Evaluation' on the day for that row"
  }

  measure: total_interest_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Interest ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_interest_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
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

  measure: total_pre_qualification_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Pre-Qualification ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_pre_qualification_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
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

  measure: total_sales_qualified_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Sales Qualified ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_sales_qualified_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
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

  measure: total_evaluation_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Evaluation ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_evaluation_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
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

  measure: total_proposal_negotiation_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Proposal/Negotiation ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_proposal_negotiation_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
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

  measure: total_mutual_agreement_arr_pipeline {
    group_label: "Pipeline"
    label: "$ Mutual Agreement ARR Pipeline"
    type: sum
    sql: case when ${is_stage_date} then ${TABLE}.total_mutual_agreement_arr_pipeline end ;;
    description: "For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
    means that the sum of ARR for all opportunities under the owner for that row where stage_name =
    'Evaluation' adds up to [$]1000"
    value_format_name: usd_0
  }

  measure: num_emails {
    group_label: "Activities"
    type: sum
    sql: ${TABLE}.num_emails ;;
    description: "Total number of demos, according to the Salesforce Task object"
  }

  measure: num_calls {
    group_label: "Activities"
    type: sum
    sql: ${TABLE}.num_calls ;;
    description: "Total number of calls made, according to the Salesforce Task object"
  }

  measure: num_calls_answered {
    group_label: "Activities"
    type: sum
    sql: ${TABLE}.num_calls_answered ;;
    description: "Total number of calls where duration is set, according to the Salesforce Task object"
  }

  measure: num_demos {
    group_label: "Activities"
    type: sum
    sql: ${TABLE}.num_demos ;;
    description: "Total number of demos, according to the Salesforce Task object"
  }

  # Product

  measure: eor_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - EOR"
    type: sum
    sql: ${TABLE}.eor_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: eor_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - EOR"
    type: sum
    sql: ${TABLE}.eor_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: ic_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - IC"
    type: sum
    sql: ${TABLE}.ic_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: ic_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - IC"
    type: sum
    sql: ${TABLE}.ic_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: gp_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - GP"
    type: sum
    sql: ${TABLE}.gp_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: gp_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - GP"
    type: sum
    sql: ${TABLE}.gp_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: shield_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - Shield"
    type: sum
    sql: ${TABLE}.shield_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: shield_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - Shield"
    type: sum
    sql: ${TABLE}.shield_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: us_payroll_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - US Payroll"
    type: sum
    sql: ${TABLE}.us_payroll_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: us_payroll_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - US Payroll"
    type: sum
    sql: ${TABLE}.us_payroll_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: peo_arr_closed_won {
    group_label: "ARR by Product"
    label: "$ ARR Closed Won - PEO"
    type: sum
    sql: ${TABLE}.peo_arr_closed_won ;;
    description: "The sum of quantity for the product in question, for all opportunities"
    value_format_name: usd_0
  }

  measure: peo_arr_pipeline_not_closed {
    group_label: "ARR by Product"
    label: "$ ARR Not Yet Closed - PEO"
    type: sum
    sql: ${TABLE}.peo_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }


  measure: eor_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - EOR"
    type: sum
    sql: ${TABLE}.eor_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: eor_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - EOR"
    type: sum
    sql: ${TABLE}.eor_arr_pipeline_not_closed / 12 ;;
    value_format_name: usd_0
  }

  measure: ic_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - IC"
    type: sum
    sql: ${TABLE}.ic_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: ic_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - IC"
    type: sum
    sql: ${TABLE}.ic_arr_pipeline_not_closed / 12 ;;
    value_format_name: usd_0
  }

  measure: gp_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - GP"
    type: sum
    sql: ${TABLE}.gp_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: gp_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - GP"
    type: sum
    sql: ${TABLE}.gp_arr_pipeline_not_closed / 12 ;;
    value_format_name: usd_0
  }

  measure: shield_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - Shield"
    type: sum
    sql: ${TABLE}.shield_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: shield_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - Shield"
    type: sum
    sql: ${TABLE}.shield_arr_pipeline_not_closed / 12 ;;
    value_format_name: usd_0
  }

  measure: us_payroll_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - US Payroll"
    type: sum
    sql: ${TABLE}.us_payroll_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: us_payroll_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - US Payroll"
    type: sum
    sql: ${TABLE}.us_payroll_arr_pipeline_not_closed / 12 ;;
    value_format_name: usd_0
  }

  measure: peo_mrr_closed_won {
    group_label: "MRR by Product"
    label: "$ MRR Closed Won - PEO"
    type: sum
    sql: ${TABLE}.peo_arr_closed_won / 12 ;;
    value_format_name: usd_0
  }

  measure: peo_mrr_pipeline_not_closed {
    group_label: "MRR by Product"
    label: "$ MRR Not Yet Closed - PEO"
    type: sum
    sql: ${TABLE}.peo_arr_pipeline_not_closed ;;
    description: "The sum of unit price for the product in question, for all opportunities"
    value_format_name: usd_0
  }

#}

##################
#----MEASURES----#
##################



}
