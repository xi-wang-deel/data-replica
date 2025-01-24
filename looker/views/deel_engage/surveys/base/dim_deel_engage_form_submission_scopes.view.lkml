view: dim_deel_engage_form_submission_scopes {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_form_submission_scopes
   -- if prod -- analytics.engage.dim_deel_engage_form_submission_scopes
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

  dimension: form_submission_scope_id {
    type: number
    sql: ${TABLE}.form_submission_scope_id ;;
    description: "The primary key, unique identifier, the ID of the form submission scope"
  }

  dimension: form_submission_id {
    type: number
    sql: ${TABLE}.form_submission_id ;;
    description: "The ID of the form submission"
  }

  dimension: scopeable_id {
    type: string
    sql: ${TABLE}.scopeable_id ;;
    description: "The scopeable ID"
  }

  dimension: scopeable_type {
    type: string
    sql: ${TABLE}.scopeable_type ;;
    description: "The scopeable type"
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
    description: "The primary key, unique identifier, the ID of the form submission scope"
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
    description: "The primary key, unique identifier, the ID of the form submission scope"
  }

#}

}
