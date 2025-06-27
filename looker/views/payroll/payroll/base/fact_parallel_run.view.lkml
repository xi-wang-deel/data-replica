view: fact_parallel_run {
  label: "fact_parallel_run"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_parallel_run
   -- if prod -- analytics.payroll.fact_parallel_run
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date: 2025-05-05;;
## Updated date: 2025-05-05;;
## Description: This table contains the details of a parallel comparison run, including information about the comparison mapping, legal entity, payroll events, success or failure status, threshold values, and timestamps for completion and data upload;;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: comparison_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.comparison_id;;
    description: "The comparison mapping this entry belongs to"
  }
  dimension_group: comparison_run_completed {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.comparison_run_completed_at AS TIMESTAMP_NTZ);;
    description: "Timestamp indicating when the comparison run was completed"
  }
  dimension: comparison_run_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.comparison_run_id ;;
    description: "Id of the comparison run"
  }
  dimension: errors {
    type: string
    group_label: "Comparison Status"
    sql: ${TABLE}.errors ;;
    description: "Error messages encountered during the comparison run process"
  }
  dimension_group: icp_g2n_uploaded {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.icp_g2n_uploaded_at AS TIMESTAMP_NTZ) ;;
    description: "Timestamp indicating when the ICP G2N data was uploaded"
  }
  dimension: is_comparison_run_finished {
    type: yesno
    group_label: "Comparison Status"
    sql: ${TABLE}.is_comparison_run_finished ;;
    description: "Boolean flag indicating whether the comparison run has finished processing"
  }
  dimension: is_comparison_run_successful {
    type: yesno
    group_label: "Comparison Status"
    sql: ${TABLE}.is_comparison_run_successful ;;
    description: "Boolean flag indicating whether the comparison run was successful or failed"
  }
  dimension: legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "The legal entity this comparison belongs to"
  }
  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Identifier of the payroll cycle associated with this comparison"
  }
  dimension: threshold_value {
    type: number
    group_label: "Comparison Settings"
    sql: ${TABLE}.threshold_value ;;
    description: "Value past which a comparison is considered a failure"
  }
  dimension: created_by_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.created_by_user_id ;;
    description: "User ID of PIM that performed the parallel run comparison"
  }


#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_parallel_run_comparison_used {
    type: yesno
    group_label: "Comparison Settings"
    sql: CASE WHEN ${TABLE}.comparison_run_id IS NOT NULL THEN TRUE ELSE FALSE END;;
    description: "Value past which a comparison is considered a failure"

  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_parallel_runs_comparison {
    label: "Count Payroll Cycles that used Payroll Run Comparison"
    description: "Number of payroll cycles where parallel run comparison was used"
    type: count_distinct
    sql: ${payroll_event_id} ;;
  }

  measure: avg_minutes_to_compare {
    label: "AVG Minutes to Compare"
    description: "AVG Minutes from ICP Upload to Comparison"
    type: average
    sql: DATEDIFF('minute', CAST(${TABLE}.icp_g2n_uploaded_at AS TIMESTAMP_NTZ), CAST(${TABLE}.comparison_run_completed_at AS TIMESTAMP_NTZ)) ;;
  }

  measure: count_payroll_cycles_with_errors {
    label: "Count Payroll Cycles with Errors"
    description: "Number of Payroll Cycles that had Errors"
    type: count_distinct
    sql: ${payroll_event_id} ;;
    filters: [errors: "-NULL"]
  }

}

#}
