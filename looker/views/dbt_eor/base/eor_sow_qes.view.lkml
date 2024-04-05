view: eor_sow_qes {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_sow_qes
    -- if prod -- analytics.dbt_eor.eor_sow_qes
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:09/28/23;;
## Updated date:09/28/23;;
## Description: This table contains info about on platform and off platform QES (qualified electronig signatures);;

#}

##################
#------SETS------#
##################

#{

set: detail {
  fields: [
    qes_id,
    eor_sow_id,
    qes_status,
    is_on_platform,
    is_off_platform,
    created_time,
    updated_time
  ]
}

#}

##################
#---DIMENSIONS---#
##################

#{

dimension: qes_db_id {
  type: number
  primary_key: yes
  hidden: yes
  sql: ${TABLE}.qes_db_id ;;
  description: "Auto increment primary key of this table"
}

dimension: qes_id {
  type: string
  sql: ${TABLE}.qes_id ;;
  description: "QES ID - only applicable for on platform flow"
}

dimension: eor_sow_id {
  type: number
  sql: ${TABLE}.eor_sow_id ;;
  description: "SOW ID - foreign key to eor_sow table"
}

dimension: qes_verification_program_id {
  type: number
  sql: ${TABLE}.qes_verification_program_id ;;
  description: "ID of QES verification program - foreign key to qes_verification_programs table"
}

dimension: qes_status {
  type: string
  sql: ${TABLE}.qes_status ;;
  description: "Current status of QES - only applicable for on platform flow"
}

dimension: is_off_platform {
  type: yesno
  sql: ${TABLE}.is_off_platform ;;
  description: "Flag T/F indicating if QES is off platform"
}

dimension: is_on_platform {
  type: yesno
  sql: ${TABLE}.is_on_platform ;;
  description: "Flag T/F indicating if QES is on platform"
}

dimension_group: created {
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
  description: "Timestamp when QES record was created"
}

dimension_group: updated {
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
  description: "Timestamp when QES record was last updated"
}

#}

##################
#----MEASURES----#
##################

#{

measure: count {
  type: count
  drill_fields: [detail*]
}

#}

}
