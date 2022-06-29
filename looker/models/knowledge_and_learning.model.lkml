connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_spekit/*.view.lkml"


explore: spekit_users {
  from:  dim_spekit_users
  join: fact_reactions {
    from:  fact_spekit_product_reactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_reactions.user_id} = ${spekit_users.user_id} ;;
  }

  join: fact_searches {
    from:  fact_spekit_product_searches
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_searches.user_id} = ${spekit_users.user_id} ;;
  }

  join: fact_spotlights {
    from:  fact_spekit_product_spotlights
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_spotlights.user_id} = ${spekit_users.user_id} ;;
  }
  join: dim_spotlights {
    from:  dim_spekit_spotlights
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_spotlights.spotlight_id} = ${fact_spotlights.spotlight_id} ;;
  }

  join: fact_views {
    from:  fact_spekit_product_views
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_views.user_id} = ${spekit_users.user_id} ;;
  }
  join: dim_speks {
    from:  dim_spekit_speks
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_speks.spek_id} = ${fact_views.spek_id} ;;
  }

}
