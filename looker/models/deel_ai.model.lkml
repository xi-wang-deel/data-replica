connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_ai/*.view.lkml"




explore: fact_deel_ai_conversations {
  view_label: "Deel AI conversations"
  description: "This view shows all deel ai conversations of all user types. Use to analyse cost per query, feedback score, etc. We are not surfacing user info due to the potential in leaking deel internal conversations"
}
