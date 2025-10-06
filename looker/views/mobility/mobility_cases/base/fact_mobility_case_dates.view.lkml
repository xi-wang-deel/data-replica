view: fact_mobility_case_dates {
  sql_table_name: 
   -- if dev -- dev_analytics.mobility.fact_mobility_case_dates
   -- if prod -- analytics.mobility.fact_mobility_case_dates
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:05/22/25;;
## Updated date:05/22/25;;
## Description:'This model contains due_date entries added to a case. For example RFE Deadline, Visa appointment due_dates.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: case_date_id {
    type: string
    sql: ${TABLE}.case_date_id ;;
    primary_key: yes
    description: "Primary key for the case date record."
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Foreign key of the case associated with the date."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID to which the creation setting belongs inside the public schema. This is a foreign key to the public.organizations table."
  }

  dimension: case_date_name {
    type: string
    sql: ${TABLE}.case_date_name ;;
    description: "The name or label of the case date."
  }

  dimension: case_date_details {
    type: string
    sql: ${TABLE}.case_date_details ;;
    description: "Additional details or metadata associated with the case date."
  }

  dimension_group: case_date_created_at {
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
    sql: ${TABLE}.case_date_created_at ;;
    description: "Creation date of the row in the source system."
  }

  dimension_group: case_date_updated_at {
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
    sql: ${TABLE}.case_date_updated_at ;;
    description: "Update date of the row in the source system."
  }

  dimension_group: case_date_deleted_at {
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
    sql: ${TABLE}.case_date_deleted_at ;;
    description: "The timestamp when the record was marked as deleted in the source system."
  }

  dimension_group: case_date_due_date {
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
    sql: ${TABLE}.case_date_due_date ;;
    description: "The due date associated with the case."
  }

#}

}
