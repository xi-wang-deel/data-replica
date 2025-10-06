view: credit_control_tags {
  sql_table_name:
   -- if dev -- dev_analytics.payments.credit_control_tags
   -- if prod -- analytics.payments.credit_control_tags
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 02/28/25
## Updated date: 02/28/25
## Description: Table containing credit control tags currently applied to organizations.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: tag_record_id {
    type: number
    hidden: yes
    sql: ${TABLE}.tag_record_id ;;
    description: "Primary key"
  }

  dimension: tag_id {
    type: string
    sql: ${TABLE}.tag_id ;;
    description: "Primary key. Joins with tag_id in stg_deel_credit_control__entity_credit_control_tags."
  }

  dimension: tagger_profile_id {
    type: number
    sql: ${TABLE}.tagger_profile_id ;;
    description: "Id of the profile who tagged the organization."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization the tag links to."
  }

  dimension: tag_key {
    type: string
    sql: ${TABLE}.tag_key ;;
    description: "Shortened string tag key, also used to identify tags."
  }

  dimension: tag_label {
    type: string
    sql: ${TABLE}.tag_label ;;
    description: "Human readable tag label."
  }

  dimension: screening_cadence_in_hours {
    type: string
    sql: ${TABLE}.screening_cadence_in_hours ;;
    description: "Shows in how many hours tag needs to be reviewed. If it's null it means we haven't set a screening cadence for the tag."
  }

  dimension_group: created {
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
    description: "Timestamp when the tag was created for an organization."
  }

  dimension_group: updated {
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
    description: "Timestamp when the tag was updated for an organization."
  }

#}

}
