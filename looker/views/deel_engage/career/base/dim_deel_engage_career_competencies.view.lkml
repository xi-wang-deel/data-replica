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
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: competency_id {
    hidden: yes
    type: number
    sql: ${TABLE}.competency_id ;;
    description: "A unique identifier for the competency"
  }

  dimension: role_card_id {
    type: number
    sql: ${TABLE}.role_card_id ;;
    description: "Unique identifier for the associated role card"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for the company associated with this competency"
  }

  dimension: competency_title {
    type: string
    sql: ${TABLE}.competency_title ;;
    description: "The title of the competency"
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
    description: "Timestamp when the competency was created"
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
    description: "Timestamp when the competency was last updated"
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
