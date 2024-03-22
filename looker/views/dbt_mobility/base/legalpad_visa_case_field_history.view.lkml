view: legalpad_visa_field_history {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.legalpad_visa_field_history
    -- if prod -- analytics.dbt_mobility.legalpad_visa_field_history
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:11/28/23;;
## Updated date:11/28/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_history_record_id {
    type: string
    sql: ${TABLE}.case_history_record_id ;;
    description: ""
  }

  dimension: sf_case_id {
    type: string
    sql: ${TABLE}.sf_case_id ;;
    description: ""
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}.created_by_id ;;
    description: ""
  }

  dimension: field {
    type: string
    sql: ${TABLE}.field ;;
    description: ""
  }

  dimension: data_type {
    type: string
    sql: ${TABLE}.data_type ;;
    description: ""
  }

  dimension: old_value {
    type: string
    sql: ${TABLE}.old_value ;;
    description: ""
  }

  dimension: new_value {
    type: string
    sql: ${TABLE}.new_value ;;
    description: ""
  }

  dimension_group: created_date {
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
    sql: ${TABLE}.created_date ;;
    description: ""
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
