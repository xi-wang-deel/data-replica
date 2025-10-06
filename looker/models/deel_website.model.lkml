connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/deel_growth/marketing/*/fact_speedcurve.view.lkml"
include: "/looker/views/heap/analyses/*/fact_wiki_pageviews.view.lkml"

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
