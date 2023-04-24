include: "/looker/views/dbt_product/global_payroll/base/dim_gp_employments.view.lkml"
view: +dim_gp_employments {

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
  }

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [actual_contract_status: "in_progress"]
    description: "count of gp contracts that are in the current payroll cycle"
  }

}
