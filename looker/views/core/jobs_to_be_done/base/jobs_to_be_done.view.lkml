view: jobs_to_be_done {
  sql_table_name:
   -- if dev -- dev_analytics.core.jobs_to_be_done
   -- if prod -- analytics.core.jobs_to_be_done
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:09/10/25;;
## Updated date:09/10/25;;
## Description:'The model is used to define and track user journey completion metrics by mapping start and end events with their corresponding properties. It supports business analysis of user job completion rates and timing across different verticals and teams.
##        Key use cases:
##        - Tracking user journey completion rates
##        - Measuring time-to-completion for specific tasks
##        - Analyzing task success rates across different teams and verticals';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key for the table, uniquely identifying a single attempt by a user to complete a specific job. Made of job title, start_time and user_uuid."
  }

  dimension: user_uuid {
    type: string
    sql: ${TABLE}.user_uuid ;;
    description: "The unique identifier for the user performing the job."
  }

  dimension: job_name {
    type: string
    sql: ${TABLE}.job_name ;;
    description: "Primary key for the table and unique identifier for a specific 'job to be done'."
  }

  dimension_group: reporting_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "The date portion of the start time, used for daily aggregation and reporting."
  }

  dimension_group: start_time {
    type: time
    timeframes: [
      time
    ]
    sql: ${TABLE}.start_time ;;
    description: "The timestamp marking the beginning of the user's attempt to complete the job."
  }

  dimension_group: end_time {
    type: time
    timeframes: [
      time
    ]
    sql: ${TABLE}.end_time ;;
    description: "The timestamp marking the successful completion of the job. This field is null if the job was not completed within the defined time limit."
  }

  dimension: time_seconds_to_completion {
    type: number
    sql: ${TABLE}.time_seconds_to_completion ;;
    description: "The total time in seconds it took for the user to complete the job, measured from start_time to end_time."
  }

  dimension: time_minutes_to_completion {
    type: number
    sql: ${TABLE}.time_minutes_to_completion ;;
    description: "The total time in minutes it took for the user to complete the job, measured from start_time to end_time."
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: "A boolean flag that is true if the job was successfully completed and false otherwise."
  }

#}

}
