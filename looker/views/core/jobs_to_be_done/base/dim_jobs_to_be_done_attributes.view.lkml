
view: dim_jobs_to_be_done_attributes {
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_jobs_to_be_done_attributes
   -- if prod -- analytics.core.dim_jobs_to_be_done_attributes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:09/11/25;;
## Updated date:09/11/25;;
## Description:'';This model lists the attributes for various 'jobs to be done'. Each row represents a specific job, its start and end events for tracking, and associated business context, sourced from the raw attributes seed file.;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key made of job name, start event name and end event name"
  }

  dimension: job_name {
    type: string
    sql: ${TABLE}.job_name ;;
    description: "Primary key for the table and unique identifier for a specific 'job to be done'."
  }

  dimension: start_event {
    type: string
    sql: ${TABLE}.start_event ;;
    description: "The tracking event that marks the beginning of the user journey for this job."
  }

  dimension: end_event {
    type: string
    sql: ${TABLE}.end_event ;;
    description: "The tracking event that marks the successful completion of the user journey for this job."
  }

  dimension: time_limit_minutes {
    type: number
    sql: ${TABLE}.time_limit_minutes ;;
    description: "The expected maximum time in minutes for a user to complete the job."
  }

  dimension: vertical {
    type: string
    sql: ${TABLE}.vertical ;;
    description: "The business vertical or product area to which this job belongs."
  }

  dimension: team {
    type: string
    sql: ${TABLE}.team ;;
    description: "The internal team responsible for or associated with this job."
  }

  dimension: start_event_property_name {
    type: string
    sql: ${TABLE}.start_event_property_name ;;
    description: "The specific property name to filter the start event on (e.g., 'payment_method')."
  }

  dimension: start_event_property_values {
    type: string
    sql: ${TABLE}.start_event_property_values ;;
    description: "Comma-separated list of valid values for the start event property that qualify for this job."
  }

  dimension: end_event_property_name {
    type: string
    sql: ${TABLE}.end_event_property_name ;;
    description: "The specific property name to filter the end event on."
  }

  dimension: end_event_property_values {
    type: string
    sql: ${TABLE}.end_event_property_values ;;
    description: "Comma-separated list of valid values for the end event property that qualify for job completion."
  }

#}

}
