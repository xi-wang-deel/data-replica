view: dim_deel_engage_folders {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_folders
   -- if prod -- analytics.engage.dim_deel_engage_folders
   ;;
  
##################
#---VIEW ADMIN---#
##################
  
#{
  
## Owner:'PABLO_MARTINEZ' ;;
## Created date:09/15/25;;
## Updated date:09/15/25;;
## Description:'';;
  
#}
  
##################
#---DIMENSIONS---#
##################
  
#{
  
  dimension: folder_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.folder_item_id ;;
    description: "Primary key (UUID)"
  }

  dimension: folder_id {
    type: string
    sql: ${TABLE}.folder_id ;;
    description: "Primary key (UUID)"
  }
  
  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the Organization that owns folder"
  }
  
  dimension: item_id {
    type: string
    sql: ${TABLE}.item_id ;;
    description: "ID of the associated item (Journey, Folder etc.) for the FolderItem"
  }
  
  dimension: item_type_slug {
    type: string
    sql: ${TABLE}.item_type_slug ;;
    description: "Type of the associated item (Journey, Folder etc.) for the FolderItem"
  }
  
  dimension: item_created_by_user_id {
    type: string
    sql: ${TABLE}.item_created_by_user_id ;;
    description: "ID of the org user who created the folder-item"
  }
  
  dimension: folder_title {
    type: string
    sql: ${TABLE}.folder_title ;;
    description: "Folder title"
  }
  
  dimension: folder_description {
    type: string
    sql: ${TABLE}.folder_description ;;
    description: "Folder description"
  }
  
  dimension: folder_created_by_user_id {
    type: string
    sql: ${TABLE}.folder_created_by_user_id ;;
    description: "ID of the org user who created the folder"
  }
  
  dimension_group: item_created_at {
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
    sql: ${TABLE}.item_created_at ;;
    description: "Time of creation"
  }
  
  dimension_group: folder_created_at {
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
    sql: ${TABLE}.folder_created_at ;;
    description: "Time of creation"
  }
  
#}
  
}