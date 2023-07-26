connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_business_control/*.view.lkml"


# -- utilize named_value_format to declare a custom format
named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

################
#---EXPLORES---#
################

explore: month_metrics {}

explore: contractor_fee_monthly_checks {
  view_name: contractor_fee_monthly_checks
  join: organization {
    from: dim_organization
    relationship: many_to_one
    sql_on: ${organization.id} = ${contractor_fee_monthly_checks.organization_ID} ;;
  }

    join: fact_invoices {
      from: fact_invoices
      type: full_outer
      relationship: many_to_one
      sql_on: ${fact_invoices.invoice_id} = ${contractor_fee_monthly_checks.invoice_ID} ;;
    }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contract_id} = ${fact_contracts.contract_id} ;;
  }
}

explore: eor_monthly_checks {
  sql_always_where: ${contract_id} is not null ;;
}

explore: contractor_withdrawals_fintech_margin {
  hidden: yes
}

explore: fintech_invoice_monthly_checks {
  sql_always_where: ${analysed_month_month} is not null ;;
  join: child_invoices {
    from: fact_invoices
    type: full_outer
    relationship: many_to_one
    sql_on: ${child_invoices.parent_invoice_id} = ${fintech_invoice_monthly_checks.parent_invoice_id} ;;
    sql_where: ${child_invoices.is_parent_invoice} = false;;
    }

    join: parent_invoices {
      from: fact_invoices
      type: full_outer
      relationship: many_to_one
      sql_on: ${child_invoices.parent_invoice_id} = ${parent_invoices.invoice_id} ;;
      sql_where: ${parent_invoices.is_parent_invoice} = true ;;
    }

    join: organization {
      from: dim_organization
      relationship: many_to_one
      sql_on: ${organization.id} = ${parent_invoices.organization_id} ;;
    }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${parent_invoices.team_id} = ${team.team_id} ;;
    }
  }



explore: contractor_failed_reactivated_invoices_paid_to_contractors  {}
