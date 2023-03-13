connection: "snowflake_analytics"

# Standard includes
include: "../views/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: fact_dbt_model_executions {
  hidden: yes
}
