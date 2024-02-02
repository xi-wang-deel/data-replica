connection: "snowflake_analytics"

include: "../views/dbt_simplesat/base/*.view.lkml"
include: "../views/dbt_simplesat/refined/*.view.lkml"
include: "../views/dbt_postgres_rds/dim_profile.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_postgres_rds/fact_contracts.view.lkml"
include: "../views/dbt_eor/fact_eor_contracts.view.lkml"
include: "../views/dbt_eor/base/dim_eor_contracts.view.lkml"
include: "../views/dbt_zendesk/base/*.view.lkml"
include: "../views/dbt_zendesk/refined/*.view.lkml"

################
#---EXPLORES---#
################

explore: simplesat_hrx_nps_surveys {
  label: "HRX NPS Surveys"
  view_label: "» NPS Surveys"
  from: simplesat_hrx_nps_surveys
  join:  dim_profile {
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.customer_email} = ${dim_profile.email} ;;
    relationship: many_to_one
  }

  join: users {
    view_label: ""
    from: users
    type: left_outer
    sql_on: ${users.email} = ${dim_profile.email} ;;
    relationship: many_to_one
    fields: [users.email]
  }

  join: tickets {
    from: tickets
    type: left_outer
    sql_on: ${tickets.requester_id} = ${users.id} ;;
    relationship: many_to_one
    fields: [tickets.ticket_link, tickets.created_date, tickets.via_channel, tickets.custom_root_cause_support, tickets.domain, tickets.domain_product_team, tickets.count, tickets.HRX_daily_tasks, tickets.side_escalated_tickets, tickets.recipient, tickets.subject, tickets.agent_csat_score]
  }

  join: fact_contracts {
    from:  fact_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${fact_contracts.contractor_profile_id} ;;
  }

  join: fact_eor_contracts {
    view_label: "Fact EOR Contracts"
    from:  fact_eor_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${fact_eor_contracts.contract_id} ;;
    fields: [fact_eor_contracts.has_work_visa, fact_eor_contracts.is_employment_country_different_from_nationality]
  }

  join: dim_eor_contracts {
    view_label: "EOR Contracts Consolidated"
    from:  dim_eor_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${dim_eor_contracts.contract_id} ;;
    fields: [dim_eor_contracts.has_work_visa, dim_eor_contracts.is_employment_country_different_from_nationality]
  }

  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${fact_contracts.organization_id} = ${organization.id} ;;
    relationship: many_to_one
  }

  join: client {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.profile_id} = ${fact_contracts.client_profile_id} ;;
  }


}

# VALUE FORMATS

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

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
