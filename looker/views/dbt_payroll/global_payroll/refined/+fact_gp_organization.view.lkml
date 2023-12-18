include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_organization.view.lkml"
view: +fact_gp_organization {

  measure: avg_time_to_onboarding_client {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${time_to_onboard_client_days} ;;
    filters: [time_to_onboard_client_days: ">0"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from MSA signed at date to first payroll cycle completed date for the first Entity"
  }

   measure: test_avg_time_to_onboarding_client {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${time_to_onboard_client_days_new} ;;
    filters: [time_to_onboard_client_days_new: ">0"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the Opportunity entered the onboarding stage in Salesforce to first payroll cycle completed date for the first Entity"
  }

 }
