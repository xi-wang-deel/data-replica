view: dim_deel_engage_survey_submissions {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_survey_submissions
   -- if prod -- analytics.engage.dim_deel_engage_survey_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/06/24;;
## Updated date:12/06/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: submission_id {
    type: string
    sql: ${TABLE}.submission_id ;;
    description: "The ID of the survey submission"
  }

  dimension: survey_id {
    type: string
    sql: ${TABLE}.survey_id ;;
    description: ""
  }

  dimension: assignment_id {
    type: string
    sql: ${TABLE}.assignment_id ;;
    description: "Unique identifier for the assignment"
  }

  dimension: submitted_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.submitted_by_hris_organization_user_id ;;
    description: "The HRIS organization user id of the user that submitted of the survey"
  }

  dimension_group: submitted {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.submitted_date ;;
    description: "The timestamp when the survey submission was submitted"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_date ;;
    description: "The timestamp when the survey submission was updated"
  }

  dimension_group: created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "The timestamp when the survey submission was created"
  }

##################
#---MEASURES---#
##################

  measure: count_survey_submissions {
    type: count_distinct
    sql: ${TABLE}.submission_id ;;
    description: "Count of survey submissions"
  }

#}

}
