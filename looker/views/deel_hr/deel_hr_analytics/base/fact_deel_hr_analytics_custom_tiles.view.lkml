view: fact_deel_hr_analytics_custom_tiles {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_deel_hr_analytics_custom_tiles
   -- if prod -- analytics.deel_hr.fact_deel_hr_analytics_custom_tiles
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:10/02/25;;
## Updated date:10/02/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: custom_tile_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.custom_tile_id ;;
    description: "The unique identifier for the custom tile."
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "The identifier for the profile associated with the custom tile."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The identifier for the organization associated with the custom tile."
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "A textual description of the custom tile, providing details about its purpose or content."
  }

  dimension: active_type {
    type: string
    sql: ${TABLE}.active_type ;;
    description: "The current active state or type of the custom tile (e.g., active, inactive)."
  }

  dimension: data_model {
    type: string
    sql: ${TABLE}.data_model ;;
    description: "The data model associated with the custom tile, defining its structure and relationships."
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The name of the custom tile."
  }

  dimension: is_favorite {
    type: yesno
    sql: ${TABLE}.is_favorite ;;
    description: "A boolean indicating whether the custom tile is marked as a favorite by the user."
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
    description: "The timestamp when the custom tile was created."
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "The timestamp when the custom tile was marked as deleted."
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the custom tile was last updated."
  }

  dimension: total_views {
    type: number
    sql: ${TABLE}.total_views ;;
    description: "Number of times the report was viewed in the last 365 days."
  }

  dimension: total_unique_viewers {
    type: number
    sql: ${TABLE}.total_unique_viewers ;;
    description: "Number of distinct profiles that have viewed the report in the last 365 days."
  }

#}
}
