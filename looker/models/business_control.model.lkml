connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_business_control/*/*.view.lkml"
include: "../views/dbt_business_control/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_contracts/*/*dim_contracts.view.lkml"

include: "../views/dbt_postgres_rds/dim_team.view.lkml"
include: "../views/dbt_postgres_rds/dim_profile.view.lkml"
include: "../views/dbt_postgres_rds/dim_user.view.lkml"

include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_postgres_rds/fact_invoices.view.lkml"

include: "../views/dbt_revenue/dim_revenue_stream.view.lkml"

# -- utilize named_value_format to declare a custom format
named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

################
#---EXPLORES---#
################

explore: month_metrics {}

explore: eor_contractor_revenue_activation {}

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

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }
}

explore: eor_monthly_checks {
  sql_always_where: ${contract_id} is not null ;;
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

explore: fact_activation_revenue_contributors {
  view_name: fact_activation_revenue_contributors
  label: "Revenue Contributor Activations"
  view_label: "» Revenue Contributor Activations"
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_business_control/explore_activation_revenue_contributors.md"

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_activation_revenue_contributors.contract_id} = ${dim_contracts.contract_id} ;;
    fields: [dim_contracts.contract_type, dim_contracts.contract_type_main,
      dim_contracts.contract_type_group, dim_contracts.msa_type,
      dim_contracts.created_at_date, dim_contracts.created_at_month,
      dim_contracts.effective_date, dim_contracts.effective_month,
      dim_contracts.actual_end_date, dim_contracts.actual_end_month]
  }

  join: dim_revenue_stream {
    view_label: "Revenue Streams"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_activation_revenue_contributors.revenue_stream_id} = ${dim_revenue_stream.revenue_stream_id} ;;
    fields: [dim_revenue_stream.revenue_category, dim_revenue_stream.revenue_stream]
    }
}

explore: fact_activation_payable_contracts {
  view_name: fact_activation_payable_contracts
  label: "Payable Contracts Activations"
  view_label: "» Payable Contracts Activations"
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_business_control/explore_activation_revenue_contributors.md"

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_activation_payable_contracts.contract_id} = ${dim_contracts.contract_id} ;;
    fields: [dim_contracts.contract_type, dim_contracts.contract_type_main,
      dim_contracts.contract_type_group, dim_contracts.msa_type,
      dim_contracts.created_at_date, dim_contracts.created_at_month,
      dim_contracts.effective_date, dim_contracts.effective_month,
      dim_contracts.actual_end_date, dim_contracts.actual_end_month]
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.organization_id} = ${dim_contracts.organization_id} ;;
  }
}
