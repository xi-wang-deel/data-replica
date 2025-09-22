include: "../base/reconciliation_g2n_payroll.view.lkml"
view: +reconciliation_g2n_payroll {


##################
#---VIEW ADMIN---#
##################

## Owner: Mariia Khafizova
## Created date:19/09/25;;
## Updated date:19/09/25;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: []
  }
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

  measure: sum_gross_pay {
    type: sum
    group_label: "G2N amounts"
    value_format_name: decimal_0
    sql: ${gross_pay} ;;
    description: "Sum: total amount of money earned by an employee before any deductions"
  }

  measure: sum_er_contribution {
    type: sum
    group_label: "G2N amounts"
    value_format_name: decimal_0
    sql: ${er_contribution} ;;
    description: "Sum: amount paid by the employer towards benefits in addition to the employee's regular salary"
  }

  measure: sum_ee_contribution {
    type: sum
    group_label: "G2N amounts"
    value_format_name: decimal_0
    sql: ${ee_contribution} ;;
    description: "Sum: employee contribution: sum across contribution fields containing 'EE'"
  }

  measure: sum_sc_amount_payroll_contributions_liability {
    type: sum
    group_label: "Netsuite amounts"
    value_format_name: decimal_0
    sql: ${sc_amount_payroll_contributions_liability} * (-1) ;;
    description: "Sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group"
  }

  measure: sum_sc_amount_er_contributions_pl {
    type: sum
    group_label: "Netsuite amounts"
    value_format_name: decimal_0
    sql: ${sc_amount_er_contributions_pl} * (-1) ;;
    description: "Sum of subsidiary_currency_amount for accounts in ER Contributions PL group"
  }

  measure: sum_sc_amount_gross_salary_pl {
    type: sum
    group_label: "Netsuite amounts"
    value_format_name: decimal_0
    sql: ${sc_amount_gross_salary_pl} * (-1) ;;
    description: "Sum of subsidiary_currency_amount for accounts in Gross Salary PL group"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
