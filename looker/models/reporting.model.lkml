connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/reporting/*.view.lkml"


################
#---EXPLORES---#
################


explore: rpt_prm_workload {
  description: "This model is a generalised overview on the workload of our payroll managers from month to month"
  label: "PRM Workload"
}
