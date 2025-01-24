view: fact_custom_role_events {
  sql_table_name:
   -- if dev -- dev_analytics.platform.fact_custom_role_events
   -- if prod -- analytics.platform.fact_custom_role_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:12/12/24;;
## Updated date:12/12/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: event_id {
    type: string
    sql: ${TABLE}.event_id ;;
    primary_key: yes
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "ID of the profile associated with the custom role event."
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: "ID of the team (group) associated with the custom role event."
  }

  dimension: role_id {
    type: string
    sql: ${TABLE}.role_id ;;
    description: "ID of the role."
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}.event_type ;;
    description: "The type of event e.g `custom_role_created`, `custom_role_assigned`."
  }

  dimension: role_name {
    type: string
    sql: ${TABLE}.role_name ;;
    description: "The name of the role, e.g. `Manager`, `Head of Department` or `CEO`."
  }

  dimension: role_scope {
    type: string
    sql: ${TABLE}.role_scope ;;
    description: "Scope of the role which indicates the level of access or visibility for a user."
  }

  dimension: role_type {
    type: string
    sql: ${TABLE}.role_type ;;
    description: "Type of the role, can be `WORKER` or `CLIENT`."
  }

  dimension: role_description {
    type: string
    sql: ${TABLE}.role_description ;;
    description: "Description of the role"
  }

  dimension: permissions {
    type: string
    sql: ${TABLE}.permissions ;;
    description: "The permission sets associated with the role. These are specific actions or tasks that a user is allowed to perform."
  }

  dimension_group: event_created_at {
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
    sql: ${TABLE}.event_created_at ;;
    description: "The timestamp when the row was created."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_events {
    type: count_distinct
    description: "count distinct events"
    sql: ${event_id};;
  }

#}

}
