connection: "snowflake_analytics"

include: "../views/dbt_deel_engine/*.view.lkml"

explore: fact_deel_engine_rules {
  label: "Deel Engine Rules"
  view_label: "» Deel Engine Rules"
  description: "This explore highlights data deel engine, offering insights into the rule types to each country"


  join: fact_deel_engine_rule_outputs {
    view_label: "Deel Engine Rule Output"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_engine_rules.rule_id} = ${fact_deel_engine_rule_outputs.rule_id} ;;
  }
}
