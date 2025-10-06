include: "../base/fact_compliance_certifications.view.lkml"
view: +fact_compliance_certifications {

  measure: number_of_active_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [worker_status: "active"]
    description: "Number of Workers that are active in the current day"
  }

}
