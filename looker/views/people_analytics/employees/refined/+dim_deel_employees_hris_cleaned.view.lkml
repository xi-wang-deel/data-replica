include: "../base/dim_deel_employees_hris_cleaned.view.lkml"
view: +dim_deel_employees_hris_cleaned {
  
  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }
  
  measure: count {
    label: "Number of Workers"
    type: count
    drill_fields: [detail*]
    description: "Number of workers"
  }
  
  measure: number_of_active_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [worker_status: "active"]
    drill_fields: [detail*]
    description: "Number of Workers that are active in the current day"
  }
  
  measure: number_of_terminated_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [worker_status: "terminated"]
    drill_fields: [detail*]
    description: "Number of Workers that were terminated. It doesn't take into account multiples contract for the same person"
  }
  
  measure: number_of_onboarding_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [detailed_status: "onboarding"]
    drill_fields: [detail*]
    description: "Number of Workers that are currently onboarding"
  }
  
}
