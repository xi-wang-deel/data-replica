include: "/looker/views/dbt_deel_payroll_qa/base/payroll_qa_flags.view.lkml"
view: +payroll_qa_flags {

  ############## CUSTOM DIMENSIONS ###################



  ############## MEASURES ###################

  measure: count_contract {
    type: count_distinct
    description: "Number of contracts OIDs with flag"
    sql: ${contract_oid} ;;
  }

  measure: flag_solved {
    type: count
    description: "Number of flags with status SOLVED"
    filters: [flag_status: "solved"]
  }

  measure: flag_overruled {
    type: count
    description: "Number of flags with status OVERRULED"
    filters: [flag_status: "overruled"]
  }

  measure: flag_pending {
    type: count
    description: "Number of flags with status PENDING"
    filters: [flag_status: "pending"]
  }

}
