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

  set: items_detail {
    fields: [board_item_id, board_title, board_description, board_creator_email, board_created_at_date, content_updated_at_date]
  }

  set: board_detail {
    fields: [board_id, board_title, board_description, board_creator_email, board_created_at_date]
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

  measure: count_board_items {
    type: count
    filters: [board_item_id: "-NULL"]
    drill_fields: [items_detail*]
  }

  measure: count_distinct_boards {
    type: count_distinct
    sql: ${board_id} ;;
    filters: [board_id: "-NULL"]
    drill_fields: [board_detail*]
  }

#}


}
