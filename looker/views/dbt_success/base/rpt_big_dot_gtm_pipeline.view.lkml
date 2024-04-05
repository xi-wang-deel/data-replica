view: rpt_big_dot_gtm_pipeline {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.rpt_big_dot_gtm_pipeline
    -- if prod -- analytics.dbt_success.rpt_big_dot_gtm_pipeline
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/04/23;;
## Updated date:11/04/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      unique_course_id,
      user_email_address,
      course_name,
      course_enrollment_status,
      keyword,
      product,
      course_progress,
      final_score,
      enrollment_date,
      completion_date,
      is_course_required,
      sum_calls,
      sum_calls_with_call_tracker,
      pct_calls_with_call_tracker,
      sum_opportunities_total_with_call_tracker,
      sum_opportunities_won_with_call_tracker,
      pct_opportunities_won_with_call_tracker,
      sum_opportunities_with_product_match,
      sum_opportunities_won_with_product_match,
      pct_opportunities_won_with_product_match
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_course_id {
    group_label: "Course Dimensions"
    type: number
    sql: ${TABLE}.unique_course_id ;;
    description: "Unique identifier for the BigDot course, representing a row in the source googlesheet"
  }

  dimension: user_email_address {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_email_address ;;
    description: "Email address for the Deel employee attending the course"
  }

  dimension: user_segment {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_segment ;;
    description: "User's segment entered in BigDOT dataset"
  }

  dimension: region {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.region ;;
    description: "User's region entered in BigDOT dataset"
  }

  dimension: direct_manager {
    group_label: "Manager Dimensions"
    type: string
    sql: ${TABLE}.direct_manager ;;
    description: "Name of the user's manager"
  }

  dimension: manager_email {
    group_label: "Manager Dimensions"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Email of the user's manager"
  }

  dimension: course_name {
    group_label: "Course Dimensions"
    type: string
    sql: ${TABLE}.course_name ;;
    description: "Name of BigDot course"
  }

  dimension: course_enrollment_status {
    group_label: "Course Dimensions"
    type: string
    sql: ${TABLE}.course_enrollment_status ;;
    description: "Status of the course, ex. completed, enrolled, suspended, in progress"
  }

  dimension: keyword {
    group_label: "Course Dimensions"
    type: string
    sql: ${TABLE}.keyword ;;
    description: "Keyword from the BigDot course topic"
  }

  dimension: product {
    group_label: "Course Dimensions"
    type: string
    sql: ${TABLE}.product ;;
    description: "Product Codes associated with the BigDOT course"
  }

  dimension: final_score {
    group_label: "Course Dimensions"
    type: number
    sql: ${TABLE}.final_score ;;
    description: "Final score recorded for BigDot course"
  }

  dimension: course_progress {
    group_label: "Course Dimensions"
    type: number
    sql: ${TABLE}.course_progress ;;
    description: "Progress recorded for BigDot course, 0 - 100"
  }

  dimension: training_material_time {
    group_label: "Course Dimensions"
    type: number
    sql: ${TABLE}.training_material_time ;;
    description: "Time spent on the BigDot course"
  }

  dimension: count_calls {
    hidden: yes
    type: number
    sql: ${TABLE}.count_calls ;;
    description: "Number of calls started AFTER the course enrollment date"
  }

  dimension: count_calls_with_call_tracker {
    hidden: yes
    type: number
    sql: ${TABLE}.count_calls_with_call_tracker ;;
    description: "Count of cals with the count call tracker value above 0"
  }

  dimension: count_opportunities_total {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_total ;;
    description: "Count of opportunities associated with the call records"
  }

  dimension: count_opportunities_won {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_won ;;
    description: "Count of WON opportunities associated with the call record"
  }

  dimension: count_opportunities_won_with_call_tracker {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_won_with_call_tracker ;;
    description: "Count of WON opportunities associated with a call record that has a call tracker count above 0"
  }

  dimension: count_opportunities_total_with_call_tracker {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_total_with_call_tracker ;;
    description: "Count of total opportunities associated with a call that has a call tracker count above 0"
  }

  dimension: count_opportunities_with_product_match {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_with_product_match ;;
    description: "Count of total opportunities associated with a BigDOT course Product Code - pulled from the opp line item"
  }

  dimension: count_opportunities_won_with_product_match {
    hidden: yes
    type: number
    sql: ${TABLE}.count_opportunities_won_with_product_match ;;
    description: "Count of WON opportunities associated with a BigDOT course Product Code - pulled from the opp line item"
  }

  dimension: is_course_required {
    group_label: "Course Dimensions"
    type: yesno
    sql: ${TABLE}.is_course_required ;;
    description: "True/ False: Is this course required for this user’s segment?"
  }

  dimension: is_course_completed {
    group_label: "Course Dimensions"
    type: yesno
    sql: ${TABLE}.is_course_completed ;;
    description: "True/ False: Does the course have a completion date present?"
  }

  dimension: enrollment_date {
    group_label: "Course Dates"
    type: date
    sql: ${TABLE}.enrollment_date ;;
    description: "Date that the user enrolled in the BigDot course"
  }

  dimension: completion_date {
    group_label: "Course Dates"
    type: date
    sql: ${TABLE}.completion_date ;;
    description: "Date that the user completed in the BigDot course"
  }

  dimension: course_first_access_date {
    group_label: "Course Dates"
    type: date
    sql: ${TABLE}.course_first_access_date ;;
    description: "Date that the user first accessed the BigDot course"
  }

  dimension: course_last_access_date {
    group_label: "Course Dates"
    type: date
    sql: ${TABLE}.course_last_access_date ;;
    description: "Date that the user last accessed the BigDot course"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_courses {
    group_label: "Course Measures"
    description: "Count of BigDOT courses"
    type: count
    drill_fields: [detail*]
  }

  measure: count_courses_complete {
    group_label: "Course Measures"
    description: "Count of BigDOT courses where the completion date is present"
    type: count
    filters: [is_course_completed: "yes"]
    drill_fields: [detail*]
  }

  measure: count_courses_incomplete {
    group_label: "Course Measures"
    description: "Count of BigDOT courses where the completion date is NOT present"
    type: count
    filters: [is_course_completed: "no"]
    drill_fields: [detail*]
  }

  measure: pct_courses_complete {
    group_label: "Course Measures"
    description: "Ratio of BigDOT courses complete / total BigDOT courses"
    type: number
    value_format_name: percent_2
    sql:  ${count_courses_complete} / nullif(${count_courses}, 0) ;;
    drill_fields: [detail*]
  }

  measure: count_required_courses {
    group_label: "Course Measures"
    description: "Count of BigDOT required courses"
    type: count
    filters: [is_course_required: "yes"]
    drill_fields: [detail*]
  }

  measure: count_required_courses_complete {
    group_label: "Course Measures"
    description: "Count of BigDOT required courses where the completion date is present"
    type: count
    filters: [is_course_completed: "yes", is_course_required: "yes"]
    drill_fields: [detail*]
  }

  measure: count_required_courses_incomplete {
    group_label: "Course Measures"
    description: "Count of BigDOT required courses where the completion date is NOT present"
    type: count
    filters: [is_course_completed: "no", is_course_required: "yes"]
    drill_fields: [detail*]
  }

  measure: pct_required_courses_complete {
    group_label: "Course Measures"
    description: "Ratio of BigDOT required courses complete / total BigDOT required courses"
    type: number
    value_format_name: percent_2
    sql:  ${count_required_courses_complete} / nullif(${count_required_courses}, 0) ;;
    drill_fields: [detail*]
  }

  measure: sum_calls {
    group_label: "Call Measures"
    description: "Sum of calls associated with calls that had a keyword from one of our BigDOT courses. Note, this only accounts for calls started on or after the course enrollment date."
    type: sum
    sql: ${TABLE}.count_calls ;;
    drill_fields: [detail*]
  }

  measure: sum_calls_with_call_tracker {
    group_label: "Call Measures"
    description: "Sum of calls where the count of call tracker is greater than 0"
    type: sum
    sql: ${TABLE}.count_calls_with_call_tracker ;;
    drill_fields: [detail*]
  }

  measure: pct_calls_with_call_tracker {
    group_label: "Call Measures"
    description: "Rate of calls that had a call tracker count above 0"
    type: number
    value_format_name: percent_2
    sql:  ${sum_calls_with_call_tracker} / nullif(${sum_calls}, 0) ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_total {
    group_label: "Opportunity Measures"
    description: "Sum of opportunities that are associated to the call through the call object"
    type: sum
    sql: ${TABLE}.count_opportunities_total ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_won {
    group_label: "Opportunity Measures"
    description: "Sum of associated opportunities with an is_won value of TRUE"
    type: sum
    sql: ${TABLE}.count_opportunities_won ;;
    drill_fields: [detail*]
  }

  measure: pct_opportunities_won {
    group_label: "Opportunity Measures"
    description: "Rate of opportunities won out of total oppurtunities associated with calls tied to courses"
    type: number
    value_format_name: percent_2
    sql:  ${sum_opportunities_won} / nullif(${sum_opportunities_total}, 0) ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_total_with_call_tracker {
    group_label: "Opportunity Measures"
    description: "Sum of opportunities that are associated to the call and have a call tracker used"
    type: sum
    sql: ${TABLE}.count_opportunities_total_with_call_tracker ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_won_with_call_tracker {
    group_label: "Opportunity Measures"
    description: "Sum of associated opportunities with an is_won value of TRUE; only for calls with a call tracker used"
    type: sum
    sql: ${TABLE}.count_opportunities_won_with_call_tracker ;;
    drill_fields: [detail*]
  }

  measure: pct_opportunities_won_with_call_tracker {
    group_label: "Opportunity Measures"
    description: "Rate of opportunities won out of total oppurtunities in which a call tracker was used"
    type: number
    value_format_name: percent_2
    sql:  ${sum_opportunities_won_with_call_tracker} / nullif(${sum_opportunities_total_with_call_tracker}, 0) ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_with_product_match {
    group_label: "Opportunity Measures"
    description: "Sum of total opportunities associated with a BigDOT course Product Code - pulled from the opp line item"
    type: sum
    sql: ${TABLE}.count_opportunities_with_product_match ;;
    drill_fields: [detail*]
  }

  measure: sum_opportunities_won_with_product_match {
    group_label: "Opportunity Measures"
    description: "Sum of associated opportunities with an is_won value of TRUE; only for opps with line items match a Product Code to the course"
    type: sum
    sql: ${TABLE}.count_opportunities_won_with_product_match ;;
    drill_fields: [detail*]
  }

  measure: pct_opportunities_won_with_product_match {
    group_label: "Opportunity Measures"
    description: "Rate of opportunities won out of total oppurtunities in which the opp line items had a matching Product Code to the course"
    type: number
    value_format_name: percent_2
    sql:  ${sum_opportunities_won_with_product_match} / nullif(${sum_opportunities_with_product_match}, 0) ;;
    drill_fields: [detail*]
  }


#}

}
