connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_fintech/*.view.lkml"
include: "../views/dbt_payments/*.view.lkml"

################
#---EXPLORES---#
################

explore: fact_advances {
  join: contractor {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${fact_advances.contractor_id} = ${contractor.profile_id} ;;
  }
  join: contract {
    from: fact_contracts
    relationship: many_to_one
    sql_on: ${fact_advances.contract_id} = ${contract.contract_id} ;;
  }
  join: client {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${contract.client_profile_id} = ${client.profile_id} ;;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contract.organization_id} ;;
  }
  join: work_statements {
    from: fact_work_statements
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_advances.contract_id} = ${work_statements.contract_id}
     AND ${fact_advances.created_at_date} BETWEEN ${work_statements.effective_date} AND ${work_statements.next_or_current_effective_date};;
  }
}

explore: fact_cards {
  join: contractor {
    from: dim_profile
    type:  full_outer
    relationship: many_to_one
    sql_on: ${fact_cards.contractor_id} = ${contractor.profile_id} ;;
  }
  join: cards {
    from: dim_cards
    type:  full_outer
    relationship: many_to_one
    sql_on: ${fact_cards.card_id} = ${cards.id} ;;
  }
  join: card_user {
    from: dim_card_user
    type:  full_outer
    relationship: many_to_one
    sql_on: ${card_user.card_user_id} = ${cards.card_user_id} ;;
  }
  join: cards_rfis {
    from: fact_cards_rfis
    type:  left_outer
    relationship: many_to_one
    sql_on: ${card_user.card_user_id} = ${cards_rfis.card_user_id} ;;
  }
  join: addresses {
    from: dim_card_addresses
    type:  full_outer
    relationship: many_to_one
    sql_on: ${addresses.address_id} = ${card_user.delivery_address_id} ;;
  }
  join: card_delivery_addresses {
    from: dim_card_addresses
    type:  full_outer
    relationship: many_to_one
    sql_on: ${card_delivery_addresses.address_id} = ${cards.delivery_address_id} ;;
  }
  join: addresses_country {
    from: dim_country
    type: left_outer
    sql_on: ${addresses.country} = ${addresses_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on:${contractor.profile_id} = ${fact_contracts.contractor_profile_id}
      AND ${fact_contracts.is_latest_contract_for_contractor} = true;;
  }

  join: contractor_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.country} = ${contractor_country.alpha_2} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.team_id} = ${team.team_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

}

explore: fact_cards_balances {
  join: contractor {
    from: dim_profile
    type:  full_outer
    relationship: many_to_one
    sql_on: ${fact_cards_balances.contractor_id} = ${contractor.profile_id} ;;
  }
}

explore: monthly_cards_costs {
  join: contractor {
    from: dim_profile
    type:  full_outer
    relationship: many_to_one
    sql_on: ${monthly_cards_costs.contractor_id} = ${contractor.profile_id} ;;
  }
}

explore: payment_transactions {
  from: fact_payment_transactions
  join: admin_payments_transaction_info {
    from: fact_admin_payment_transaction_info
    type: left_outer
    relationship: one_to_one
    sql_on: ${payment_transactions.payment_transaction_id} = ${admin_payments_transaction_info.payments_transaction_id} ;;
  }
  join: invoice_payments_transactions {
    from: fact_invoice_payments_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }
  join: invoices {
    from: fact_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.invoice_id} = ${invoices.invoice_id} ;;
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${invoices.team_id} ;;
  }
}

explore: withdrawal_notifications {
  from: withdrawal_notifications
}

explore: payment_classifier_automation_rate {}

explore: deel_card_deliveries {}

explore: deel_card_replacement_cards {}
