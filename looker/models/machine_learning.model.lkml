connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_machine_learning/*.view.lkml"


################
#---EXPLORES---#
################

# Zendesk tickets analysis
explore: zd_tickets_analysis {}
explore: zd_tickets_analysis_keywords_count {}
