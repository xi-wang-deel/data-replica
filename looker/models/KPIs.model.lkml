connection: "snowflake_analytics"

include: "../views/DBT_OKRS/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT_PAYMENTS/*.view.lkml"

explore: team_kpis {}

explore: team_kpis_history {}

explore: payment_rfis_kpi {}
