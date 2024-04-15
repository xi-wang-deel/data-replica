connection: "people_analytics"

include: "../views/people_analytics/base/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"


# # Select the views that should be a part of this model,
# # and define the joins that connect them together.
#
explore: dim_deel_employees {
  label: "Deel Employee Records"
  description: "This contains Deel employee information for the People team"

  join: deel_pto_requests {
    view_label: "Deel Employee PTO Requests"
    relationship: one_to_many
    type: left_outer
    sql_on: ${dim_deel_employees.deel_work_email} = ${deel_pto_requests.deel_work_email};;
  }

  join: deel_pto_logs {
    view_label: "Daily PTO Logs"
    relationship: one_to_many
    type: left_outer
    sql_on: ${deel_pto_logs.engage_ninja_pto_request_id} = ${deel_pto_requests.deel_pto_request_id} ;;
  }

  join: dim_deel_profile {
    view_label: "PTO Requestor Profile Information"
    relationship: many_to_one
    sql_on: ${deel_pto_requests.requestor_profile_id} = ${dim_deel_profile.profile_id} ;;
  }

}

explore: dim_deel_employees_ssot {
  label: "Deel Employee SSOT Test - from HRIS system"
}
