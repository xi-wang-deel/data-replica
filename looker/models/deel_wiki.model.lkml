connection: "snowflake_analytics"


# Source schema includes
include: "@{wiki_PATH}/*/*.view.lkml"

# Specific other schemas includes, order alphabetically



################
#---EXPLORES---#
################

#{

explore: fact_wiki_pages {
  label: "Wiki Pages (Knowledge Base)"
  description: "This Explore measures the Wiki Pages views by content and users"

    from: fact_wiki_pages
    view_label: "1. Pages"

  join: fact_wiki_page_views {
    view_label: "2. User Views"
    type: left_outer
    sql_on:${fact_wiki_pages.page_id} = ${fact_wiki_page_views.page_id};;
    relationship: one_to_many
  }

  join: page_viewer {
    from: dim_wiki_users
    view_label: "2.1 Viewer User Details"
    type: left_outer
    sql_on:${fact_wiki_page_views.user_id} = ${page_viewer.user_id};;
    relationship: one_to_one
  }

  join: page_viewer_group {
    from: dim_wiki_user_groups
    view_label: "2.2 Viewer User Groups"
    type: left_outer
    sql_on:${page_viewer.user_id} = ${page_viewer_group.user_id};;
    relationship: one_to_many
  }

  join: fact_wiki_page_feedbacks {
    view_label: "3. User Feedbacks"
    type: left_outer
    sql_on:${fact_wiki_pages.page_id} = ${fact_wiki_page_feedbacks.page_id};;
    relationship: one_to_many
  }

  join: feedback_submitter {
    from: dim_wiki_users
    view_label: "3.1 Feedbacks Submitter Details"
    type: left_outer
    sql_on:${fact_wiki_page_feedbacks.user_id} = ${feedback_submitter.user_id};;
    relationship: one_to_one
  }

  join: feedback_submitter_group {
    from: dim_wiki_user_groups
    view_label: "3.2 Feedbacks Submitter Groups"
    type: left_outer
    sql_on:${feedback_submitter.user_id} = ${feedback_submitter_group.user_id};;
    relationship: one_to_many
  }


}

#}
