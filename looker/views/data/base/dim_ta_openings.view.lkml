view: dim_ta_openings {
  sql_table_name: 
   -- if dev -- dev_people_analytics.data_internal.dim_ta_openings
   -- if prod -- people_analytics.data_internal.dim_ta_openings
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:09/05/25;;
## Updated date:09/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: opening_id {
    type: string
    sql: ${TABLE}.opening_id ;;
    description: "A unique identifier for each job opening in the Applicant Tracking System (ATS)."
    group_label: "IDs"
  }

  dimension: hc_type {
    type: string
    sql: ${TABLE}.hc_type ;;
    description: "The type of headcount associated with the job opening (e.g., Net New, Backfill)."
    group_label: "Job Info"
  }

  dimension: job {
    type: string
    sql: ${TABLE}.job ;;
    description: "The title or name of the job associated with the opening."
    group_label: "Job Info"
  }

  dimension: head_of_department {
    type: string
    sql: ${TABLE}.head_of_department ;;
    description: "The name of the department head for this job opening."
    group_label: "People"
  }

  dimension: hiring_manager {
    type: string
    sql: ${TABLE}.hiring_manager ;;
    description: "The name of the hiring manager responsible for this job opening."
    group_label: "People"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "A description of the job opening."
    group_label: "Job Info"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The current status of the job opening (e.g., Open, Closed, Filled)."
    group_label: "Job Info"
  }

  dimension: team {
    type: string
    sql: ${TABLE}.team ;;
    description: "The name of the team or group to which this job opening belongs."
    group_label: "Job Info"
  }

  dimension: target_hire_month {
    type: string
    sql: ${TABLE}.target_hire_month ;;
    description: "The target month for hiring a candidate for this opening."
    group_label: "Job Info"
  }

  dimension: recruiter {
    type: string
    sql: ${TABLE}.recruiter ;;
    description: "The name of the recruiter assigned to this job opening."
    group_label: "People"
  }

  dimension_group: opened_at {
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
    sql: ${TABLE}.opened_at ;;
    description: "The date the job opening was created."
    group_label: "Dates"
  }

  dimension_group: inserted_at {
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
    sql: ${TABLE}.inserted_at ;;
    description: "The timestamp when this record was inserted into the table."
    group_label: "Dates"
  }

#}

}
