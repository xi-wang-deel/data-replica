view: fact_deel_engage_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_assignments
   -- if prod -- analytics.engage.fact_deel_engage_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key"
  }

  dimension: assignment_id {
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "The unique key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization id"
  }

  dimension: supplementary_assignment_id {
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "ID is linked to career role card level id and review feedback cycle company user id. Filter on assignment type"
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
    description: "The timestamp when the assignment was created"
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
    description: "The timestamp when the assignment was last updated"
  }

  dimension: company_user_id {
    type: string
    sql: ${TABLE}.company_user_id ;;
    description: "The unique key"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "A unique identifier for the user within the Zavvy system"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for the company within the Zavvy system"
  }

  dimension: assignment_type {
    type: string
    sql: ${TABLE}.assignment_type ;;
    description: "the type of the product used"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
