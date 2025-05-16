view: dim_deel_engage_surveys {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_surveys
   -- if prod -- analytics.engage.dim_deel_engage_surveys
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

  dimension: survey_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.survey_id ;;
    description: "ID of survey"
  }

  dimension: versioned_survey_id {
    type: string
    sql: ${TABLE}.versioned_survey_id ;;
    description: "ID of versions survey"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization ID"
  }

  dimension: survey_title {
    type: string
    sql: ${TABLE}.survey_title ;;
    description: "Title of Survey"
  }

  dimension: survey_description {
    type: string
    sql: ${TABLE}.survey_description ;;
    description: "Description of Survey"
  }

  dimension: repetition_rrule_string {
    type: string
    sql: ${TABLE}.repetition_rrule_string ;;
    description: "Survey repetition rules"
  }

  dimension: answering_starts_rrule_string {
    type: string
    sql: ${TABLE}.answering_starts_rrule_string ;;
    description: "Survey answering rules"
  }

  dimension: submitting_deadline_rrule_string {
    type: string
    sql: ${TABLE}.submitting_deadline_rrule_string ;;
    description: "Survey submission rules"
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
    description: "Survey published timestamp"
  }

  dimension_group: last_edit_at {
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
    sql: ${TABLE}.last_edit_at ;;
    description: "Survey last edit timestamp"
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
    description: "Survey created timestamp"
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
    description: "Survey updated timestamp"
  }

  dimension_group: closed_at {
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
    sql: ${TABLE}.closed_at ;;
    description: "Survey closed timestamp"
  }

  dimension_group: due_at {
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
    sql: ${TABLE}.due_at ;;
    description: "Survey due date timestamp"
  }

  dimension: survey_type {
    type: string
    sql: ${TABLE}.survey_type ;;
    description: "Slug representing the entity of the record, such as “Survey”, “Template”, etc."
  }


##################
#---MEASURES---#
##################

  measure: count_surveys {
    type: count_distinct
    sql: ${TABLE}.survey_id ;;
    description: "Count of surveys"
  }

  measure: count_versioned_surveys {
    type: count_distinct
    sql: ${TABLE}.versioned_survey_id ;;
    description: "Count of versioned surveys"
  }

  measure: count_orgs_with_surveys {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count of deel orgs with surveys"
  }

#}

}
