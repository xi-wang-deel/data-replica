connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_spekit/*.view.lkml"


explore: spekit {
  from:  dim_spekit_users
  join: fact_spekit_product_reactions {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_spekit_product_reactions.user_id} = ${spekit.user_id} ;;
  }

  join: fact_spekit_product_searches {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_spekit_product_reactions.user_id} = ${spekit.user_id} ;;
  }

  join: fact_spekit_product_spotlights {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_spekit_product_reactions.user_id} = ${spekit.user_id} ;;
  }
  join: dim_spekit_spotlights {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_spekit_spotlights.spotlight_id} = ${fact_spekit_product_spotlights.spotlight_id} ;;
  }

  join: fact_spekit_product_views {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_spekit_product_views.user_id} = ${spekit.user_id} ;;
  }
  join: dim_spekit_speks {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_spekit_speks.spek_id} = ${fact_spekit_product_views.spek_id} ;;
  }

}
