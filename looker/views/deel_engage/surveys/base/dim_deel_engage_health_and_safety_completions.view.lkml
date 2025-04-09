view: dim_deel_engage_health_and_safety_completions {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_health_and_safety_completions
   -- if prod -- analytics.engage.dim_deel_engage_health_and_safety_completions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/27/25;;
## Updated date:03/27/25;;
## Description:'';;


##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      hris_organization_user_id,
      organization_id,
      label,
      text,
      assignable_type,
      assignable_id,
      journey_title,
      journey_description,
      created_at_date,
      updated_at_date,
      dim_deel_engage_companies.name
    ]
  }

#}

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key, primary key"
  }

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "HRIS organization ID of the user"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: text {
    type: string
    sql: ${TABLE}.text ;;
    description: "The question text"
  }

  dimension: label {
    type: string
    sql: ${TABLE}.label ;;
    description: ""
  }

  dimension: assignable_type {
    type: string
    sql: ${TABLE}.assignable_type ;;
    description: "Type of the object that is being assigned, such as a task or document"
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
    description: "Timestamp when the assignment record was created"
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
    description: "Timestamp when the assignment record was last updated"
  }

  dimension: assignable_id {
    type: string
    sql: ${TABLE}.assignable_id ;;
    description: "Unique identifier for the object that is being assigned"
  }

  dimension: journey_description {
    type: string
    sql: ${TABLE}.journey_description ;;
    description: "Description of the journey"
  }

  dimension: journey_title {
    type: string
    sql: ${TABLE}.journey_title ;;
    description: "Title of the journey"
  }

##################
#---MEASURES---#
##################

  measure: count {
    type: count
    drill_fields: [detail*]
    description: "unique key, primary key"
  }

  measure: count_distinct_workers_with_completions {
    type: count_distinct
    sql: ${TABLE}.hris_organization_user_id ;;
    drill_fields: [detail*]
    description: "Count of distinct workers that have completed and asked for a certificate"
  }


#}

}
