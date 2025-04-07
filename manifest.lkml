project_name: "deel"

new_lookml_runtime:yes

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

######    PROJECTS    ########
##############################

# The project to import
local_dependency: {
  project: "central_ops"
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


######### DOCUMENTATION ########
################################

constant: documentation_PATH {
  value:"/looker/views/data/base/fact_looker_model_explores.view.lkml"
}


######### PATHS ########
########################

constant: calcom_PATH {
  value: "/looker/views/ops/calcom"
}

constant: front_PATH {
  value: "/looker/views/ops/front"
}

constant: playvox_PATH {
  value:"/looker/views/ops/playvox"
}

constant: salesforce_PATH {
  value: "/looker/views/deel_growth/salesforce"
}

constant: simplesat_PATH {
  value:"/looker/views/ops/simplesat"
}

constant: slack_PATH {
  value:"/looker/views/ops/slack"
}

constant: wiki_PATH {
  value: "/looker/views/ops/wiki"
}
