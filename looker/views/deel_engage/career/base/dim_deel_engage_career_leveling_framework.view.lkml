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
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: role_card_level_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.role_card_level_id ;;
    description: "A unique identifier for each role card level"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for each company"
  }

  dimension: career_level_name {
    type: string
    sql: ${TABLE}.career_level_name ;;
    description: "The title of the role card level"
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
    description: "Timestamp when the role card level was created"
  }

  dimension: career_leveling_structure_name {
    type: string
    sql: ${TABLE}.career_leveling_structure_name ;;
    description: "Name of the career leveling structure"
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
    description: "Timestamp when the framework level was created"
  }

  dimension: career_leveling_structure_type {
    type: string
    sql: ${TABLE}.career_leveling_structure_type ;;
    description: "Type of the career leveling structure"
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  measure: count_role_card_levels  {
    type: count_distinct
    sql: ${TABLE}.role_card_level_id;;
    description: "Count of unique role card level ids"
  }

#}

}
