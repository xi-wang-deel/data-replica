view: fact_looker_dashboard_element_fields {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_admin.fact_looker_dashboard_element_fields
   -- if prod -- analytics.dbt_admin.fact_looker_dashboard_element_fields
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:' This model contains information about the fields used in each visual of Looker dashboards. It helps in understanding the utilization of different fields across various dashboards and visuals, enabling better data governance and optimization. ';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "Table Primary Key"
  }

  dimension: dashboard_id {
    type: string
    sql: ${TABLE}.dashboard_id ;;
    description: "The ID of the dashboard to which the element belongs."
  }

  dimension: dashboard_element_id {
    type: number
    sql: ${TABLE}.dashboard_element_id ;;
    description: "The unique ID of the dashboard element."
  }

  dimension: result_maker_query_id {
    type: number
    sql: ${TABLE}.result_maker_query_id ;;
    description: "The ID of the query for the result maker."
  }

  dimension: query_id {
    type: number
    sql: ${TABLE}.query_id ;;
    description: "The identifier for the specific query executed within Looker."
  }

  dimension: query_model {
    type: string
    sql: ${TABLE}.query_model ;;
    description: "The LookML model used in the query."
  }

  dimension: query_explore {
    type: string
    sql: ${TABLE}.query_explore ;;
    description: "The Explore from which the query was run."
  }

  dimension: element_title {
    type: string
    sql: ${TABLE}.element_title ;;
    description: "The title of the dashboard element."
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
