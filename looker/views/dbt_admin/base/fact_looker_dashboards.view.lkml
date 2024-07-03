view: fact_looker_dashboards {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_admin.fact_looker_dashboards
   -- if prod -- analytics.dbt_admin.fact_looker_dashboards
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:'This model stores Looker active dashsboards details.';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: dashboard_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.dashboard_id ;;
    description: "The ID of the dashboard to which the element belongs."
  }

  dimension: folder_id {
    hidden: yes
    type: string
    sql: ${TABLE}.folder_id ;;
    description: "The ID of the folder where the dashboard is stored."
  }

  dimension: folder_name {
    type: string
    sql: ${TABLE}.folder_name ;;
    html: <a href="https://deel.cloud.looker.com/boards/{{ folder_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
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

  dimension: dashboard_title {
    type: string
    sql: ${TABLE}.dashboard_title ;;
    html: <a href="https://deel.cloud.looker.com/dashboards/{{ dashboard_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The title of the dashboard."
  }

  dimension: dashboard_description {
    type: string
    sql: ${TABLE}.dashboard_description ;;
    description: "A description of the dashboard."
  }

  dimension: item_view_count {
    type: number
    sql: ${TABLE}.item_view_count ;;
    description: "Number of times content has been viewed, if present."
  }

  dimension: item_favorite_count {
    type: number
    sql: ${TABLE}.item_favorite_count ;;
    description: "Number of times content has been favorited, if present."
  }

  dimension: was_used_in_the_last_90_days {
    label: "Was Used in the last 90 Days?"
    type: yesno
    sql: ${TABLE}.was_used_in_the_last_90_days ;;
    description: "Boolean flagging if element was used in the last 90 days"
  }

  dimension_group: last_dashboard_query_ran_at {
    type: time
    datatype: timestamp
    timeframes: [
      date
    ]
    sql: ${TABLE}.last_dashboard_query_ran_at ;;
    description: "Timestamp of when the last dashboard query was executed."
  }

  dimension: days_since_last_dashboard_query_ran {
    type: number
    sql: ${TABLE}.days_since_last_dashboard_query_ran ;;
    description: "Time elapsed since the last dashboard query was run"
  }

#}

}
