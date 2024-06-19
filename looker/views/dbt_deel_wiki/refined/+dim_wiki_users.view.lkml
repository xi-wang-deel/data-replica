include: "/looker/views/dbt_deel_wiki/base/dim_wiki_users.view.lkml"
view: +dim_wiki_users {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended wiki users view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [user_name,user_email, user_last_login_at_time, user_department, user_direct_manager_name]
  }

#}

##################
#---PARAMETERS---#
##################

#{

#}

##################
#---DIMENSIONS---#
##################


##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${user_id} ;;
    filters: [user_id: "NOT NULL"]
    drill_fields: [detail*]
  }

#}

}
