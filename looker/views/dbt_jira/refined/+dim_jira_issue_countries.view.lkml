include: "/looker/views/dbt_jira/base/dim_jira_issue_countries.view.lkml"


view: +dim_jira_issue_countries {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/25/24;;
## Updated date:09/25/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

  set: count_detail {
    fields: [issue_key, all_countries_category, country
    ]
  }



###########################
#----CUSTOM DIMENSIONS----#
###########################

#{


#}

##################
#----MEASURES----#
##################

#{

measure: count {
  hidden: no
  type: count
  drill_fields: [count_detail*]
  description: "Count Aggregation - Counts each row in a group"
}


#}

}
