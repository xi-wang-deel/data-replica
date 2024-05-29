include: "/looker/views/dbt_deel_time_tracking/base/deel_time_tracking.view.lkml"
view: +deel_time_tracking_new {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:05/07/24;;
## Updated date:05/07/24;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{



#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{


#}

#################
#--- MEASURES ---#
#################

#{

  measure: distinct_count_time_tracking_contracts {
    type: count_distinct
    label: "Distinct Count - TT Contracts"
    description: "Distinct count of the Time tracking contracts"
    sql: ${contract_oid} ;;
    drill_fields: [detail*]
  }

  measure: distinct_count_shifts {
    type: count_distinct
    label: "Distinct Count - Shifts"
    description: "Distinct count of the shifts"
    sql: ${shift_id} ;;
    drill_fields: [detail*]
  }

  measure: distinct_count_schedules {
    type: count_distinct
    label: "Distinct Count - Schedules"
    description: "Distinct count of the Schedules"
    sql: ${schedule_id} ;;
    drill_fields: [detail*]
  }

  measure: distinct_count_time_tracking_contracts_with_at_least_one_shift {
    type: count_distinct
    label: "Distinct Count - TT Contracts with at least 1 Shift"
    description: "Distinct count of the Time tracking contracts with at least one Shift"
    sql: case when ${shift_id} is not null then ${contract_oid} end;;
    drill_fields: [detail*]
  }

  measure: distinct_count_time_tracking_contracts_with_schedule_assigned{
    type: count_distinct
    label: "Distinct Count - TT Contracts with Schedule Assigned"
    description: "Distinct count of the Time tracking contracts with Schedule Assigned"
    sql: case when ${schedule_id} is not null then ${contract_oid} end;;
    drill_fields: [detail*]
  }

  measure: distinct_count_time_tracking_contracts_payg{
    type: count_distinct
    label: "Distinct Count - TT PAYG Contracts"
    description: "Distinct count of the PAYG Time tracking contracts"
    sql: case when ${contract_type} = 'PAY_AS_YOU_GO_TIME_BASED' then ${contract_oid} end;;
    drill_fields: [detail*]
  }

  measure: distinct_count_contracts_with_shift_in_last_month{
    type: count_distinct
    label: "Distinct Count - Contracts with Shift in the last month"
    description: "Distinct count of contracts with at least one shift in the last 31 days"
    sql: case when ${has_shift_in_last_month} then ${contract_oid} end;;
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{


#}

}
