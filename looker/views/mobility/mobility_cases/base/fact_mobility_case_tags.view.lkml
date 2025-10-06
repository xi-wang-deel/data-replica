view: fact_mobility_case_tags {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_case_tags
   -- if prod -- analytics.mobility.fact_mobility_case_tags
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/09/25;;
## Updated date:01/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_tag_id {
    type: string
    sql: ${TABLE}.case_tag_id ;;
    primary_key: yes
    description: "Unique Id for the record"
  }

  dimension: tag_id {
    type: string
    sql: ${TABLE}.tag_id ;;
    description: "Unique ID for the record"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "unique id for the record"
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}.tag_name ;;
    description: "Name for the record"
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
    description: "timestamp for record creation"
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
    description: "timestamp for record last update"
  }

  measure: number_tags {
    type: count_distinct
    sql: ${case_tag_id} ;;
    description: "Measure for number of Tags"
  }

  measure: number_cases_with_tags {
    type: count_distinct
    sql: ${case_id} ;;
    description: "Measure for number of Cases with Tags"
  }

#}

}
