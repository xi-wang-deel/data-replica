view: dim_hris_data_change_policy_countries {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.DIM_HRIS_DATA_CHANGE_POLICY_COUNTRIES
   -- if prod -- analytics.deel_hr.DIM_HRIS_DATA_CHANGE_POLICY_COUNTRIES
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:27/11/24;;
## Updated date:27/11/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }
  dimension: country_status {
    type: string
    sql: ${TABLE}."COUNTRY_STATUS" ;;
    description: "Whether that policy is enabled or disabled for that country."
  }
  dimension: data_change_policy_field_country_id {
    type: string
    primary_key: yes
    description: "Primary key"
    sql: ${TABLE}."DATA_CHANGE_POLICY_FIELD_COUNTRY_ID" ;;
  }
  dimension: data_change_policy_field_id {
    type: string
    sql: ${TABLE}."DATA_CHANGE_POLICY_FIELD_ID" ;;
    description: "FK for each field of each data change policy."
  }
#}

##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
  }

  measure: count_countries {
    hidden: no
    type: count_distinct
    sql: ${country_code} ;;
  }


#}

}
