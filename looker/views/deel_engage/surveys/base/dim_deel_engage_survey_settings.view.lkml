view: dim_deel_engage_survey_settings {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_survey_settings
   -- if prod -- analytics.engage.dim_deel_engage_survey_settings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/06/24;;
## Updated date:12/06/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: survey_setting_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.survey_setting_id ;;
    description: "The survey setting ID"
  }

  dimension: survey_id {
    type: string
    sql: ${TABLE}.survey_id ;;
    description: "The Survey ID"
  }

  dimension: survey_setting_type_slug {
    type: string
    sql: ${TABLE}.survey_setting_type_slug ;;
    description: "The Survey setting type slug"
  }

  dimension: survey_setting_value {
    type: string
    sql: ${TABLE}.survey_setting_value ;;
    description: "The survey setting value"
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
    description: "The survey setting created timestamp"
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
    description: "The survey setting updated timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_survey_settings {
    type: count_distinct
    sql: ${TABLE}.survey_setting_id ;;
    description: "The count of survey settings"
  }

#}

}
