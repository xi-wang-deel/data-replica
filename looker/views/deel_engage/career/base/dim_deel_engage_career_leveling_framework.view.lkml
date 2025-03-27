view: dim_deel_engage_career_leveling_framework {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_career_leveling_framework
   -- if prod -- analytics.engage.dim_deel_engage_career_leveling_framework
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

  dimension: role_card_level_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.role_card_level_id ;;
    description: "A unique identifier for each role card level"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID of the career path"
  }

  dimension: career_level_name {
    type: string
    sql: ${TABLE}.career_level_name ;;
    description: "the name of the career path level"
  }

  dimension_group: career_level_created_at {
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
    sql: ${TABLE}.career_level_created_at ;;
    description: "Fivetran created at timestamp"
  }

  dimension: career_leveling_structure_name {
    type: string
    sql: ${TABLE}.career_leveling_structure_name ;;
    description: "The name of the career level"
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
    description: "Career level framework created at timestamp"
  }

  dimension: career_leveling_structure_type {
    type: string
    sql: ${TABLE}.career_leveling_structure_type ;;
    description: "The career level label"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_role_card_levels  {
    type: count_distinct
    sql: ${TABLE}.role_card_level_id;;
    description: "Count of unique role card level ids"
  }

#}

}
