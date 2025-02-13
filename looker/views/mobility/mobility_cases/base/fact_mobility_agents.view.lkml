view: fact_mobility_agents {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_agents
   -- if prod -- analytics.mobility.fact_mobility_agents
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/13/25;;
## Updated date:02/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: agent_id {
    type: string
    sql: ${TABLE}.agent_id ;;
    description: "Mobility agent id"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Profile id for an agent, a foreign key to the profile model"
  }

  dimension: public_profile_id {
    type: string
    sql: ${TABLE}.public_profile_id ;;
    description: "public profile identifier of the agent"
  }

  dimension: role {
    type: string
    sql: ${TABLE}.role ;;
    description: "Agent role"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "current status of the record"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "type of record"
  }

  dimension: is_internal {
    type: yesno
    sql: ${TABLE}.is_internal ;;
    description: "boolean for the agent belonging to the Deel Organization"
  }

  dimension_group: last_assigned_at {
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
    sql: ${TABLE}.last_assigned_at ;;
    description: "timestamp of the record last assingment date"
  }

  dimension_group: inactive_expiration_date {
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
    sql: ${TABLE}.inactive_expiration_date ;;
    description: "timestamp of record expiration date"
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
    description: "Timestamp when agent was created"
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
    description: "Timestamp when agent was updated"
  }

#}

}
