project_name: "deel"

# # Use local_dependency: To enable referencing of another project
# # on this instance with include: statements
#
# local_dependency: {
#   project: "name_of_other_project"
# }


######### CONNECTIONS ########
##############################

constant: analytics_deel_connection {
  value:"snowflake_analytics"
}

######### DATABASES ###############
##############################

constant: prod_DATABASE {
  value:"analytics"
}
constant: dev_DATABASE {
  value:"dev_analytics"
}


######### SCHEMAS ########
##########################


constant: slack_SCHEMA {
  value:"ops"
}

constant: playvox_SCHEMA {
  value:"ops"
}

constant: simplesat_SCHEMA {
  value:"ops"
}


######### PATHS ########
########################

constant: documentation_PATH {
  value:"/looker/views/dbt_admin/base/fact_looker_model_explores.view.lkml"
}

constant: slack_PATH {
  value:"/looker/views/ops/slack"
}

constant: playvox_PATH {
  value:"/looker/views/ops/playvox"
}

constant: simplesat_PATH {
  value:"/looker/views/ops/simplesat"
}

constant: wiki_PATH {
  value: "/looker/views/ops/wiki"
}
