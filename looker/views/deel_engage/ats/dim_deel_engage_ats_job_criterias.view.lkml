view: dim_deel_engage_ats_job_criterias {
  sql_table_name: 
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_job_criterias
   -- if prod -- analytics.engage.dim_deel_engage_ats_job_criterias
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:06/05/25;;
## Updated date:06/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: job_criterias_id {
    type: string
    sql: ${TABLE}.job_criterias_id ;;
    description: "Primary key"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "Job ID the job criteria belongs to"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "Title of the Job Criteria"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of the Job Criteria"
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
    description: "Creation timestamp"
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
    description: "Last update timestamp"
  }

#}

}