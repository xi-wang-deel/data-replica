include: "/looker/views/dbt_admin/base/fact_looker_dashboards.view.lkml"

view: +fact_looker_dashboards {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker dashboards view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [folder_name, folder_category, dashboard_title, item_view_count, item_favorite_count]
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
