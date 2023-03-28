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
explore: zd_tickets_analysis {
  view_label: "Tickets"

  join: zd_tickets_keywords_count {
    view_label: "Count"
    type: left_outer
    relationship: one_to_many
    sql_on: ${zd_tickets_analysis.ticket_id} = ${zd_tickets_keywords_count.ticket_id} ;;
  }

  # Warning, those are Zendesk orgs (won't map to dim_org)
  join: zd_organizations {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${zd_tickets_analysis.organization_id} = ${zd_organizations.id} ;;
  }

}

# Fincrime duplicate profiles
explore: fincrime_duplicate_profiles {}

explore: fincrime_unique_pairs {
  view_name:  fincrime_duplicate_profiles
  sql_always_where: ${fincrime_duplicate_profiles.profile_id} > ${fincrime_duplicate_profiles.duplicate_id} ;;
}
