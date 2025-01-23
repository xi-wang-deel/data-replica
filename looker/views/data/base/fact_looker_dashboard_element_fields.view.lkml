view: fact_looker_dashboard_element_fields {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_looker_dashboard_element_fields
   -- if prod -- analytics.data_internal.fact_looker_dashboard_element_fields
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
    hidden: yes
    type: string
    sql: ${TABLE}.dashboard_id ;;
    description: "The ID of the dashboard to which the element belongs."
  }

  dimension: dashboard_element_id {
    hidden: yes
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

  dimension: model_name {
    type: string
    sql: ${TABLE}.model_name ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "This field specifies the name of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source."
  }

  dimension: explore_name {
    type: string
    sql: ${TABLE}.explore_name ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ model_name._value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "This field indicates the technical name of the Looker explore. It is used internally within Looker to reference the explore in LookML and other configurations. The name should follow consistent naming conventions to ensure clarity and ease of use."
  }

  dimension: explore_label {
    type: string
    sql: ${TABLE}.explore_label ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ model_name._value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the original view from which the field is derived."
  }

  dimension: element_title {
    type: string
    sql: ${TABLE}.element_title ;;
    description: "The title of the dashboard element."
  }

  dimension: view_name {
    type: string
    sql: ${TABLE}.view_name ;;
    html:
    {% assign clean_value = value | split: "?line=" | first %}
    {% assign clean_url = dim_looker_view_fields.lookml_link._value | split: "?line=" | first %}
    <a href="https://deel.cloud.looker.com{{ clean_url }}" target="_blank">
    <img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height="16" width="16"> {{ clean_value }}
    </a> ;;
    description: "Specifies the new view name assigned to the table in the join."
  }

  dimension: view_original_name {
    type: string
    sql: ${TABLE}.view_original_name ;;
    html:
    {% assign clean_value = value | split: "?line=" | first %}
    {% assign clean_url = dim_looker_view_fields.lookml_link._value | split: "?line=" | first %}
    <a href="https://deel.cloud.looker.com{{ clean_url }}" target="_blank">
    <img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height="16" width="16"> {{ clean_value }}
    </a> ;;
    description: "Specifies the original view from which the field is derived."
  }

  dimension: view_label {
    type: string
    sql: ${TABLE}.view_label ;;
    html:
    {% assign clean_value = value | split: "?line=" | first %}
    {% assign clean_url = dim_looker_view_fields.lookml_link._value | split: "?line=" | first %}
    <a href="https://deel.cloud.looker.com{{ clean_url }}" target="_blank">
    <img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height="16" width="16"> {{ clean_value }}
    </a> ;;
    description: "Represents the label or display name of the view to which the Looker field belongs. View labels provide a human-readable identifier for views within Looker."
  }

  dimension: field_full_name {
    type: string
    sql: ${TABLE}.field_full_name ;;
    html: <a href="https://deel.cloud.looker.com{{ dim_looker_view_fields.lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Presents the full name or identifier of the field in Looker (view + field name)"
  }

  dimension: field_usage_category {
    type: string
    sql: ${TABLE}.field_usage_category ;;
    description: "Custom fields to differentiate between filters and dimensions used/selected in the looker query"
  }

  dimension: team_owner {
    type: string
    sql: ${TABLE}.team_owner ;;
    description: "The slack group address of the data team responsible for the data within the Explore."
  }


  dimension: data_owner_email {
    type: string
    sql: ${TABLE}.data_owner_email ;;
    description: "The email address of the data owner responsible for the data within the Explore."
  }

#}

}
