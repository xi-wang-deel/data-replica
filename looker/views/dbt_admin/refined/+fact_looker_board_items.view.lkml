include: "/looker/views/dbt_admin/base/fact_looker_board_items.view.lkml"

view: +fact_looker_board_items {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Boards view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [board_title, board_description, board_creator_email, board_created_at_date]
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
