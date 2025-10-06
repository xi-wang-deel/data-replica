view: fact_deel_hr_analytics_dashboards {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_deel_hr_analytics_dashboards
   -- if prod -- analytics.deel_hr.fact_deel_hr_analytics_dashboards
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

  dimension: dashboard_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.dashboard_id ;;
    description: "The unique identifier for the dashboard."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The identifier for the organization associated with the dashboard."
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "The identifier for the profile associated with the dashboard."
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "A textual description of the dashboard, providing details about its purpose or content."
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The name of the dashboard."
  }

  dimension: color {
    type: string
    sql: ${TABLE}.color ;;
    description: "The color associated with the dashboard, typically used for UI or categorization purposes."
  }

  dimension: icon {
    type: string
    sql: ${TABLE}.icon ;;
    description: "The icon associated with the dashboard, typically used for visual representation in the UI."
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
    description: "The timestamp when the dashboard was marked as deleted."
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
    description: "The timestamp when the dashboard was created."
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
    description: "The timestamp when the dashboard was last updated."
  }

  dimension: total_views {
    type: number
    sql: ${TABLE}.total_views ;;
    description: "Number of times the dashboard was viewed in the last 365 days."
  }

  dimension: total_unique_viewers {
    type: number
    sql: ${TABLE}.total_unique_viewers ;;
    description: "Number of distinct profiles that have viewed the dashboard in the last 365 days."
  }
#}

}
