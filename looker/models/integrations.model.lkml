connection: "snowflake_analytics"

include: "../views/DBT/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view"


explore: fact_accounting_integrations {
  label: "Integrations by Type"
  from: fact_accounting_integrations
  join: fact_hr_integrations {
    type: full_outer
    sql_on: ${fact_accounting_integrations.day_month} = ${fact_hr_integrations.day_month};;
    relationship: many_to_many
  }
}

explore: fact_organization_activity {
  label: "Organizations"
  from: fact_organization_activity
  join: fact_hr_integrations {
    type: left_outer
    sql_on: ${fact_organization_activity.organization_id} = ${fact_hr_integrations.organization_id}
            and ${fact_organization_activity.activity_month} = ${fact_hr_integrations.day_month};;
    relationship: one_to_one
  }

  join: fact_accounting_integrations {
    type: left_outer
    sql_on: ${fact_organization_activity.organization_id} = ${fact_accounting_integrations.organization_id}
            and ${fact_organization_activity.activity_month} = ${fact_accounting_integrations.day_month};;
    relationship: one_to_one
  }

  join: fact_all_integrations {
    type: left_outer
    sql_on: ${fact_organization_activity.organization_id} = ${fact_all_integrations.organization_id}
      and ${fact_organization_activity.activity_month} = ${fact_all_integrations.day_month};;
    relationship: one_to_one
  }
}

explore: fact_all_integrations {
  label: "All Integrations Aggregated"
}
