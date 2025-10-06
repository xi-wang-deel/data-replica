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
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submission_scope_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.form_submission_scope_id ;;
    description: "The primary key, unique identifier, the ID of the form submission scope"
  }

  dimension: form_submission_id {
    type: string
    sql: ${TABLE}.form_submission_id ;;
    description: "The ID of the form submission"
  }

  dimension: scopeable_id {
    type: string
    sql: ${TABLE}.scopeable_id ;;
    description: "The scopeable ID"
  }

  dimension: scopeable_type_slug {
    type: string
    sql: ${TABLE}.scopeable_type_slug ;;
    description: ""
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

##################
#---MEASURES---#
##################

  measure: count_form_submission_scopes {
    type: count_distinct
    sql: ${TABLE}.form_submission_scope_id ;;
    description: "Count of the form submission scopes"
  }

  measure: count_form_submissions {
    type: count_distinct
    sql: ${TABLE}.form_submission_id ;;
    description: "Count of form submission"
  }

  measure: count_scopeables {
    type: count_distinct
    sql: ${TABLE}.scopeable_id ;;
    description: "Count of scopeable ID"
  }

#}

}
