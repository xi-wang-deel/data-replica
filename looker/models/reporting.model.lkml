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

explore: rpt_high_salary_contracts {
  description: "Contracts with salaries with more than $300k USD annual salary."
  label: "High Salary Contracts (> $300k USD)"
}

explore: rpt_large_adhoc_payments {
  description: "One-off payments greater than $40k USD"
  label: "Large Ad Hoc Payments (> $40k USD)"
}
