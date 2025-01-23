view: parameters_revops {

  parameter: sales_heirarchy_rollup {
    group_label: "RevOps Parameters"
    type: string
    allowed_value: {label: "Sales Leader" value: "Sales Leader"}
    allowed_value: {label: "Region" value: "Region"}
    allowed_value: {label: "Segment" value: "Segment"}
  }

  parameter: metric_aggregation_level {
    group_label: "RevOps Parameters"
    type: string
    #type: unquoted
    allowed_value: {label: "MTD" value: "MTD"}
    allowed_value: {label: "Total Month" value: "TotalMonth"}
  }

}
