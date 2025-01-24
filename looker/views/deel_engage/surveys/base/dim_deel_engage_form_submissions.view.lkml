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
## Created date:12/13/24;;
## Updated date:12/13/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submissions_id {
    type: number
    sql: ${TABLE}.form_submissions_id ;;
    description: "The unique indentifier for form submissions, primary key"
  }

  dimension: company_user_id {
    type: number
    sql: ${TABLE}.company_user_id ;;
    description: "The ID of the company user"
  }

  dimension: form_id {
    type: number
    sql: ${TABLE}.form_id ;;
    description: "The ID of the form"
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
    description: "The timestamp when the form was created"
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
    description: "The timestamp when the form was updated"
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
    description: "The timestamp when the form was submitted"
  }

#}

}
