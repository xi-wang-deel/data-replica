view: dim_dfsworkplace_arrangements {
  sql_table_name:
   -- if dev -- dev_analytics.eor.dim_dfsworkplace_arrangements
   -- if prod -- analytics.eor.dim_dfsworkplace_arrangements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:08/28/25;;
## Updated date:08/28/25;;
## Description:'DFS EOR information.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: dfsworkplace_arrangement_id {
    type: string
    sql: ${TABLE}.dfsworkplace_arrangement_id ;;
    description: "Unique identifier"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract that the DFS Workplace Arrangement applies to"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization that the DFS Workplace Arrangement applies to"
  }

  dimension: work_site {
    type: string
    sql: ${TABLE}.work_site ;;
    description: "Details of the field work"
  }

  dimension: workplace_arrangement_type {
    type: string
    sql: ${TABLE}.workplace_arrangement_type ;;
    description: "Type of workplace arrangement"
  }

  dimension: tax {
    type: string
    sql: ${TABLE}.tax ;;
    description: "Tax basis of the field work"
  }

  dimension: job_category {
    type: string
    sql: ${TABLE}.job_category ;;
    description: "Job category of the field work"
  }

  dimension: frequency {
    type: string
    sql: ${TABLE}.frequency ;;
    description: "Salary frequency of the field work"
  }

  dimension: working_days_per_month {
    type: number
    sql: ${TABLE}.working_days_per_month ;;
    description: "Working days per month of the field work"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "Salary of the field work"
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
    description: "Timestamp when the workplace arrangement was created"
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
    description: "Timestamp when the workplace arrangement was updates"
  }

#}

}
