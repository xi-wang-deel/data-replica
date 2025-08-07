view: dim_github_repository {
  view_label: "Repositories"
  sql_table_name: 
   -- if dev -- dev_analytics.data_internal.dim_github_repository
   -- if prod -- analytics.data_internal.dim_github_repository
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'SIMON_CHAMI' ;;
## Created date:08/07/25;;
## Updated date:08/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: repository_id {
    type: number
    sql: ${TABLE}.repository_id ;;
    description: "Unique identifier for the repository."
  }

  dimension: owner_id {
    type: number
    sql: ${TABLE}.owner_id ;;
    description: "ID of the user or organization that owns the repository."
  }

  dimension: repository_name {
    type: string
    sql: ${TABLE}.repository_name ;;
    description: "Short name of the repository."
  }

  dimension: repository_description {
    type: string
    sql: ${TABLE}.repository_description ;;
    description: "Short description of the repository's purpose or content."
  }

  dimension: repository_language {
    type: string
    sql: ${TABLE}.repository_language ;;
    description: "Primary programming language used in the repository."
  }

  dimension: is_archived {
    type: yesno
    sql: ${TABLE}.is_archived ;;
    description: "Boolean flag indicating whether the repository is archived."
  }

  dimension: is_private {
    type: yesno
    sql: ${TABLE}.is_private ;;
    description: "Boolean flag indicating whether the repository is private."
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of when the repository was created."
  }

  dimension: repository_topic {
    type: string
    sql: ${TABLE}.repository_topic ;;
    description: "The name of the topic/tag applied to the repository."
  }

#}

}