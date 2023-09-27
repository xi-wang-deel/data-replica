connection: "snowflake_analytics"

include: "../views/dbt_deel_time_tracking/*.view.lkml"

explore: time_tracking_shifts {
  label: "Time tracking contracts shifts"
  view_label: "Time tracking contracts shifts"
  }
