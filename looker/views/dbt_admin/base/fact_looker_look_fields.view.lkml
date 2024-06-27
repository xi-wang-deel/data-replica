view: fact_looker_look_fields {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_admin.fact_looker_look_fields
   -- if prod -- analytics.dbt_admin.fact_looker_look_fields
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/19/24;;
## Updated date:06/19/24;;
## Description:'This table stores which Looker fields are used to each look.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The unique identifier for each entry in the Looker query history."
  }

  dimension: look_id {
    hidden: yes
    type: number
    sql: ${TABLE}.look_id ;;
    description: "The ID of the Look associated with the dashboard element."
  }

  dimension: query_id {
    hidden: yes
    type: number
    sql: ${TABLE}.query_id ;;
    description: "The identifier for the specific query executed within Looker."
  }

  dimension: query_model {
    type: string
    sql: ${TABLE}.query_model ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The LookML model used in the query."
  }

  dimension: query_explore {
    type: string
    sql: ${TABLE}.query_explore ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ query_model._value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The Explore from which the query was run."
  }

  dimension: look_title {
    hidden: yes
    type: string
    sql: ${TABLE}.look_title ;;
    description: "Title of the Look."
  }

  dimension: query_fields {
    type: string
    sql: ${TABLE}.query_fields ;;
    description: "The fields that were queried."
  }

  dimension: field_usage_category {
    type: string
    sql: ${TABLE}.field_usage_category ;;
    description: "Custom fields to differentiate between filters and dimensions used/selected in the looker query"
  }

#}

}
