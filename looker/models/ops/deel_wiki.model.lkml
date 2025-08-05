connection: "snowflake_analytics"


# Source schema includes
include: "@{wiki_PATH}/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/jira/*/*fact_jira__daily_activity.view.lkml"

include: "/looker/views/core/*/*dim_user.view.lkml"

################
#---EXPLORES---#
################

#{

explore: fact_wiki_pages {
  label: "Wiki Pages (Knowledge Base)"
  description: "This Explore measures the Wiki Pages views by content and users"

  from: fact_wiki_pages
  view_label: "1. Pages"

  join: fact_knowledge_page_views_daily {
    view_label: "2. Daily User Views (with page ids)"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_knowledge_page_views_daily.page_id};;
    relationship: one_to_many
  }

  join: fact_wiki_page_views {
    view_label: "3. Aggregated historical User Views"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_wiki_page_views.page_id};;
    relationship: one_to_many
  }

  join: page_viewer {
    from: dim_wiki_users
    view_label: "3.1 Viewer User Details"
    type: left_outer
    sql_on: ${fact_wiki_page_views.user_id} = ${page_viewer.user_id};;
    relationship: one_to_one
  }

  join: page_viewer_group {
    from: dim_wiki_user_groups
    view_label: "3.2 Viewer User Groups"
    type: left_outer
    sql_on: ${page_viewer.user_id} = ${page_viewer_group.user_id};;
    relationship: one_to_many
  }

  join: fact_wiki_page_feedbacks {
    view_label: "4. User Feedbacks"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_wiki_page_feedbacks.page_id};;
    relationship: one_to_many
  }

  join: feedback_submitter {
    from: dim_wiki_users
    view_label: "4.1 Feedbacks Submitter Details"
    type: left_outer
    sql_on: ${fact_wiki_page_feedbacks.user_id} = ${feedback_submitter.user_id};;
    relationship: one_to_one
  }

  join: feedback_submitter_group {
    from: dim_wiki_user_groups
    view_label: "4.2 Feedbacks Submitter Groups"
    type: left_outer
    sql_on: ${feedback_submitter.user_id} = ${feedback_submitter_group.user_id};;
    relationship: one_to_many
  }

  join: fact_wiki_maintenance_tickets {
    view_label: "5 Maintenance Tickets"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_wiki_maintenance_tickets.page_id};;
    relationship: one_to_many
  }
  join: fact_jira_issues {
    view_label: "6 Jira Daily Activity"
    type:  left_outer
    sql_on:  ${fact_jira_issues.issue_key} = ${fact_wiki_maintenance_tickets.jira_issue_key};;
    fields: [fact_jira_issues.issue_id]
    relationship: one_to_one

  }
  join: fact_jira__daily_activity {
    view_label: "6 Jira Daily Activity"
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${fact_jira__daily_activity.issue_id};;
    relationship: one_to_many
  }

  join: fact_wiki_conversation_pages {
    view_label: "7 Deel AI Conversations"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_wiki_conversation_pages.page_id};;
    relationship: one_to_many
  }

  join: conversation_dim_user {
    from: dim_user
    view_label: "7.1 Deel AI Conversations Core User Details"
    type: left_outer
    sql_on:  ${fact_wiki_conversation_pages.user_id} = ${conversation_dim_user.user_id};;
    relationship: many_to_one
  }

  join: conversation_wiki_user {
    from: dim_wiki_users
    view_label: "7.2 Deel AI Conversations Wiki User Details"
    type: left_outer
    sql_on: lower(${conversation_dim_user.email}) = lower(${conversation_wiki_user.user_email});;
    relationship: one_to_one
  }
}

explore: fact_knowledge_page_views_daily {
  label: "Knowledge Base Daily Views"
  description: "This Explore measures the daily direct views of content from knowledge base. Including Knowledge hub, Wiki, Admin, etc"
  from: fact_knowledge_page_views_daily
  view_label: "1. Daily Views"

  join: fact_wiki_pages {
    view_label: "2. Linked Wiki Pages (Knowledge Base)"
    type: left_outer
    sql_on: ${fact_wiki_pages.page_id} = ${fact_knowledge_page_views_daily.page_id};;
    relationship: many_to_one
  }
}

#}
