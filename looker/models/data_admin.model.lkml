connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/data/*/*.view.lkml"
include: "/looker/views/data/*/*/*.view.lkml"

# Specific other schemas includes, order alphabetically



################
#---EXPLORES---#
################


# This Model is for Data Platform usage analytics

explore: snowflake_account_usage_daily {}

explore: snowflake_contract_usage {}

explore: snowflake_database_storage_usage_daily {}

explore: snowflake_warehouse_usage_daily {}

explore: snowflake_table_usage {}

explore: fivetran_contract_usage {}

explore: fivetran_destination_usage_monthly {}

explore: fivetran_table_usage_monthly {}

explore: looker_contract_usage {}

explore: looker_users_by_role_daily {}

explore: dim_dbt_models {}

explore: dim_snowflake_users {}

explore: dim_snowflake_grants {}

explore: fact_api_ingestions {}

explore: fact_dbt_executions_models_enriched {
  label: "dbt Pipeline Executions"
  description: "Explore containing dbt executions for the last 3 months."
}



explore: fact_looker_explore_components {
  label: "Looker Explores Components"
  description: "This model focuses on understanding which data points (represented by fields, views, explores and model) are connected and used accross Looker by the data team."
  from: fact_looker_model_explores
  view_label: "1. Explores"

  join: fact_looker_explore_views {
    view_label: "2. Views"
    type: left_outer
    sql_on:${fact_looker_explore_components.model_name} = ${fact_looker_explore_views.model_name}
            and
            ${fact_looker_explore_components.explore_name} = ${fact_looker_explore_views.explore_name};;
    relationship: one_to_many
  }

  join: dim_looker_view_fields {
    view_label: "3. Fields"
    type: left_outer
    sql_on:${fact_looker_explore_views.model_name} = ${dim_looker_view_fields.model_name}
            and
            ${fact_looker_explore_views.explore_name} = ${dim_looker_view_fields.explore_name}
            and
            ${fact_looker_explore_views.view_name} = ${dim_looker_view_fields.view_name};;
    relationship: many_to_many
  }

 }


explore: fact_dashboard_components {
  label: "Looker Dashboard Components"
  description: "This model focuses on understanding which fields, views, explores and model are used accross the different Looker Dashboards"
  from: fact_looker_dashboards
  view_label: "1. Dashboards"

  join: fact_looker_dashboard_elements{
    view_label: "2. Dashboard Elements"
    type: left_outer
    sql_on:${fact_dashboard_components.dashboard_id} = ${fact_looker_dashboard_elements.dashboard_id};;
    relationship: one_to_many
  }

  join: fact_looker_dashboard_element_fields{
    view_label: "3. Dashboard Elements Fields"
    type: left_outer
    sql_on:${fact_looker_dashboard_elements.dashboard_element_id} = ${fact_looker_dashboard_element_fields.dashboard_element_id};;
    relationship: one_to_many
  }

  join: dim_looker_view_fields{
    view_label: "4. Elements Fields Details"
    type: left_outer
    sql_on:${fact_looker_dashboard_element_fields.model_name} = ${dim_looker_view_fields.model_name}
            and ${fact_looker_dashboard_element_fields.explore_name} = ${dim_looker_view_fields.explore_name}
            and ${fact_looker_dashboard_element_fields.field_full_name} = ${dim_looker_view_fields.field_full_name};;
    relationship: many_to_many
  }

  join: fact_looker_board_items{
    view_label: "5. Board Items"
    type: left_outer
    sql_on:${fact_dashboard_components.dashboard_id} = ${fact_looker_board_items.dashboard_id};;
    relationship: one_to_many
  }
}

explore: fact_look_components {
  label: "Looker Look Components"
  description: "This model focuses on understanding which fields, views, explores and model are used accross the different Looker Looks"
  from: fact_looker_looks
  view_label: "1. Looks"

  join: fact_looker_look_fields{
    view_label: "2. Look Fields"
    type: left_outer
    sql_on:${fact_look_components.look_id} = ${fact_looker_look_fields.look_id};;
    relationship: one_to_many
  }

  join: dim_looker_view_fields{
    view_label: "3. Look Fields Details"
    type: left_outer
    sql_on:${fact_looker_look_fields.model_name} = ${dim_looker_view_fields.model_name}
            and ${fact_looker_look_fields.explore_name} = ${dim_looker_view_fields.explore_name}
            and ${fact_looker_look_fields.field_full_name} = ${dim_looker_view_fields.field_full_name};;
    relationship: many_to_many
  }

  join: fact_looker_board_items{
    view_label: "4. Board Items"
    type: left_outer
    sql_on:${fact_look_components.look_id} = ${fact_looker_board_items.look_id};;
    relationship: one_to_many
  }
}

explore: dim_deelers_categorization{
  label: "Deelers Public Information"
  description: "This model is used to share internal Deel workers' public information, like their department, manager name, job title, among others"
  view_label: "Deelers Categorization"
}

explore: dim_deelers_information{
  label: "Deelers Information"
  description: "This model is used to share internal Deel workers' public information, like their department, manager name, job title, among others"
  view_label: "Deelers Information"
}

explore: dim_ta_openings{
  label: "TA Openings"
  description: "Model containing the openings coming from our ATS. Each row is an opening."
  view_label: "TA Openings"
}

####### BASE JOIN to add documentation to all Looker Explores #############

explore: fact_looker_model_explores {
  from: fact_looker_model_explores {
    view_label: "- Explore Wiki"
    sql_always_where: ${fact_looker_model_explores.explore_name} IN ('{{ _explore._name }}') ;;
    fields: [fact_looker_model_explores.documentation_detail*]
  }
}
####### ####### ####### ####### ####### ####### ####### ####### ####### #######




named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
}
