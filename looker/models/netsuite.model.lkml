connection: "snowflake_analytics"

connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_netsuite/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_revenue/dbt_revenue_driver_tree/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: fact_ns_monthly_revenues {
  label: "Netsuite vs Looker Monthly Revenues"
  view_label: "NS Revenues"

  join: looker_revenues {
    from: fact_looker_monthly_revenues
    type: full_outer
    relationship: many_to_many
    sql_on: ${looker_revenues.revenue_stream_id} = ${fact_ns_monthly_revenues.revenue_stream_id}
          and ${looker_revenues.revenue_month} = ${fact_ns_monthly_revenues.transaction_month};;
  }

  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${looker_revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

}

explore: ns_looker_weekly_revenue_snapshots {
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${ns_looker_weekly_revenue_snapshots.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }
}
