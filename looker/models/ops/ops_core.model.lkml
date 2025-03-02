connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/ops/ops/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/ops/zendesk/*/*tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*users.view.lkml"



################
#---EXPLORES---#
################


explore: fact_ops_agent_activity_daily {
  label: "Agent Daily Activity"
  view_label: "» Agent Daily Activity"

  join: users {
    view_label: "Zendesk User"
    sql_on: ${fact_ops_agent_activity_daily.zendesk_user_id} = ${users.id} ;;
    relationship: many_to_one
    fields: [users.active, users.agent_cohort_week_date, users.agent_direct_manager_email, users.agent_direct_manager_name,
      users.is_agent, users.pod_affiliation, users.role, users.profile_type, users.support_agent_name, users.support_team,
      users.standard_timezone, users.user_age]
  }
}

explore: fact_ops_support_cases {
  label: "Ops Support Cases"
  view_label: "» Ops Support Cases"

  join: root_ticket {
    from: tickets
    view_label: "Root Ticket"
    sql_on: ${fact_ops_support_cases.root_ticket_id} = ${root_ticket.id} ;;
    relationship: one_to_one
    fields: [tickets_view_pure_set*]
  }
}

explore: fact_ops_headcount_support_rate {
label: "Ops HC Support Rate"
view_label: "» Ops HC Support Rate"

}



# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_seconds {
  value_format: "0 \" sec\""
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
