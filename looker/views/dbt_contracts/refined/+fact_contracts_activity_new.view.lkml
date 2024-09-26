include: "/looker/views/dbt_contracts/base/fact_contracts_activity_new.view.lkml"

view: +fact_contracts_activity_new {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:07/05/24;;
## Updated date:07/05/24;;
## Description: 'This view consolidates main data points that exists at Contract granularity for each given calendar day';;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    group_label: "Date Aggregation"
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: timeframe_start_date {
    group_label: "Date Aggregation"
    type: date_time
    description: "Timeframe start date."
  }

  parameter: timeframe_end_date {
    type: date_time
    group_label: "Date Aggregation"
    description: "Timeframe end date."
  }

  dimension: dynamic_timeframe_date {
    type: string
    group_label: "Date Aggregation"
    sql:
        CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${date_raw}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${date_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${date_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${date_quarter}
        END ;;
  }

#}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: admin_web_link {
    group_label: "Contract Core Info"
    type: string
    sql: concat(${admin_dash_link}, '/details');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: admin_payslip_link {
    group_label: "Contract Core Info"
    type: string
    sql: concat(${admin_dash_link}, '/payslips');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }
  dimension: date_contract_id {
    type: string
    group_label: "Contract Core Info"
    sql: concat(${date_raw}, ${contract_id}) ;;
  }

  # rename to is_worker_remote or remove if possible
  dimension: is_remote {
    type: yesno
    group_label: "Worker fields"
    sql: ${country} != ${hiring_country} ;;
  }

  #remove as redundant
  dimension: is_start_date {
    type: yesno
    group_label: "Contract Core Info"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month', {% parameter timeframe_start_date %}) ;;
  }

  #remove as redundant
  dimension: is_end_date {
    type: yesno
    group_label: "Contract Core Info"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month',{% parameter timeframe_end_date %}) ;;
  }

  #remove as redundant
  dimension: is_between_start_end_date {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${date_raw} between date_trunc('month', {% parameter timeframe_start_date %}) and last_day({% parameter timeframe_end_date %}) ;;
  }

  #remove as redundant
  dimension: is_new {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${first_work_date_date} = ${date_raw} ;;
  }

  #remove as redundant
  dimension: is_ending {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${end_date_date} = ${date_raw} ;;
  }


  ############
  #---SETS---#
  ############

  #{

    # ----- Sets of fields for drilling ------
    set: detail {
      fields: [
        admin_dash_link,
        contract_id,
        eor_contracts.employment_country,
        contract_status,
        contract.client_signed_date,
        employee_contract.contractor_signed_date,
        eor_contracts.actual_start_date,
        eor_contracts.employee_legal_name,
        eor_contracts.employee_email,
        company_name,
        client_name,
        client_email,
        eor_name
      ]
    }

  #}

  #################
  #--- MEASURES ---#
  #################

  #{

    measure: count {
      type: count
      group_label: "Contract Info measures"
      description: "Count of every row"
      drill_fields: [detail*]
    }

    measure: distinct_count {
      type: count_distinct
      group_label: "Contract Info measures"
      sql: ${TABLE}."CONTRACT_ID" ;;
      description: "Count distinct contracts"
      drill_fields: [detail*]
    }

    measure: distinct_count_organizations {
      type: count_distinct
      group_label: "Organization measures"
      sql: ${TABLE}."ORGANIZATION_ID" ;;
      description: "Count distinct organizations"
      drill_fields: [detail*]
    }

    measure: total_annual_salary_usd {
      type: sum
      group_label: "Salary measures"
      description: "Sum of annluzaied compensation estimated in USD"
      sql: ${annualized_compensation_estimated_usd} ;;
    }

    measure: count_gp_contracts_using_time_off_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of gp contracts this month that have used time-off in the last 90 days"
      filters: [contract_type_main: "gp", has_time_off_activity_last_90d: "yes"]
    }

    measure: count_eor_contracts_using_time_off_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of eor contracts this month that have used time-off in the last 90 days"
      filters: [contract_type_main: "eor", has_time_off_activity_last_90d: "yes"]
    }

    measure: count_gp_contracts_active_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of gp contracts that are active in the given month"
      filters: [contract_type_main: "gp", is_active_on_date: "yes"]
    }

    measure: count_eor_contracts_active_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of eor contracts that are active in the given month"
      filters: [contract_type_main: "eor", is_active_on_date: "yes"]
    }

    measure: ratio_gp_active_monthly {
      group_label: "Time off measures"
      type: number
      value_format_name: percent_2
      description: "The percentage of active gp contracts that used time-off in the given month"
      sql: ${count_gp_contracts_using_time_off_monthly}/ NULLIF(${count_gp_contracts_active_monthly},0) ;;
    }

    measure: ratio_eor_active_monthly {
      group_label: "Time off measures"
      type: number
      value_format_name: percent_2
      description: "The percentage of active eor contracts that used time-off in the given month"
      sql: ${count_eor_contracts_using_time_off_monthly}/ NULLIF(${count_eor_contracts_active_monthly},0) ;;
    }

    measure: avg_annualized_earnings_usd {
      type: average
      label: "Average annualized earnings USD"
      group_label: "Compensation measures"
      sql: ${annualized_earnings_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Average annualized earnings in USD."
    }

    measure: median_annualized_earnings_usd {
      type: median
      label: "Median annualized earnings USD"
      group_label: "Compensation measures"
      sql: ${annualized_earnings_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Median annualized earnings in USD."
    }

    measure: avg_annualized_compensation_usd {
      type: average
      label: "Average annualized compensation USD"
      group_label: "Compensation measures"
      sql: ${annualized_compensation_estimated_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Average annualized compensation in USD."
    }

    measure: median_annualized_compensation_usd {
      type: median
      label: "Median annualized compensation USD"
      group_label: "Compensation measures"
      sql: ${annualized_compensation_estimated_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Median annualized compensation in USD."
    }

  #}
}
