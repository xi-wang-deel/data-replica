view: rpt_mobility_linked_cases_groups {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_mobility.rpt_mobility_linked_cases_groups
   -- if prod -- analytics.rpt_mobility.rpt_mobility_linked_cases_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/27/25;;
## Updated date:02/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: group_id {
    type: string
    sql: ${TABLE}.group_id ;;
    description: "unique id for the record"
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
    description: "Timestamp for the record first created case"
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
    description: "Timestamp for the record last created case"
  }

  dimension: number_linked_cases {
    type: number
    sql: ${TABLE}.number_linked_cases ;;
    description: "total number of cases linked to the group"
  }

  dimension: number_dependent_linked_cases {
    type: number
    sql: ${TABLE}.number_dependent_linked_cases ;;
    description: "total number of dependent visa cases linked to the group"
  }

  dimension: number_quotes {
    type: number
    sql: ${TABLE}.number_quotes ;;
    description: "total number of quotes linked to the group"
  }

  dimension: is_bulk_quote {
    type: yesno
    sql: ${TABLE}.is_bulk_quote ;;
    description: "boolean for the whole group just having one quote"
  }

  dimension: visa_types {
    type: string
    sql: ${TABLE}.visa_types ;;
    description: "string with all the different visa types of the attached cases"
  }

  dimension: case_types {
    type: string
    sql: ${TABLE}.case_types ;;
    description: "string with all the different case types of the attached cases"
  }

#}

}
