view: fact_looker_board_items {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_looker_board_items
   -- if prod -- analytics.data_internal.fact_looker_board_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:' This model stores Looker active boards details and dashboards_ids linked to them. ';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: board_id {
    hidden: yes
    type: string
    sql: ${TABLE}.board_id ;;
    description: "Unique Id."
  }

  dimension: board_section_id {
    hidden: yes
    type: string
    sql: ${TABLE}.board_section_id ;;
    description: "Associated Board Section."
  }

  dimension: board_item_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.board_item_id ;;
    description: "Unique Id."
  }

  dimension: dashboard_id {
    hidden: yes
    type: string
    sql: ${TABLE}.dashboard_id ;;
    description: "The ID of the dashboard to which the element belongs."
  }

  dimension: look_id {
    hidden: yes
    type: string
    sql: ${TABLE}.look_id ;;
    description: "The ID of the Look associated with the dashboard element."
  }

  dimension: board_title {
    type: string
    sql: ${TABLE}.board_title ;;
    html: <a href="https://deel.cloud.looker.com/boards/{{ board_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Title of the board."
  }

  dimension: board_description {
    type: string
    sql: ${TABLE}.board_description ;;
    description: "Description of the board."
  }

  dimension: board_creator_email {
    type: string
    sql: ${TABLE}.board_creator_email ;;
    description: "User id of board creator."
  }

  dimension_group: board_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.board_created_at ;;
    description: "Date of board creation."
  }

  dimension_group: content_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.content_updated_at ;;
    description: "Last time the content that this item is based on was updated."
  }

#}


}
