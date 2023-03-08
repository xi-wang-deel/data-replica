connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_machine_learning/*.view.lkml"
include: "../views/dbt_machine_learning/fincrime_duplicate_profiles.view.lkml"

################
#---EXPLORES---#
################

# Zendesk tickets analysis
explore: zd_tickets_analysis {
  view_label: "Tickets"

  join: zd_tickets_keywords_count {
    view_label: "Count"
    relationship: one_to_many
    type: left_outer
    sql_on: ${zd_tickets_analysis.ticket_id} = ${zd_tickets_keywords_count.ticket_id} ;;
  }

}

# Fincrime duplicate profiles
explore: fincrime_duplicate_profiles {}
