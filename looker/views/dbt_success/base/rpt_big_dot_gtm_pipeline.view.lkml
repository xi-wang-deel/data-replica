view: rpt_big_dot_gtm_pipeline {
  sql_table_name: dbt_success.rpt_big_dot_gtm_pipeline ;;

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
      course_progress,
      final_score,
      enrollment_date,
      sum_calls,
      sum_call_tracker,
      sum_phrase,
      sum_opportunities_won,
      sum_opportunities_total,
      pct_opportunities_won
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

  dimension: count_call_tracker {
    hidden: yes
    type: number
    sql: ${TABLE}.count_call_tracker ;;
    description: "Count of call tracker word usage (all phrases)"
  }

  dimension: count_phrase {
    hidden: yes
    type: number
    sql: ${TABLE}.count_phrase ;;
    description: "Count of phrases usage"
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
    description: "Ration of BigDOT courses complete / total BigDOT courses"
    type: number
    value_format_name: percent_2
    sql:  ${count_courses_complete} / nullif(${count_courses}, 0) ;;
    drill_fields: [detail*]
  }

  measure: sum_calls {
    group_label: "Call Measures"
    description: "Sum of calls associated with calls that had a keyword from one of our BigDOT courses. Note, this only accounts for calls started on or after the course enrollment date."
    type: sum
    sql: ${TABLE}.count_calls ;;
    drill_fields: [detail*]
  }

  measure: sum_call_tracker {
    group_label: "Call Measures"
    description: "TBD"
    type: sum
    sql: ${TABLE}.count_call_tracker ;;
    drill_fields: [detail*]
  }

  measure: sum_phrase {
    group_label: "Call Measures"
    type: sum
    sql: ${TABLE}.count_phrase ;;
    description: "TBD"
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

#}

}
