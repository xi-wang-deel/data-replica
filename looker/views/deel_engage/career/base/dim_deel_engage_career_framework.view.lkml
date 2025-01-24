view: dim_deel_engage_career_framework {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_career_framework
   -- if prod -- analytics.engage.dim_deel_engage_career_framework
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/26/24;;
## Updated date:12/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: role_card_id {
    type: number
    sql: ${TABLE}.role_card_id ;;
    description: "A unique identifier for each role card"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for the company associated with the role card"
  }

  dimension: career_path_name {
    type: string
    sql: ${TABLE}.career_path_name ;;
    description: "The title of the role card"
  }

  dimension_group: career_path_created_at {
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
    sql: ${TABLE}.career_path_created_at ;;
    description: "Timestamp when the role card was created"
  }

  dimension: career_framework_name {
    type: string
    sql: ${TABLE}.career_framework_name ;;
    description: "The name of the role card group"
  }

  dimension: role_card_group_id {
    type: number
    sql: ${TABLE}.role_card_group_id ;;
    description: "A unique identifier for the role card group"
  }

  dimension_group: career_framework_created_at {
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
    sql: ${TABLE}.career_framework_created_at ;;
    description: ""
  }

  dimension: career_leveling_structure_name {
    type: string
    sql: ${TABLE}.career_leveling_structure_name ;;
    description: "Name of the career leveling framework"
  }

  dimension_group: career_leveling_structure_created_at {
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
    sql: ${TABLE}.career_leveling_structure_created_at ;;
    description: "Timestamp when the framework was created"
  }

##################
#---MEASURES---#
##################

  measure: count_career_paths {
    type: count_distinct
    sql: ${TABLE}.role_card_id ;;
    description: "Count of Career Paths"
  }

  measure: count_career_frameworks {
    type: count_distinct
    sql: ${TABLE}.role_card_group_id ;;
    description: "A count of unique identifier for career frameworks (role card groups)"
  }

#}

}
