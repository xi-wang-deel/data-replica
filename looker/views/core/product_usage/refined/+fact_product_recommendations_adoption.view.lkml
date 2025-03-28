include: "../base/fact_product_recommendations_adoption.view.lkml"
view: +fact_product_recommendations_adoption {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:20/03/2025;;
## Updated date:20/03/2025;;
## Description: This is refined view for dim_ba_benefit_providers_per_country.


##################
#---PARAMETERS---#
##################

#{

  parameter: selected_recommendation_channel {
    label: "Parameter: Selected Recommendation Channel"
    allowed_value: {label: "Recommendation Engine" value: "recommendation_engine"}
    allowed_value: {label: "Marketing Banners" value: "marketing_banners"}
    allowed_value: {label: "Widget: Solutions Tailored (Golden Deel)" value: "widget_solutions_tailored"}
    description: "Select one recommendation channel to filter metrics"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: recommendation_channel_filter {
    type: yesno
    hidden: yes
    sql: ${recommendation_channel} = {% parameter selected_recommendation_channel %} ;;
  }

  dimension: days_to_conversion {
    type: number
    sql: datediff('day', ${first_recommendation_date}, ${adoption_date}) ;;
    description: "Number of days between first recommendation and adoption."
  }

  dimension: months_to_conversion {
    type: number
    sql: datediff('month', ${first_recommendation_date}, ${adoption_date}) ;;
    description: "Number of months between first recommendation and adoption."
  }

  dimension: user_interaction_type {
    type: string
    sql: case when {% parameter selected_recommendation_channel %} = 'display' then 1 ;;
    description: "Flag (T/F) indicating whether given recommendation cycle had an impression (was displayed and viewed by user)."
  }

  dimension: has_click {
    type: yesno
    sql: iff(${click_count} > 0, true, false) ;;
    description: "Flag (T/F) indicating whether given recommendation cycle had a click (was displayed and clicked by user)."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_recommendations {
    type: count_distinct
    label: "Count Recommendation Cycles"
    sql: ${unique_key} ;;
    description: "Total number of recommendations."
    filters: [recommendation_channel_filter: "yes"]
  }

  measure: count_recommendation_with_clicks {
    type: count_distinct
    label: "Count Recommendation Cycles with clicks"
    sql: ${unique_key} ;;
    description: "Total number of recommendations."
    filters: [recommendation_channel_filter: "yes", has_click: "yes"]
  }

  measure: count_successful {
    type: count_distinct
    label: "Count Successful Recommendation Cycles"
    sql: ${unique_key} ;;
    description: "Count of successful recommendations (converted to adoption)."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes"]
  }

  measure: count_not_successful {
    type: count_distinct
    label: "Count Not Successful Recommendation Cycles"
    sql: ${unique_key} ;;
    description: "Count of unsuccessful recommendations."
    filters: [recommendation_channel_filter: "yes", was_successfull: "no"]
  }

  measure: pct_overall_success_rate {
    type: number
    label: "% Overall Success Rate"
    sql: ${count_successful} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of recommendations that converted to adoption."
  }

  measure: pct_click_rate {
    type: number
    label: "% Click Rate"
    sql: ${count_recommendation_with_clicks} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of recommendations that had a click event."
  }

  measure: avg_days_to_conversion {
    type: average
    sql: datediff('day', ${first_recommendation_date}, ${adoption_date}) ;;
    description: "Average days from recommendation to adoption."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes"]
  }

  measure: median_days_to_conversion {
    type: median
    sql: datediff('day', ${first_recommendation_date}, ${adoption_date}) ;;
    description: "Median days from recommendation to adoption."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes"]
  }

  measure: sum_total_revenue_in_usd {
    type: sum
    sql: ${total_revenue_in_usd} ;;
    value_format_name: usd
    description: "Total revenue in USD that is collected for this feature per each organization. The sum is calculated for the period between the date of adoption to current date for the 1st successfull adoption cycle."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes"]
  }

  measure: count_successful_cumulative_1w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 1 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=7"]
  }

  measure: count_successful_cumulative_2w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 2 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=14"]
  }

  measure: count_successful_cumulative_3w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 3 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=21"]
  }

  measure: count_successful_cumulative_4w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 4 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=28"]
  }

  measure: count_successful_cumulative_5w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 5 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=35"]
  }

  measure: count_successful_cumulative_6w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 6 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=42"]
  }

  measure: count_successful_cumulative_7w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 7 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=49"]
  }

  measure: count_successful_cumulative_8w {
    type: count_distinct
    group_label: "Cohort cumulative counts"
    sql: ${unique_key} ;;
    description: "Conversion rate within 8 week."
    filters: [recommendation_channel_filter: "yes", was_successfull: "yes", days_to_conversion: "<=56"]
  }

  measure: pct_cohort_success_rate_cumulative_1w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 1 week"
    sql: ${count_successful_cumulative_1w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 1 week."
  }

  measure: pct_cohort_success_rate_cumulative_2w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 2 weeks"
    sql: ${count_successful_cumulative_2w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 2 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_3w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 3 weeks"
    sql: ${count_successful_cumulative_3w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 3 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_4w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 4 weeks"
    sql: ${count_successful_cumulative_4w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 4 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_5w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 5 weeks"
    sql: ${count_successful_cumulative_5w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 5 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_6w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 6 weeks"
    sql: ${count_successful_cumulative_6w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 6 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_7w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 7 weeks"
    sql: ${count_successful_cumulative_7w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 7 weeks."
  }

  measure: pct_cohort_success_rate_cumulative_8w {
    type: number
    group_label: "Cohort cumulative success rates"
    label: "% Cohort Success Rate Cumulative 8 weeks"
    sql: ${count_successful_cumulative_8w} / nullif(${count_recommendations}, 0) ;;
    value_format_name: percent_1
    description: "Conversion rate within 8 weeks."
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
