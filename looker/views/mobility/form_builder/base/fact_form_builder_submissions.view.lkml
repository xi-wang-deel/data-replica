view: fact_form_builder_submissions {
  sql_table_name:
   -- if dev -- dev_analytics.deel_form_builder.fact_form_builder_submissions
   -- if prod -- analytics.deel_form_builder.fact_form_builder_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/20/24;;
## Updated date:09/20/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submission_id {
    type: string
    sql: ${TABLE}.form_submission_id ;;
    description: "unique id for the record"
  }

  dimension: creator_profile_public_id {
    type: string
    sql: ${TABLE}.creator_profile_public_id ;;
    description: "public profile id of the record creator"
  }

  dimension: form_revision_id {
    type: string
    sql: ${TABLE}.form_revision_id ;;
    description: "unique id for the record"
  }

  dimension: organization_public_id {
    type: string
    sql: ${TABLE}.organization_public_id ;;
    description: "public organization id of the record creator"
  }

  dimension: form_id {
    type: string
    sql: ${TABLE}.form_id ;;
    description: "Unique Id for the record"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "record status"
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
    description: "timestamp of record creation"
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
    description: "timestamp of record last update"
  }

  measure: number_submissions {
    type: count_distinct
    sql: ${form_submission_id} ;;
    description: "number of submissions for forms"
    drill_fields: [form_submission_id, form_revision_id, creator_profile_public_id, created_at_date]
  }

#}

}
