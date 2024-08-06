connection: "snowflake_analytics"

include: "../views/dbt_ops/base/*.view.lkml"
include: "../views/dbt_ops/refined/*.view.lkml"

explore: dim_country_assignments {
  label: "Country Teams Table"
  view_label: "» Country Assignments"
}

explore: dim_entity_assignments {
  label: "Payroll Entity Assignments"
  view_label: "» Entity Assignments"
}
