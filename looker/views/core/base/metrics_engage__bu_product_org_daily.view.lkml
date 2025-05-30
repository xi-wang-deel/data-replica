view: metrics_engage__bu_product_org_daily {
  sql_table_name:
    -- if dev -- dev_analytics.core.metrics_engage__bu_product_org_daily
    -- if prod -- analytics.core.metrics_engage__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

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
    description: "Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Day that the organization's engage activity occurred"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

  dimension: business_unit {
    group_label: "Core Metrics"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "The business unit to which the organization belongs"
  }

  dimension: primary_product_code {
    group_label: "Core Metrics"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)"
  }

  dimension: engage_performance_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_performance_status ;;
    description: "The status of the Deel Engage Performance product for the organization"
  }

  dimension: engage_career_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_career_status ;;
    description: "The status of the Deel Engage Career product for the organization"
  }

  dimension: engage_learning_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_learning_status ;;
    description: "The status of the Deel Engage Learning product for the organization"
  }

  dimension: engage_survey_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_survey_status ;;
    description: "The status of the Deel Engage Survey product for the organization"
  }

  dimension: is_deel_engage_enabled {
    group_label: "Core Metrics"
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Indicates whether the Deel Engage product is enabled for the organization"
  }

  dimension: count_career_assignments {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_assignments ;;
    description: "The number of career assignments associated with the organization"
  }

  dimension: count_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_paths ;;
    description: "The number of career paths defined for the organization"
  }

  dimension: count_ai_created_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_ai_created_career_paths ;;
    description: "The number of AI-created career paths for the organization"
  }

  dimension: count_career_frameworks {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_frameworks ;;
    description: "The number of career frameworks available for the organization"
  }

  dimension: count_career_competencies {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_competencies ;;
    description: "The number of competencies defined (including competency levels, role cards, tags, journeys, events, certificates, and other related entities)"
  }

  dimension: count_career_career_level_resources {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_career_level_resources ;;
    description: "The number of career level resource created"
  }

  dimension: count_learning_journeys {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_learning_journeys ;;
    description: "The number of learning journeys created"
  }

  dimension: count_learning_journeys_ai_generated {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_learning_journeys_ai_generated ;;
    description: "The number of learning journeys created with AI"
  }

  dimension: count_performance_feedback_cycle_reports {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_feedback_cycle_reports ;;
    description: "The number of Performance review cycle reports"
  }

  dimension: count_performance_feedback_cycles {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_feedback_cycles ;;
    description: "The number of performance review cycles"
  }

  dimension: count_performance_goals {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_goals ;;
    description: "The number pf performance goals"
  }

  dimension: count_performance_goal_reports {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_goal_reports ;;
    description: "The number of performance goal reports"
  }

  dimension: count_surveys {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys ;;
    description: "The number of surveys created by the organization"
  }

  dimension: count_surveys_with_descriptions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys_with_descriptions ;;
    description: "The number of surveys with a description created by the organization"
  }

  dimension: count_surveys_with_attachments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys_with_attachments ;;
    description: "The number of surveys with a file or url attachment created by the organization"
  }

  dimension: count_survey_submissions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_survey_submissions ;;
    description: "The number of survey submissions created"
  }

  dimension: count_total_assignments {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_total_assignments ;;
    description: "The total number of assignments associated with the organization"
  }

  dimension: count_goal_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_goal_assignments ;;
    description: "The number of goal assignments associated with the organization"
  }

  dimension: count_journey_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_journey_assignments ;;
    description: "The number of journey assignments associated with the organization"
  }

  dimension: count_survey_assignments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_survey_assignments ;;
    description: "The number of survey assignments associated with the organization"
  }

  dimension: count_review_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_review_assignments ;;
    description: "The number of review assignments associated with the organization"
  }

  dimension: total_active_worker_users_count {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.total_active_worker_users_count ;;
    description: "The total number of active workers within Deel Engage"
  }

  dimension: pricing_plan_fee {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "The pricing for Deel Engage in dollars"
  }

  dimension: minimum_seats {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.minimum_seats ;;
    description: "The minimum seats agreed by the organisation for the Deel Engage contract"
  }

  dimension: invoiced_users {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.invoiced_users ;;
    description: "The number of users that the organisation will be billed for in the invoice month"
  }

  dimension: invoice_month {
    group_label: "Core Metrics"
    type: string
    sql: ${TABLE}.invoice_month ;;
    description: "The invoice month on a given date"
  }


 ###### ###### ###### ######
###### MEASURES ######
 ###### ###### ###### ######

  measure: count_organization_id {
    group_label: "Core Metrics"
    group_item_label: "Count of distinct organization id"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

#}

}
