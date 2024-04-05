view: eor_employee_post_onboarding_tasks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_employee_post_onboarding_tasks
    -- if prod -- analytics.dbt_eor.eor_employee_post_onboarding_tasks
    ;;

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: task_name {
    type: string
    description: "Post onboarding task name"
    sql: ${TABLE}."TASK_NAME" ;;
  }

  dimension: task_status {
    type: string
    description: "Current status of a post onboarding task"
    sql: ${TABLE}."TASK_STATUS" ;;
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    description: "Unique key based on eor_contract_id and task_name"
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: is_actionable_by_deel {
    type: yesno
    sql: case
            when task_status = 'ReadyToStart' then true
            when ${task_name} = 'SOCIAL_SECURITY_ENROLLMENT' and ${task_status} in ('EnrollmentIssue', 'PendingConfirmation', 'OnHold') then true
            when ${task_name} = 'MEDICAL_CHECK' and ${task_status} in ('AwaitingMedicalCheckResult', 'PendingProviderConfirmation') then true
            when ${task_name} in ('HEALTH_BENEFIT', 'PENSION_BENEFIT') and ${task_status} in ('InvitiationSent', 'OnHold', 'EnrollmentIssue') then true
            else false
          end ;;
    description: "Flag indicating whether task is currently actionable by Deel."
  }

  measure: count_tasks {
    type: count
    drill_fields: [detail*]
    link: {label: "Aggregation per task name"  url: "{{ agg_task_name._link }}"}
    link: {label: "Aggregation per country"  url: "{{ agg_country._link }}"}
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${eor_contract_id} ;;
    drill_fields: [detail*]
  }

  measure: agg_task_name {
    drill_fields: [task_name, count_tasks]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: agg_country {
    drill_fields: [country.country, count_tasks]
    hidden:yes
    sql: 1=1 ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Drill-down sets
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      contract.admin_dash_link,
      eor_employee_onboarding_flows.employee_manager_link,
      eor_employee_onboarding_flows.onboarding_id,
      eor_contracts_base.employee_legal_name,
      country.country,
      country.deel_region,
      organization.company_name,
      task_name,
      task_status
    ]
  }

}
