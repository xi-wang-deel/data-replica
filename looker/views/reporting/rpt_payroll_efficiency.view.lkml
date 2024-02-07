
view: rpt_payroll_efficiency {
  label: "rpt_payroll_efficiency"
  sql_table_name: dbt_payroll.rpt_payroll_efficiency ;;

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
    description: "the month of the payroll cycle"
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

#}

}
