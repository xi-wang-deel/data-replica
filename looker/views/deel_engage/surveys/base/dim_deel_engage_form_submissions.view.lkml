view: dim_deel_engage_form_submissions {
  sql_table_name:
     -- if dev -- dev_analytics.engage.dim_deel_engage_form_submissions
     -- if prod -- analytics.engage.dim_deel_engage_form_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submission_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.form_submission_id ;;
    description: "Primary Key"
  }

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "ID of Hris Organization User who submitted the form"
  }

  dimension: form_id {
    type: string
    sql: ${TABLE}.form_id ;;
    description: "ID of the Form this submission belongs to"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Record creation timestamp"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Record updated timestamp"
  }

  dimension_group: submitted_at {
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
    sql: ${TABLE}.submitted_at ;;
    description: "Timestamp when the form was submitted by the Hris Organization User"
  }

##################
#---MEASURES---#
##################

  measure: count_form_submission_id {
    type: count_distinct
    sql: ${TABLE}.form_submission_id ;;
    description: "Count of form submissions"
  }


  measure: count_form_id {
    type: count_distinct
    sql: ${TABLE}.form_id ;;
    description: "Count of the Form this submission belongs to"
  }

#}

}
