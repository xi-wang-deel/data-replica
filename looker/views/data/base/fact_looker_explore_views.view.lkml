view: fact_looker_explore_views {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_looker_explore_views
   -- if prod -- analytics.data_internal.fact_looker_explore_views
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:' This model stores the mapping between active explores & the views its using. ';;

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

  dimension: model_name {
    hidden: yes
    type: string
    sql: ${TABLE}.model_name ;;
    description: "This field specifies the name of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source."
  }

  dimension: explore_name {
    hidden: yes
    type: string
    sql: ${TABLE}.explore_name ;;
    description: "This field indicates the technical name of the Looker explore. It is used internally within Looker to reference the explore in LookML and other configurations. The name should follow consistent naming conventions to ensure clarity and ease of use."
  }

  dimension: view_name {
    type: string
    sql: ${TABLE}.view_name ;;
    html: <a href="https://deel.cloud.looker.com{{ field_view_lookml_link._value  }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the new view name assigned to the table in the join."
  }

  dimension: view_original_name {
    type: string
    sql: ${TABLE}.view_original_name ;;
    html: <a href="https://deel.cloud.looker.com{{ field_view_lookml_link._value  }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the original view from which the field is derived."
  }

  dimension: view_label {
    type: string
    sql: ${TABLE}.view_label ;;
    html: <a href="https://deel.cloud.looker.com{{ field_view_lookml_link._value  }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Represents the label or display name of the view to which the Looker field belongs. View labels provide a human-readable identifier for views within Looker."
  }

  dimension: view_category {
    type: string
    sql: ${TABLE}.view_category ;;
    description: "Custom category used to indicate whether the view is the main explore source or a joined view."
  }

  dimension: relationship {
    type: string
    sql: ${TABLE}.relationship ;;
    description: "Relationship type: many_to_one, one_to_one, one_to_many, many_to_many."
  }

  dimension: sql_on {
    type: string
    sql: ${TABLE}.sql_on ;;
    description: "SQL ON expression describing the join condition."
  }

  dimension: join_type {
    type: string
    sql: ${TABLE}.join_type ;;
    description: "The join type: left_outer, full_outer, inner, or cross."
  }

  dimension: filtered_fields {
    type: string
    sql: ${TABLE}.filtered_fields ;;
    description: "Fields of the joined view to pull into this explore."
  }

  dimension: field_view_lookml_directory {
    hidden: yes
    type: string
    sql: ${TABLE}.field_view_lookml_directory ;;
    description: " View Directory in the Looker project."
  }

  dimension: field_view_lookml_link {
    hidden: yes
    type: string
    sql: ${TABLE}.field_view_lookml_link ;;
    description: "View Lookml Link in the Looker project"
  }

  dimension: is_view_unused_last_90_days {
    type: yesno
    sql: ${TABLE}.is_view_unused_last_90_days ;;
    description: "Flags whether all fields in the view have been used within Looker reports, dashboards, or queries in the last 90 days"
  }

#}


}
