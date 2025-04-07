connection: "@{analytics_deel_connection}"
include: "@{documentation_PATH}"

# Source schema includes

include: "@{slack_PATH}/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_organization.view.lkml"

include: "//central_ops/views/slack/*/*.view.lkml"



################
#---EXPLORES---#
################
explore: slack_deel__gtm_fast_lane_requests {
  label: "GTM Fast Lane Requests"
  view_label: "» GMT Fast Lane Requests"
  description: "h Monitor GTM fast lane requests in slack channel workflow #gtm-fast-lane"

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }

}

explore: slack_deel__onboarding_fast_lane_requests {
  label: "Onboarding Fast Lane Requests"
  view_label: "» Onboarding Fast Lane Requests"
  description: " Monitor Onboarding fast lane requests in slack channel workflow #onboarding-fast-lane"

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }
}

explore: slack_deel__financial_doc_requests {
  label: "Financial Doc Requests"
  view_label: "» Financial Doc Requests"
  description: " Monitor financial docs adhoc requests in slack channel workflow #financial-doc-requests"

 join: fact_looker_model_explores {
   view_label: "- Explore Documentation"
   sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
   relationship: one_to_one
   fields: [fact_looker_model_explores.documentation_detail*]
 }

}

explore: slack_deel__support_zd_issue_reporting {
  label: "Support Zendesk Issue Reporting"
  view_label: "» Support Zendesk Issue Reporting"
  description: "Monitor Zendesk Issues requests in slack channel workflow #support-zendesk-issue-reporting"

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }

}

explore: slack_deel__support_fast_lane_requests {
  label: "Support Fast Lane Requests"
  view_label: "» Support Fast Lane Requests"
  description: "Model to monitor performance of tickets, identifying bottlenecks in workflows between teams and escalations."

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }

}

explore: slack_deel__ops_urgent_requests {
  label: "OPS Urgent Requests"
  view_label: "» OPS Urgent Requests"

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }

}

  explore: slack_deel__public_channels_daily_activity {
    label: "Public Channels Activity"
    view_label: "» Public Channels Activity"

    join: organizations {
      from: dim_organization
      type: left_outer
      relationship: many_to_one
      sql_on: ${slack_deel__public_channels_daily_activity.organization_id} = ${organizations.id} ;;
    }

    join: fact_looker_model_explores {
      view_label: "- Explore Documentation"
      sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
      relationship: one_to_one
      fields: [fact_looker_model_explores.documentation_detail*]
    }
  }


  explore: slack_deel__sales_deal_desk_requests {
    label: "Sales Deal Desk Requests"
    view_label: "» Sales Deal Desk Requests"

    join: organizations {
      from: dim_organization
      type: left_outer
      relationship: many_to_one
      sql_on: ${slack_deel__sales_deal_desk_requests.organization_id} = ${organizations.id} ;;
    }

    join: fact_looker_model_explores {
      view_label: "- Explore Documentation"
      sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
      relationship: one_to_one
      fields: [fact_looker_model_explores.documentation_detail*]
      }
  }

explore: slack_deel__centralized_payroll_reporting {
  label: "Centralized Payroll Reporting"
  view_label: "» Centralized Payroll Reporting"

  join: fact_looker_model_explores {
    view_label: "- Explore Documentation"
    sql_where: ${fact_looker_model_explores.explore_name} in ('{{ _explore._name }}') ;;
    relationship: one_to_one
    fields: [fact_looker_model_explores.documentation_detail*]
  }

}

  explore: slack_deel__support_to_success_requests {
    label: "Support to Success Requests"
    view_label: "» Support to Success Requests"
  }
