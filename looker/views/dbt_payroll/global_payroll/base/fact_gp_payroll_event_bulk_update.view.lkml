view: fact_gp_payroll_event_bulk_update {
  label: "fact_gp_payroll_event_bulk_update"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_gp_payroll_event_bulk_update
   -- if prod -- analytics.dbt_payroll.fact_gp_payroll_event_bulk_update
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/10/24;;
## Updated date: 05/10/24;;
## Description: 'Fact table with records of global payroll report update by client using the bulk update workflow';;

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

  dimension: payroll_event_bulk_update_log_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_bulk_update_log_id ;;
    description: "Table PK"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to payroll event model"
  }

  dimension: uploader_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.uploader_id ;;
    description: "Client user ID"
  }

  dimension: file_name_uploaded {
    type: string
    group_label: "Bulk report information"
    sql: ${TABLE}.file_name_uploaded ;;
    description: "Name of the file uploaded in the payroll report bulk edit flow"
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
    description: "Timestamp of when the payroll report volume was uploaded by the client"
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
