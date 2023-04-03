connection: "snowflake_analytics"

include: "../views/*/*.view.lkml"                # include all views in the views/ folder in this project

explore: fact_wiki_pageviews {
  hidden: yes
}

explore: fact_speedcurve {
  hidden: yes
}
