view: fact_form_builder_forms {
  sql_table_name:
   -- if dev -- dev_analytics.deel_form_builder.fact_form_builder_forms
   -- if prod -- analytics.deel_form_builder.fact_form_builder_forms
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/17/24;;
## Updated date:09/17/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.form_id ;;
    description: "Unique Id for the record"
  }

  dimension: created_by {
    type: string
    sql: ${TABLE}.created_by ;;
    description: "Generated full name of the worker"
  }

  dimension: creator_profile_public_id {
    type: string
    sql: ${TABLE}.creator_profile_public_id ;;
    description: "public profile id of the form creator"
  }

  dimension: organization_public_id {
    type: string
    sql: ${TABLE}.organization_public_id ;;
    description: "public organization id of the form creator"
  }

  dimension: has_revision {
    type: yesno
    sql: ${TABLE}.has_revision ;;
    description: "boolean for the form having a revision or not"
  }

  dimension: number_revisions {
    type: number
    sql: ${TABLE}.number_revisions ;;
    description: "number of revisions performed on the form"
  }

  dimension: has_submission {
    type: yesno
    sql: ${TABLE}.has_submission ;;
    description: "boolean for the form having a submission or not"
  }

  dimension: number_submissions {
    type: number
    sql: ${TABLE}.number_submissions ;;
    description: "number of submissions performed on the form"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "record status including deleted and active forms"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "record name"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "record description"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "record deel product"
  }

  dimension: creator_user_type {
    type: string
    sql: ${TABLE}.creator_user_type ;;
    description: "user type of the form creator"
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

#}

}
