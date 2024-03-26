
view: rpt_payroll_efficiency {
  label: "rpt_payroll_efficiency"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.rpt_payroll_efficiency
    -- if prod -- analytics.dbt_payroll.rpt_payroll_efficiency
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Kamau Waiharo ;;
## Created date:01/09/2023;;
## Updated date:01/09/23;;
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
    primary_key: yes
    type: date_month
    sql: ${TABLE}.date_month ;;
    description: "the month of the payroll cycle."
  }



#}

##################
#----MEASURES----#
##################

#{

  measure: count_prms{
    type: sum
    label: "Count PRMs Historical"
    sql: ${TABLE}.count_prms;;
    description: "The number of PRMs before Jan 2024 bases on job title: historical data "
  }

  measure: count_master_prms{
    type: sum
    label: "Count Master PRMs"
    sql: ${TABLE}.count_master_prms;;
    description: "The number of PRMs on and after Jan 2024 based on [Master] Country Teams V3 google sheets "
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

  measure: prev_count_master_prms{
    type: sum
    label: "Previous Month Count Master PRMs"
    sql: ${TABLE}.prev_count_master_prms;;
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
    description: "The previous month's number of EOR Payslips"
  }

#}

}
