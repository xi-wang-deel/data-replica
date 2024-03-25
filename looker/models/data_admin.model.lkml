connection: "snowflake_analytics"

include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*/*.view.lkml"

# This Model is for Data Platform usage analytics

explore: snowflake_account_usage_daily {}

explore: snowflake_warehouse_usage_daily {}

explore: fivetran_destination_usage_monthly {}

explore: fivetran_table_usage_monthly {}

explore: airflow_runs_daily {}

explore: dim_dbt_models {}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
}
