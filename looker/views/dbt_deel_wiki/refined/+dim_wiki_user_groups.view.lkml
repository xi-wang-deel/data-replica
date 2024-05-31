include: "/looker/views/dbt_deel_wiki/base/dim_wiki_user_groups.view.lkml"

view: +dim_wiki_user_groups {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended wiki groups view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [group_name, dim_wiki_users.user_name]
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

#}


}
