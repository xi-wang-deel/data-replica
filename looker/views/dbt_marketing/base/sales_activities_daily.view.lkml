view: sales_activities_daily {
  sql_table_name: dbt_marketing.sales_activities_daily ;;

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
    description: "The number of opportunities that were Closed Won, but Opportunity Close Date"
  }

  measure: num_opportunities_closed_lost {
    group_label: "Opportunities"
    label: "# Opportunities Closed Lost"
    type: sum
    sql: ${TABLE}.num_opportunities_closed_lost ;;
    description: "The number of opportunities that were Closed Lost, but Opportunity Close Date"
  }

  measure: closed_won_arr_forecast {
    group_label: "Revenue"
    label: "$ Closed Won ARR Forecast"
    type: sum
    sql: ${TABLE}.closed_won_arr_forecast ;;
    description: "The sum of ARR forecasts for all closed won opportunities"
    value_format_name: usd_0
  }

  measure: closed_lost_arr_forecast {
    group_label: "Revenue"
    label: "$ Closed Lost ARR Forecast"
    type: sum
    sql: ${TABLE}.closed_lost_arr_forecast ;;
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

  dimension: is_stage_date {
    type: yesno
    sql: ${date_granularity} = 'day'
      or ${date_granularity} = 'week' and ${activity_day_of_week_index} = 1
      or ${date_granularity} = 'month' and ${activity_day_of_month} = 1
      or ${date_granularity} = 'quarter' and ${activity_day_of_month} = 1 and month(${TABLE}.activity_date) in (1,4,7,10)
      or ${date_granularity} = 'year' and ${activity_day_of_year} = 1;;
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
    sql: case when ${is_stage_date} then${TABLE}.num_mutual_agreement_opportunities end ;;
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

  measure: eor_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.eor_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: eor_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.eor_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

  measure: ic_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.ic_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: ic_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.ic_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

  measure: gp_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.gp_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: gp_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.gp_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

  measure: shield_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.shield_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: shield_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.shield_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

  measure: us_payroll_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.us_payroll_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: us_payroll_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.us_payroll_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

  measure: peo_quantity {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.peo_quantity ;;
    description: "The sum of quantity for the product in question, for all opportunities"
  }

  measure: peo_total_price {
    group_label: "Product Quantity / Price"
    type: sum
    sql: ${TABLE}.peo_total_price ;;
    description: "The sum of unit price for the product in question, for all opportunities"
  }

#}

##################
#----MEASURES----#
##################



}
