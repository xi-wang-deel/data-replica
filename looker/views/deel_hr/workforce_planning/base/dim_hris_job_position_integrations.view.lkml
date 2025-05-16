view: dim_hris_job_position_integrations {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.dim_hris_job_position_integrations
   -- if prod -- analytics.deel_hr.dim_hris_job_position_integrations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/16/25;;
## Updated date:05/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_job_position_integration_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.hris_job_position_integration_id ;;
    description: "PK of the table. Multiple possible ATS integrations per Job Position."
  }

  dimension: hris_job_position_id {
    type: string
    sql: ${TABLE}.hris_job_position_id ;;
    description: "FK to hris_job_positions."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "FK to organizations."
  }

  dimension: ats_integration_id {
    type: string
    sql: ${TABLE}.ats_integration_id ;;
    description: "ID of the ATS integration."
  }

  dimension: ats_integration_type {
    type: string
    sql: ${TABLE}.ats_integration_type ;;
    description: "ATS the job position is integrated with."
  }

  dimension: hris_job_position_integration_status {
    type: string
    sql: ${TABLE}.hris_job_position_integration_status ;;
    description: "Status of the integration, active or archived."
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
    description: "Creation time"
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
    description: "Last update time"
  }

#}
  measure: count {
    type: count
    description: "Total count of job position integrations."
  }
}
