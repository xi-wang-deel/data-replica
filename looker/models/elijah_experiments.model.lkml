connection: "snowflake_analytics"

include: "/looker/views/dbt/elijah_churn_retention_experiments/elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt/elijah_churn_retention_experiments/+elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt_postgres_rds/*.view.lkml"

# # Select the views that should be a part of this model,
# # and define the joins that connect them together.
#
explore: elijah_churn_and_retention {
  label: "Experimental Churn and Retention Model"
  join: dim_organization {
      view_label: "Organization"
      type: left_outer
      relationship: many_to_one
      sql_on: ${elijah_churn_and_retention.organization_id} = ${dim_organization.organization_id} ;;
  }
}
