view: rpt_payroll_efficiency_detail {
  label: "rpt_payroll_efficiency_detail"
  sql_table_name: dbt_payroll.rpt_payroll_efficiency_detail;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Kamau Waiharo ;;
## Created date:02/02/2024;;
## Updated date:02/02/24;;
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
