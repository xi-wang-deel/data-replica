view: dim_deel_engage_career_competencies {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_career_competencies
   -- if prod -- analytics.engage.dim_deel_engage_career_competencies
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: competency_id {
    type: string
    sql: ${TABLE}.competency_id ;;
    description: "Competency ID"
  }

  dimension: role_card_id {
    type: string
    sql: ${TABLE}.role_card_id ;;
    description: "The Career path competency career path ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Competency organization ID"
  }

  dimension: competency_title {
    type: string
    sql: ${TABLE}.competency_title ;;
    description: "Title of the competency"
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
    description: "The competency created at timestamp"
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
    description: "The competency updated at timestamp"
  }

#}


##################
#---MEASURES---#
##################

#{

  measure: count_competencies {
    type: count_distinct
    sql: ${TABLE}.competency_id ;;
    description: "Count of unique competencies"
  }

  measure: count_career_paths {
    type: count_distinct
    sql: ${TABLE}.role_card_id ;;
    description: "Count of unique career paths with competencies"
  }
#}

}
