view: dim_deel_engage_ai_creation {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ai_creation
   -- if prod -- analytics.engage.dim_deel_engage_ai_creation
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

  dimension: ai_creation_id {
    type: string
    sql: ${TABLE}.ai_creation_id ;;
    description: "A unique identifier for the AI creation"
  }

  dimension: ai_creatable_id {
    type: string
    sql: ${TABLE}.ai_creatable_id ;;
    description: "A unique identifier for the creatable entity linked to this AI creation"
  }

  dimension: ai_creatable_engage_id {
    type: number
    sql: ${TABLE}.ai_creatable_engage_id ;;
    description: "A unique identifier for the Zavvy system's version of the creatable entity"
  }

  dimension: ai_creation_request_id {
    type: string
    sql: ${TABLE}.ai_creation_request_id ;;
    description: "The ID of the original AI creation request associated with this AI creation"
  }

  dimension: requested_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.requested_by_hris_organization_user_id ;;
    description: "The ID of the HRIS organization user who requested the AI creation"
  }

  dimension: follow_up_to_ai_creation_request_id {
    type: string
    sql: ${TABLE}.follow_up_to_ai_creation_request_id ;;
    description: "The ID of a prior AI creation request, if this request follows up on a previous one"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "A unique identifier for the organization associated with the AI creation request"
  }

  dimension: ai_action_id {
    type: string
    sql: ${TABLE}.ai_action_id ;;
    description: "The ID of the action taken in response to the AI creation request"
  }

  dimension: ai_creatable_type {
    type: string
    sql: ${TABLE}.ai_creatable_type ;;
    description: "The type of AI creatable entity"
  }

  dimension: ai_creatable_request_type {
    type: string
    sql: ${TABLE}.ai_creatable_request_type ;;
    description: "The type of AI creatable entity requested"
  }

  dimension: status_slug {
    type: string
    sql: ${TABLE}.status_slug ;;
    description: "The status of the AI creation represented as a slug"
  }

  dimension_group: ai_creation_created_at {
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
    sql: ${TABLE}.ai_creation_created_at ;;
    description: "Timestamp when the AI creation was created"
  }

  dimension_group: ai_creation_updated_at {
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
    sql: ${TABLE}.ai_creation_updated_at ;;
    description: "Timestamp when the AI creation was last updated"
  }

  dimension_group: ai_creation_request_created_at {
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
    sql: ${TABLE}.ai_creation_request_created_at ;;
    description: "Timestamp when the AI creation request was created"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_ai_creation_id {
    type: count_distinct
    sql: ${TABLE}.ai_creation_id ;;
    description: "count of the AI record"
  }

  measure: count_ai_creation_request_id {
    type: count_distinct
    sql: ${TABLE}.ai_creation_request_id ;;
    description: "count of the AI creation request record"
  }
#}

}
