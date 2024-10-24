connection: "snowflake_analytics"

# Source schema includes
include: "../views/dbt_deel_website/*.view.lkml"

# Specific other schemas includes, order alphabetically



################
#---EXPLORES---#
################


explore: fact_wiki_pageviews {
  hidden: yes
}

explore: fact_speedcurve {
  hidden: yes
}
