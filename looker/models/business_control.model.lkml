connection: "snowflake_analytics"

include: "../views/DBT_BUSINESS_CONTROL/*.view.lkml"
include: "../views/DBT_AGGREGATION/*.view.lkml"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT/*.view.lkml"

explore: month_metrics {}
