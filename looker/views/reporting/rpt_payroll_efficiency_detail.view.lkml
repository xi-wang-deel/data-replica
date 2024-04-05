view: rpt_payroll_efficiency_detail {
  label: "rpt_payroll_efficiency_detail"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.rpt_payroll_efficiency_detail
    -- if prod -- analytics.dbt_payroll.rpt_payroll_efficiency_detail
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Kamau Waiharo ;;
## Created date:02/02/2024;;
## Updated date:14/02/24;;
## Description:'this view stores core payroll efficiency metrics';;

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

  dimension: month {
    type: date_month
    sql: ${TABLE}.date_month ;;
    description: "the month of the year"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "country code"
  }

  dimension: country_maturity {
    type: string
    sql: ${TABLE}.country_maturity ;;
    description: "Core payroll efficiency country maturity levels"
  }

  dimension: is_payroll_software_in_house {
    type: yesno
    sql: ${TABLE}.is_payroll_software_in_house ;;
    description: "Payroll Software Is In-house"
  }

  dimension: is_gp_active {
    type: yesno
    sql: ${TABLE}.is_gp_active ;;
    description: "Is GP Active"
  }

  dimension: common_cycle_type {
    type: string
    sql: ${TABLE}.common_cycle_type ;;
    description: "Most common cycles type per month in each country"
  }

  dimension: e2e_cycles_per_month {
    type: number
    sql: ${TABLE}.count_cycles_per_month ;;
    description: "Number of end to end cycles (based on most common cycle type) per month in each country"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count_prms{
    type: sum
    label: "Count PRMs"
    sql: ${TABLE}.count_prms;;
    description: "The number of PRMs"
  }

  measure: count_gp_active_contracts{
    type: sum
    label: "Count Active GP Contracts"
    sql: ${TABLE}.count_gp_active_contracts;;
    description: "The number of Active GP Contracts"
  }

  measure: count_eor_active_contracts{
    type: sum
    label: "Count Active EOR Contracts"
    sql: ${TABLE}.count_eor_active_contracts;;
    description: "The number of Active EOR Contracts"
  }

  measure: count_gp_payslips{
    type: sum
    label: "Count GP Payslips"
    sql: ${TABLE}.count_gp_payslips;;
    description: "The number of GP Payslips"
  }

  measure: count_eor_payslips{
    type: sum
    label: "Count EOR Payslips"
    sql: ${TABLE}.count_eor_payslips;;
    description: "The number of EOR Payslips"
  }

  measure: count_prm_tickets{
    type: sum
    label: "Count PRM Tickets"
    sql: ${TABLE}.ticket_count;;
    description: "The number of Tickets Escalated to PRMs"
  }

  measure: sum_days_to_solve{
    type: sum
    label: "Sum Days to Solve"
    sql: ${TABLE}.sum_days_to_solve;;
    description: "The total number of days to solve Tickets Escalated to PRMs"
  }

  measure: prev_count_prms{
    type: sum
    label: "Previous Month Count PRMs"
    sql: ${TABLE}.prev_count_prms;;
    description: "The previous month's number of PRMs on and after Jan 2024 based on [Master] Country Teams V3 google sheets "
  }

  measure: prev_count_gp_payslips{
    type: sum
    label: "Previous Month Count GP Payslips"
    sql: ${TABLE}.prev_count_gp_payslips;;
    description: "The previous month's number of GP Payslips"
  }

  measure: prev_count_eor_payslips{
    type: sum
    label: "Previous Month Count EOR Payslips"
    sql: ${TABLE}.prev_count_eor_payslips;;
    description: "The previous month's number of EOR Payslips."
  }

  measure: count_active_eor_gp_entities{
    type: sum
    label: "Count Active EOR & GP Entities"
    sql: ${TABLE}.count_active_eor_gp_entities;;
    description: "The number of active GP and EOR Entities."
  }

  measure: count_eor_gp_payroll_cycles{
    type: sum
    label: "Count EOR & GP Payroll cycles"
    sql: ${TABLE}.count_eor_gp_payroll_cycles;;
    description: "The number of GP and EOR Payroll Cycles."
  }


#}

}
