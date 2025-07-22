view: dim_deel_engage_completions {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_completions
   -- if prod -- analytics.engage.dim_deel_engage_completions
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
#------SETS------#
##################

#{

  set: detail {
    fields: [
      completable_type,
      completable_id,
      percentage,
      created_at_date,
      updated_at_date,
      dim_deel_engage_companies.organization_id,
      dim_deel_engage_companies.company_name
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: completion_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.completion_id ;;
    description: "Primary Key"
  }

  dimension: completable_id {
    type: string
    sql: ${TABLE}.completable_id ;;
    description: "Polymorphic Deel model ID"
  }

  dimension: completion_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.completion_by_hris_organization_user_id ;;
    description: "ID of the Hris Organization user for the completion"
  }

  dimension: forced_completion_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.forced_completion_by_hris_organization_user_id ;;
    description: "ID of the Hris Organization user that force marked completion"
  }

  dimension: completable_type {
    type: string
    sql: ${TABLE}.completable_type ;;
    description: "Polymorphic Deel model name (e.g. “Task”, “Journey”, etc.)"
  }

  dimension: percentage {
    type: number
    sql: ${TABLE}.percentage ;;
    description: "Completion percentage of the journey task or item"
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
    description: "Auto generated creation timestamp"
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
    description: "Auto generated updated at timestamp"
  }

  dimension: user_organization_id {
    type: string
    sql: ${TABLE}.user_organization_id ;;
    description: "The completing user's organization ID"
  }

#}


##################
#---MEASURES---#
##################

  measure: count_completions {
    type: count_distinct
    sql: ${TABLE}.completion_id ;;
    description: "Count of completions"
  }

  measure: count_of_completable_id {
    type: count_distinct
    sql: ${TABLE}.completable_id ;;
    description: "count of completable IDs"
  }
#}

}
