include: "/looker/views/dbt_payroll/payroll/base/*.view.lkml"
view: +gross_to_net_payroll_report_items {

#########################
#---CUSTOM DIMENSIONS---#
#########################


#########################
#---CUSTOM MEASURES---#
#########################

  measure: count_g2n_contract {
    type: count_distinct
    sql: ${contract_oid} ;;
    label: "Count G2N Contracts"
    description: "NumberNumbers of contracts present in the G2N file"
  }

}
