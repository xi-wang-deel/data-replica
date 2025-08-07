view: fact_parent_child_organizations {
  sql_table_name: 
   -- if dev -- dev_analytics.connectivity.fact_parent_child_organizations
   -- if prod -- analytics.connectivity.fact_parent_child_organizations
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARCO_MONG' ;;
## Created date:08/06/25;;
## Updated date:08/06/25;;
## Description:'This model returns parent-child relationships between organizations, one row per relationship.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: number
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    hidden: yes
    description: "The unique identifier for each parent-child organization relationship record."
  }

  dimension: parent_organization_id {
    type: number
    sql: ${TABLE}.parent_organization_id ;;
    description: "The ID of the parent organization in the hierarchy relationship."
  }

  dimension: child_organization_id {
    type: number
    sql: ${TABLE}.child_organization_id ;;
    description: "The ID of the child organization in the hierarchy relationship."
  }

  dimension: hierarchy_status {
    type: string
    sql: ${TABLE}.hierarchy_status ;;
    description: "The status of the parent-child organization hierarchy relationship."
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
    description: "The timestamp when the row was created."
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
    description: "The timestamp when the row was updated."
  }

#}

##################
#---MEASUERS---#
##################
    
#{

#}

  measure: count_parent_organizations {
    type: count_distinct
    sql: ${parent_organization_id} ;;
    description: "Count distinct number of parent organizations"
  }

  measure: count_child_organizations {
    type: count_distinct
    sql: ${child_organization_id} ;;
    description: "Count distinct number of child organizations"
  }

}
