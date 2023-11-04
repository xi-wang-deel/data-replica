connection: "snowflake_analytics"

include: "../views/dbt_deel_engine/*.view.lkml"

explore: fact_deel_engine_rules {
  label: "Deel Engine Rules"
}
