view: fact_deel_engage_tags {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_tags
   -- if prod -- analytics.engage.fact_deel_engage_tags
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:09/09/25;;
## Updated date:09/09/25;;
## Description:'';;

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      taggable_id,
      competency_category_id,
      created_by_hris_organization_user_id,
      tag_created_at_date,
      tag_assigned_at_date,
      taggable_type,
      tag_title
    ]
  }

#}



##################
#---DIMENSIONS---#
##################

#{

  dimension: tagging_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.tagging_id ;;
    description: "TBD"
  }

  dimension: taggable_id {
    type: string
    sql: ${TABLE}.taggable_id ;;
    description: "TBD"
  }

  dimension: competency_category_id {
    type: string
    sql: ${TABLE}.competency_category_id ;;
    description: "TBD"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "FK to hris_organization_users.id of the user who created the competency_category"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "OrganizationId of the company that owns this competency category"
  }

  dimension: tag_title {
    type: string
    sql: ${TABLE}.tag_title ;;
    description: "Title of the Competency Category"
  }

  dimension: taggable_type {
    type: string
    sql: ${TABLE}.taggable_type ;;
    description: "TBD"
  }

  dimension_group: tag_created_at {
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
    sql: ${TABLE}.tag_created_at ;;
    description: "Creation timestamp"
  }

  dimension_group: tag_assigned_at {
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
    sql: ${TABLE}.tag_assigned_at ;;
    description: "Creation timestamp"
  }

#}

##################
#---MEASURES---#
##################

#{
  measure: count_tag_categories {
    type: count_distinct
    drill_fields: [detail*]
    sql: ${TABLE}.competency_category_id ;;
    description: "count of tag categories"
  }

#{

  measure: count_tag_orgs {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "count of tag orgs"
  }

#}

}
