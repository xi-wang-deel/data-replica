view: fact_ops_workbench__team_roles {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench__team_roles
   -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench__team_roles
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 07/05/24
## Updated date: 07/05/24
## Description: Serving as the team and role table for workbench data which connects to workbench user_ids across all workbench tables. This model introduces team names and roles to each of the user_ids

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: team_user_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.team_user_id ;;
    description: "ops team users PK"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Reference to the Ops User entity"
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: "Reference to the Ops team"
  }

  dimension: role_id {
    type: string
    sql: ${TABLE}.role_id ;;
    description: "Reference to the Ops Role entity"
  }

  dimension: ops_role_name {
    type: string
    sql: ${TABLE}.ops_role_name ;;
    description: "Ops role name"
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "Team name"
  }

  dimension: ongoing_task_capacity {
    type: number
    sql: ${TABLE}.ongoing_task_capacity ;;
    description: "The max number of ongoing tasks that can be assigned to an agent"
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
    description: "Timestamp from when the OPS team was created."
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
    description: "Timestamp from the last time the OPS team was updated."
  }

#}

}
