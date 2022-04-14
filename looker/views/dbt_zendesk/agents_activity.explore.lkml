include: "../../views/dbt_postgres_rds/*.view.lkml"
include: "../../views/dbt_jira/*.view.lkml"
include: "../../views/dbt_zendesk/*.view.lkml"
include: "../../views/dbt_zendesk/playvox/*.view.lkml"
include: "users.view.lkml"

explore:  agents_aggregations {
  label: " Agents Activity"
  }
