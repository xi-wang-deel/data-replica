connection: "snowflake_analytics"

# Source schema includes
include: "/looker/views/mobility/deel_engine/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/utilities/*/*dim_country.view.lkml"


################
#---EXPLORES---#
################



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

  join: fact_deel_engine_rule_categories {
    view_label: "Rule Categories"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_deel_engine_rules.rule_id} = ${fact_deel_engine_rule_categories.rule_id} ;;
  }

  join: dim_country  {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_engine_rules.country_code} = ${dim_country.alpha_2} ;;
    fields: [country, deel_region, subregion]
  }
}
