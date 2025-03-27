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
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: role_card_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.role_card_id ;;
    description: "The career path ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID of the career path"
  }

  dimension: career_path_name {
    type: string
    sql: ${TABLE}.career_path_name ;;
    description: "The career path name"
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
    description: "career path created at timestamp"
  }

  dimension: career_framework_name {
    type: string
    sql: ${TABLE}.career_framework_name ;;
    description: "Career Framework name"
  }

  dimension: role_card_group_id {
    type: string
    sql: ${TABLE}.role_card_group_id ;;
    description: "Career Framework ID"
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
    description: "The name of the career leveling framework"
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
    description: "Career leveling created at timestamp"
  }

#}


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
