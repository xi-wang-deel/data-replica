include: "/looker/views/dbt_admin/base/fact_looker_looks.view.lkml"

view: +fact_looker_looks {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Looks view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [folder_name, folder_category, look_title, look_view_count, look_favorite_count, last_accessed_at_date, days_since_last_accessed_at]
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
