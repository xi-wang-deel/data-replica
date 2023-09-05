connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_payments/*.view.lkml"
include: "../views/dbt_treasury/*.view.lkml"  #to delete once every file is split into base/refined subfolders
include: "../views/dbt_treasury/*/*.view.lkml"

################
#---EXPLORES---#
################
explore: financial_account {
  from: dim_treasury_account
  join: financial_institution {
    from:  dim_treasury_financial_institution
    relationship: many_to_one
    type: left_outer
    sql_on:  ${financial_account.financial_institution_id} = ${financial_institution.financial_institution_id} ;;
  }

  join: legal_entity {
    from:  dim_treasury_deel_entity
    relationship: many_to_one
    type: left_outer
    sql_on: ${financial_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }

  join: all_balances {
    from:  fact_treasury_balances
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${all_balances.financial_account_id} ;;
  }

  join: treasury_missing_balances {
    from:  fact_treasury_missing_balances
    relationship: many_to_one
    type: full_outer
    sql_on: ${all_balances.financial_account_id} = ${treasury_missing_balances.financial_account_id}
            and ${all_balances.created_date} = ${treasury_missing_balances.ref_date} ;;
  }

  join: last_balance_per_day {
    from:  fact_last_treasury_balance_per_day
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${last_balance_per_day.financial_account_id} ;;
  }

  join: all_transactions {
    from: fact_treasury_transactions
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${all_transactions.financial_account_id} ;;
  }

  join: monthly_transactions {
    from: fact_treasury_transactions
    relationship: one_to_many
    type: full_outer
    sql_on: ${last_balance_per_day.financial_account_id} = ${monthly_transactions.financial_account_id}
            and ${last_balance_per_day.date_month} = ${monthly_transactions.created_month};;
    fields: [monthly_transactions.financial_account_id, monthly_transactions.created_month, monthly_transactions.direction, monthly_transactions.sum_amount, monthly_transactions.sum_amount_usd]
  }

  join: reconciliations {
    from: fact_treasury_reconciliations
    type: left_outer
    relationship: many_to_one
    sql_on:  ${all_transactions.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
  }

  join: external_financial_account {
    from: dim_treasury_external_financial_account
    type: left_outer
    relationship: many_to_one
    sql_on: ${external_financial_account.external_financial_account_id} = ${external_financial_account.external_financial_account_id} ;;
  }

  join: le_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${legal_entity.country} = ${le_country.country} ;;
  }

  join: forecasts {
    from:  treasury_forecasts
    type: left_outer
    relationship: many_to_one
    sql_on: ${forecasts.financial_account_id} = ${financial_account.financial_account_id}
            and ${forecasts.forecast_date_month} = ${last_balance_per_day.date_month};;
  }

  join: forecast_facts {
    from:  treasury_forecast_facts
    relationship: many_to_one
    sql_on: ${forecast_facts.financial_account_id} = ${financial_account.financial_account_id} ;;
  }

  join: reconciliation_tags {
    from:  fact_reconciliation_tags
    relationship: many_to_one
    sql_on: ${reconciliation_tags.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
  }

  join: cash_position_comparison {
    from:  fact_last_treasury_balance_per_day
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${cash_position_comparison.financial_account_id} ;;
  }


  join: fx_rates {
    from: fact_forex
    type: left_outer
    relationship: many_to_one
    sql_on: ${last_balance_per_day.created_date} = ${fx_rates.conversion_date_date}
      and ${last_balance_per_day.currency} = ${fx_rates.to_currency} ;;
  }

  join: fx_rates_comparison {
    from: fact_forex
    type: left_outer
    relationship: many_to_one
    sql_on: ${fx_rates.to_currency} = ${fx_rates_comparison.to_currency} ;;
  }

  join: fact_invoices {
    type: left_outer
    relationship: many_to_one
    sql_on: lower(${reconciliations.deel_platform_type}) = 'invoice'
    and ${reconciliations.deel_platform_id} = ${fact_invoices.invoice_id};;
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contract_id} = ${fact_contracts.contract_id} ;;
  }

  join: withdrawals {
    type: left_outer
    relationship: many_to_one
    sql_on: lower(${reconciliations.deel_platform_type}) = 'withdrawal'
      and ${reconciliations.deel_platform_id} = ${withdrawals.withdrawal_id};;
  }

  join: withdrawal_notifications {
    from: withdrawal_notifications
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }

  join: payments {
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }
}

################
#---EXPLORES for Daily FX Exposure---#
################
explore: fact_fx_exposure {
  label: "Daily FX Exposure"
  from: fact_fx_exposure
  join: fact_client_liabilities {
    relationship: one_to_one
    type: left_outer
    sql_on:  ${fact_fx_exposure.currency} = ${fact_client_liabilities.currency} ;;
  }

  join: fact_contractor_liabilities {
    from:  fact_contractor_liabilities
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_client_liabilities.currency} = ${fact_contractor_liabilities.currency} ;;
  }

  join: fx_rates {
    from: fact_forex
    type: left_outer
    relationship: many_to_one
    sql_on:${fact_contractor_liabilities.currency} = ${fx_rates.to_currency} ;;
  }
}

  explore: fact_treasury_unreconciled_transactions {
    label: "Treasury Unreconciled Transactions"
    description: "Explore to calculate the volume of Unreconciled transactions over time"
    join: treasury_account {
      from:  dim_treasury_account
      relationship: many_to_one
      type: left_outer
      sql_on:  ${fact_treasury_unreconciled_transactions.financial_account_id} = ${treasury_account.financial_account_id} ;;
    }
  }

  explore: fact_treasury_missing_balances {
    label: "Treasury Missing Balances"
    view_label: "01. Treasury Missing Balances"
    description: "Explore to calculate the volume of missing balances over time"
    join: treasury_account {
      from:  dim_treasury_account
      view_label: "03. Treasury Account"
      relationship: many_to_one
      type: left_outer
      sql_on:  ${fact_treasury_missing_balances.financial_account_id} = ${treasury_account.financial_account_id} ;;
    }
    join: treasury_account_balance_diffs {
      from: fact_treasury_account_balance_diffs
      view_label: "02. Treasury Account Balance Diffs"
      relationship: one_to_one
      type: left_outer
      sql_on:  ${fact_treasury_missing_balances.financial_account_id} = ${treasury_account.financial_account_id}
              and ${fact_treasury_missing_balances.ref_date} = ${treasury_account_balance_diffs.balance_at_date} ;;
    }
    join: legal_entity {
      from:  dim_treasury_deel_entity
      view_label: "04. Treasury Legal Entity"
      relationship: many_to_one
      type: left_outer
      sql_on: ${treasury_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
    }
    join: treasury_financial_institution {
      from: dim_treasury_financial_institution
      view_label: "05. Treasury Financial Institution"
      relationship: many_to_one
      type: left_outer
      sql_on: ${treasury_financial_institution.financial_institution_id} = ${treasury_account.financial_institution_id} ;;
    }
  }

  explore: fact_treasury_account_balance_diffs {
    label: "Treasury Account Balance Diff"
    view_label: "01. Treasury Account Balance Diff"
    description: "Capturing treasury account balance differences"
    join: treasury_account {
      from:  dim_treasury_account
      view_label: "02. Treasury Account"
      relationship: many_to_one
      type: left_outer
      sql_on:  ${fact_treasury_account_balance_diffs.financial_account_id} = ${treasury_account.financial_account_id} ;;
    }
    join: legal_entity {
      from:  dim_treasury_deel_entity
      view_label: "03. Treasury Entity Deel"
      relationship: many_to_one
      type: left_outer
      sql_on: ${treasury_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
    }
    join: treasury_financial_institution {
      from: dim_treasury_financial_institution
      view_label: "04. Treasury Financial Institution"
      relationship: many_to_one
      type: left_outer
      sql_on: ${treasury_financial_institution.financial_institution_id} = ${treasury_account.financial_institution_id} ;;
    }

  }

#

#######################
#--- VALUE FORMATS ---#
#######################

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
}
