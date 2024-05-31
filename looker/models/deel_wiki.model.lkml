connection: "snowflake_analytics"


# Standard includes
include: "../views/dbt_deel_wiki/*/*.view.lkml"

# Specific includes, order alphabetically



################
#---EXPLORES---#
################

#{

explore: deel_wiki_pages {
  label: "Wiki Pages (Open Deel - Knowledge Base)"
  description: "This Explore measures the Wiki Pages views by content and users"
  from: fact_wiki_pages
  view_label: "1. Pages"

  join: fact_wiki_page_views {
    view_label: "2. User Views"
    type: left_outer
    sql_on:${deel_wiki_pages.page_id} = ${fact_wiki_page_views.page_id};;
    relationship: one_to_many
  }

  join: dim_wiki_users {
    view_label: "3. Users"
    type: left_outer
    sql_on:${fact_wiki_page_views.user_id} = ${dim_wiki_users.user_id};;
    relationship: one_to_one
  }

  join: dim_wiki_user_groups {
    view_label: "4. User Groups"
    type: left_outer
    sql_on:${dim_wiki_users.user_id} = ${dim_wiki_user_groups.user_id};;
    relationship: one_to_many
  }
}

#}
