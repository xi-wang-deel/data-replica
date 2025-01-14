include: "/looker/views/people_analytics/base/fact_workers_daily_activity.view.lkml"

view: +fact_workers_daily_activity {

  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }
  

 }
