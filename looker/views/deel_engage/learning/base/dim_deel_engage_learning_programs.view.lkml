view: dim_deel_engage_learning_programs {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_learning_programs
   -- if prod -- analytics.engage.dim_deel_engage_learning_programs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:06/12/25;;
## Updated date:06/12/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
  }

  dimension: learning_program_id {
    type: string
    sql: ${TABLE}.learning_program_id ;;
    description: "Primary Key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Org ID of the program"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "Program title"
  }

  dimension: journey_id {
    type: string
    sql: ${TABLE}.journey_id ;;
    description: "The journey ID"
  }

  dimension: journey_title {
    type: string
    sql: ${TABLE}.journey_title ;;
    description: "The journey title"
  }

  dimension: position {
    type: number
    sql: ${TABLE}.position ;;
    description: "Position of the resource in the program"
  }

  dimension: is_completion_required {
    type: yesno
    sql: ${TABLE}.is_completion_required ;;
    description: "Is completion required for this resource"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "ID of the org user who created the program"
  }

  dimension: draft_for_id {
    type: string
    sql: ${TABLE}.draft_for_id ;;
    description: "ID of the program this is a draft of"
  }

  dimension: marked_as_deleted_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.marked_as_deleted_by_hris_organization_user_id ;;
    description: "Allow null value for marked_as_deleted_by_hris_organization_user_id column"
  }

  dimension: updated_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.updated_by_hris_organization_user_id ;;
    description: "ID of the org user who last updated the program"
  }

  dimension: is_time_based {
    type: yesno
    sql: ${TABLE}.is_time_based ;;
    description: "Should the LearningProgram assignment delivery be immediately or delayed"
  }

  dimension: is_self_enrollment_allowed {
    type: yesno
    sql: ${TABLE}.is_self_enrollment_allowed ;;
    description: "Are workers allowed to self enroll?"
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
    description: "Time of creation"
  }

  dimension_group: published_at {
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
    sql: ${TABLE}.published_at ;;
    description: "Datetime the program was published"
  }

  dimension_group: recently_edited_at {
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
    sql: ${TABLE}.recently_edited_at ;;
    description: "Datetime the draft was last edited"
  }

  dimension_group: archived_at {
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
    sql: ${TABLE}.archived_at ;;
    description: "Datetime the program was archived"
  }

  dimension_group: marked_as_deleted_at {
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
    sql: ${TABLE}.marked_as_deleted_at ;;
    description: "Datetime the program was deleted"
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
    description: "Time of last update"
  }

#}

##################
#---DIMENSIONS---#
##################


#}


  measure: count_learning_program {
    type: count_distinct
    sql: ${TABLE}.learning_program_id ;;
    description: "Count of Learning Programs"
  }

  measure: count_of_distinct_organization_id {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count of distinct organizations"
  }

  measure: count_of_learning_journeys {
    type: count_distinct
    sql: ${TABLE}.journey_id ;;
    description: "Count of learning journies"
  }

}
