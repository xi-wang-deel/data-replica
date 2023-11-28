include: "/looker/views/dbt_product/global_payroll/base/fact_gp_organization.view.lkml"
view: +fact_gp_organization {

  measure: avg_time_to_onboarding_client {
    type: average
    sql: ${time_to_onboard_client_days} ;;
    filters: [time_to_onboard_client_days: ">0"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from MSA signed at date to first payroll cycle generated date for the first Entity"
  }

 }
