include: "../base/dim_hris_quality_model.view.lkml"
view: +dim_hris_quality_model.view {

    measure: count_deelers {
    label: "Count Deelers"
    type: count_distinct
    sql: ${worker_id} ;;
    description: "Count of distinct workers. Can be used to count how many errors we have by type, for example"
  }
}
