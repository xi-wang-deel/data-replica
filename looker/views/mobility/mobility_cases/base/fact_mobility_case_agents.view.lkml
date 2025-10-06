view: fact_mobility_case_agents {
  sql_table_name: 
   -- if dev -- dev_analytics.mobility.fact_mobility_case_agents
   -- if prod -- analytics.mobility.fact_mobility_case_agents
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:05/22/25;;
## Updated date:05/22/25;;
## Description:'This model creates a view for mobility case agents, to get a full overview of all agents associated with a case.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "A unique identifier for each case-agent relationship, generated as a surrogate key."
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Foreign key of the case associated with the agent."
  }

  dimension: agent_id {
    type: string
    sql: ${TABLE}.agent_id ;;
    description: "Foreign key of the agent assigned to the case."
  }

  dimension: agent_name {
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the agent assigned to the case."
  }

  dimension: agent_role {
    type: string
    sql: ${TABLE}.agent_role ;;
    description: "Agent role"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID to which the creation setting belongs inside the public schema. This is a foreign key to the public.organizations table."
  }

  dimension_group: case_agent_created_at {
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
    sql: ${TABLE}.case_agent_created_at ;;
    description: "Creation date of the row in the source system."
  }

  dimension_group: case_agent_updated_at {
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
    sql: ${TABLE}.case_agent_updated_at ;;
    description: "Update date of the row in the source system."
  }

#}

}
