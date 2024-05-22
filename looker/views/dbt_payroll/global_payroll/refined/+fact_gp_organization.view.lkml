include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_organization.view.lkml"
view: +fact_gp_organization {

  dimension: admin_link_to_org_overview {
    type: string
    sql: (CAST('https://admin.deel.network/organizations/' AS VARCHAR) || CAST(${organization_id} AS VARCHAR) || CAST('/overview' AS VARCHAR)) ;;
    link: {
      label: "Admin link to org overview"
      url: "{{ admin_link_to_org_overview }}"
    }
  }

  dimension: was_existing_eor_client {
    type: yesno
    group_label: "GP Payroll Dimensions"
    description: "Client was an existing EOR client"
    sql: ${TABLE}."FIRST_EOR_CONTRACT_CREATED_AT" < ${TABLE}."FIRST_GP_CONTRACT_CREATED_AT";;
  }

  dimension: has_parallel_payroll {
    group_label: "GP Payroll Dimensions"
    description: "Boolean flag identify Client that run parallel payroll"
    type: yesno
    sql:${TABLE}."FIRST_PARALLEL_PAYROLL_CYCLE_GENERATED_AT" IS NOT NULL;;
  }

  dimension: days_first_entity_gp_enabled_to_first_parallel_payroll_submited {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First Entity GP-enabled to First parallel Payroll submitted"
    sql: datediff(day, ${first_entity_gp_enabled_at_date}, ${first_parallel_payroll_submitted_at_date});;
  }

  dimension: days_first_parallel_payroll_submited_to_approved {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First parallel Payroll submitted to First parallel Payroll approved"
    sql: datediff(day, ${first_parallel_payroll_submitted_at_date}, ${first_parallel_payroll_approved_at_date});;
  }

  dimension: days_first_parallel_payroll_approved_to_regular_payroll_submitted{
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First parallel Payroll approved to First regular Payroll submitted "
    sql: datediff(day, ${first_parallel_payroll_approved_at_date}, ${first_regular_payroll_submitted_at_date});;
  }

  dimension: days_first_parallel_payroll_submitted_to_regular_payroll_submitted{
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First parallel Payroll submitted to First regular Payroll submitted "
    sql: datediff(day, ${first_parallel_payroll_submitted_at_date}, ${first_regular_payroll_submitted_at_date});;
  }

  dimension: days_first_entity_gp_enabled_to_first_regular_payroll_submited {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First Entity GP-enabled to First regular Payroll submitted"
    sql: datediff(day, ${first_entity_gp_enabled_at_date}, ${first_regular_payroll_submitted_at_date});;
  }

  dimension: days_first_regular_payroll_submitted_to_cycle_end{
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First regular Payroll submitted to end of First regular Payroll cycle"
    sql: datediff(day, ${first_regular_payroll_submitted_at_date}, ${first_regular_payroll_cycle_completed_at_date});;
  }

  measure: avg_time_to_onboarding_client {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${time_to_onboard_client_days} ;;
    filters: [time_to_onboard_client_days: ">0"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the first entity created to first regular payroll cycle completed date for the first Entity"
  }

  measure: avg_days_first_entity_created_to_first_entity_gp_enabled  {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${days_first_entity_created_to_first_entity_gp_enabled} ;;
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the first entity created to first entity gp enabled."
  }

  measure: avg_days_first_entity_gp_enabled_to_first_parallel_payroll_submited {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${days_first_entity_gp_enabled_to_first_parallel_payroll_submited} ;;
    filters: [days_first_entity_gp_enabled_to_first_parallel_payroll_submited: "NOT NULL"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the first entity was gp enabled to first parallel payroll was submitted"
  }

  measure: avg_days_days_first_parallel_payroll_submited_to_approved {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${days_first_parallel_payroll_submited_to_approved} ;;
    filters: [days_first_parallel_payroll_submited_to_approved: "NOT NULL"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the first parallel payroll was submitted to first parallel payroll was approved"
  }

  measure: avg_days_first_regular_payroll_submitted_to_cycle_end {
    type: average
    group_label: "GP Client Onboarding Metrics"
    sql: ${days_first_regular_payroll_submitted_to_cycle_end} ;;
    filters: [days_first_regular_payroll_submitted_to_cycle_end: "NOT NULL"]
    drill_fields: [drill_down_set*]
    value_format_name: decimal_1
    description: "The average number of days from when the first regular payroll was submitted to end of First regular Payroll cycle"
  }

 }
