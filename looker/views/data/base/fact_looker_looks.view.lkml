view: fact_looker_looks {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_looker_looks
   -- if prod -- analytics.data_internal.fact_looker_looks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/19/24;;
## Updated date:06/19/24;;
## Description:' This table stores Looks details.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: look_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.look_id ;;
    description: "The ID of the Look associated with the dashboard element."
  }

  dimension: folder_id {
    hidden: yes
    type: string
    sql: ${TABLE}.folder_id ;;
    description: "The ID of the Look associated with the dashboard element."
  }

  dimension: folder_name {
    type: string
    sql: ${TABLE}.folder_name ;;
    html: <a href="https://deel.cloud.looker.com/folders/{{ folder_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The name of the folder."
  }

  dimension: folder_path {
    type: string
    sql: ${TABLE}.folder_path ;;
    html: <a href="https://deel.cloud.looker.com/folders/{{ folder_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The Full directory path of the folder."
  }

  dimension: folder_category {
    type: string
    sql: ${TABLE}.folder_category ;;
    description: "The `folder_category` field classifies folders into specific categories based on their `folder_id` and properties. The classification is determined as follows:

    - **users**: Folders with `folder_id = '2'`
    - **embed users**: Folders with `folder_id = '3'`
    - **embed groups**: Folders with `folder_id = '4'`
    - **personal**: Folders that are either personal folders (`is_personal = true`) or descendants of personal folders (`is_personal_descendant = true`)
    - **shared**: All other folders that do not meet the above criteria"
  }

  dimension: folder_creator_email {
    type: string
    sql: ${TABLE}.folder_creator_email ;;
    description: "Name of Folder Creator"
  }

  dimension: look_title {
    type: string
    sql: ${TABLE}.look_title ;;
    html: <a href="https://deel.cloud.looker.com/looks/{{ look_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Title of the Look."
  }

  dimension: look_description {
    type: string
    sql: ${TABLE}.look_description ;;
    description: "Description of the Look, providing context or details about the data it presents."
  }

  dimension: look_view_count {
    type: number
    sql: ${TABLE}.look_view_count ;;
    description: "Number of times the Look has been viewed."
  }

  dimension: look_favorite_count {
    type: number
    sql: ${TABLE}.look_favorite_count ;;
    description: "Number of times the Look has been marked as a favorite by users."
  }

  dimension: was_used_in_the_last_90_days {
    label: "Was Used in the last 90 Days?"
    type: yesno
    sql: ${TABLE}.was_used_in_the_last_90_days ;;
    description: "Boolean flagging if element was used in the last 90 days"
  }

  dimension: days_since_last_accessed {
    type: number
    sql: ${TABLE}.days_since_last_accessed ;;
    description: "Total days since the last time the Look was accessed."
  }

  dimension_group: last_accessed_at {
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
    sql: ${TABLE}.last_accessed_at ;;
    description: "Timestamp of the last time the Look was accessed."
  }

#}

}
