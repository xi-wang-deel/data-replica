include: "../base/dim_contracts.view.lkml"
include: "/looker/views/contracts/benefits/base/fact_ba_benefits.view.lkml"

view: +dim_contracts {


##################
#---VIEW ADMIN---#
##################

#{
## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:07/05/24;;
## Updated date:22/07/25;;
## Description: 'This view consolidates main data points that exists at Contract granularity.';;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      contract_id,
      admin_dash_link,
      organization.company_name,
      account_owner.user_name,
      organization.account_name,
      client_profile_id,
      worker_profile_id,
      creator_profile_id,
      time_to_countersign,
      contract_type_group,
      status,
      created_at_time,
      updated_at_time,
      effective_time,
      client_signed_at_time,
      worker_signed_at_time,
      actual_end_date
    ]
  }

  set: details {
    fields: [
      contract_id,
      client_profile_id,
      client.name,
      organization.company_name,
      time_to_countersign,
      contract_type_group,
      status
    ]
  }

  set: details_benefits_healthcare {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_healthcare_benefit_offered,
      is_enrolled_to_healthcare_benefit
    ]
  }

  set: details_benefits_life {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_life_benefit_offered,
      is_enrolled_to_life_benefit,
    ]
  }

  set: details_benefits_pension {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_pension_benefit_offered,
      is_enrolled_to_pension_benefit
    ]
  }

  set: details_benefits_meal_voucher {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_meal_voucher_offered,
      is_enrolled_to_meal_voucher_benefit
    ]
  }

  set: details_benefits_fertility {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_fertility_benefit_offered,
      is_enrolled_to_fertility_benefit
    ]
  }

  set: details_benefits_mental_health {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      is_active_now,
      status,
      end_date,
      organization.csm,
      is_mental_health_benefit_offered,
      is_enrolled_to_mental_health_benefit
    ]
  }

  set: all_measures {
    fields: [
      count,
      count_active_contracts,
      count_distinct_organizations,
      count_contracts_w_visa,
      count_salary_match,
      sum_avg_realized_mrr_last_6_months,
      count_i9_section_2_approved,
      count_i9_section_2_not_approved,
      count_i9_section_2_not_approved_deadline_missed,
      count_i9_section_2_not_approved_deadline_in_3_days,
      avg_time_countersign,
      avg_time_contract_create_to_client_signed,
      median_time_contract_create_to_client_signed,
      avg_time_contractor_signed_to_client_signed,
      median_time_invited_client_at_to_client_signed,
      avg_time_invited_client_at_to_client_signed,
      median_time_contractor_signed_to_client_signed,
      avg_time_contract_create_to_contractor_signed,
      median_time_contract_create_to_contractor_signed,
      avg_time_client_signed_to_contractor_signed,
      median_time_client_signed_to_contractor_signed,
      average_time_invited_contractor_at_to_contractor_signed,
      median_time_invited_contractor_at_to_contractor_signed,
      ic_avg_onboaring_duration_days,
      sum_equity_tax_events_by_client,
      sum_equity_tax_events_by_deel_admin,
      count_healthcare_benefit_offered,
      count_pension_benefit_offered,
      count_life_benefit_offered,
      count_meal_voucher_benefit_offered,
      count_fertility_benefit_offered,
      count_mental_health_benefit_offered,
      count_healthcare_benefit_enrolled,
      count_pension_benefit_enrolled,
      count_life_benefit_enrolled,
      count_meal_voucher_benefit_enrolled,
      count_fertility_benefit_enrolled,
      count_mental_health_benefit_enrolled,
      count_healthcare_benefit_not_enrolled,
      count_pension_benefit_not_enrolled,
      count_life_benefit_not_enrolled,
      count_meal_voucher_benefit_not_enrolled,
      count_fertility_benefit_not_enrolled,
      count_mental_health_benefit_not_enrolled,
      pct_healthcare_benefit_offered,
      pct_pension_benefit_offered,
      pct_life_benefit_offered,
      pct_meal_voucher_benefit_offered,
      pct_fertility_benefit_offered,
      pct_mental_health_benefit_offered,
      pct_healthcare_benefit_enrolled,
      pct_pension_benefit_enrolled,
      pct_life_benefit_enrolled,
      pct_meal_voucher_benefit_enrolled,
      pct_fertility_benefit_enrolled,
      pct_mental_health_benefit_enrolled
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

    dimension: admin_web_link {
      group_label: "Contract Core Info"
      type: string
      sql: concat(${admin_dash_link}, '/details');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension: admin_payslip_link {
      group_label: "Contract Core Info"
      type: string
      sql: concat(${admin_dash_link}, '/payslips');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension: dynamic_timeframe_contractor_signed {
      group_label: "Worker Fields"
      type: string
      sql:
            case
              when {% parameter timeframe_picker %} = 'Date' THEN ${worker_signed_at_date}
              when {% parameter timeframe_picker %} = 'Week' THEN ${worker_signed_at_week}
              when {% parameter timeframe_picker %} = 'Month' THEN ${worker_signed_at_month}
              when {% parameter timeframe_picker %} = 'Quarter' THEN ${worker_signed_at_quarter}
            end ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs before the contractor
    dimension: time_contract_create_to_client_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Contract Create To Client Signed"
      description: "Number of hours between the moment the contract is created and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs after the contractor
    dimension: time_contractor_signed_to_client_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Contractor Signed To Client Signed"
      description: "Number of hours between the moment the contractor signs and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${worker_signed_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate client signing time when the contractor creates the contract
    dimension: time_invited_client_at_to_client_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Invited Client At To Client Signed"
      description: "Number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_client_invited_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs before the client
    dimension: time_contract_create_to_contractor_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Contract Create To Contractor Signed"
      description: "Number of hours between the moment the contract is created and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_time}, ${worker_signed_at_time}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs after the client
    dimension: time_client_signed_to_contractor_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Client Signed To Contractor Signed"
      description: "Number of hours between the moment the client signs and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${client_signed_at_time}, ${worker_signed_at_time}) ;;
    }

    # to calculate contractor signing time when the client creates the contract
    dimension: time_invited_contractor_at_to_contractor_signed {
      group_label: "Contract Main Milestones"
      label: "# Hours Invited Contractor At To Contractor Signed"
      description: "Number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_contractor_invited_at_time}, ${worker_signed_at_time}) ;;
    }

    # to calculate time between contractor being invited and contract start
    dimension: time_contractor_invited_to_contract_start {
      group_label: "Contract Main Milestones"
      label: "# Days Contractor Invited to Contract Start"
      description: "Number of days between the moment the contractor is invited to the moment the contract starts"
      type: number
      value_format: "0.00"
      sql: datediff('day',  ${ic_contractor_invited_at_time}, ${start_date}) ;;
  }

    dimension: is_new_i9_process {
      group_label: "Contract Core Info"
      type: yesno
      sql: case
            when ${contract_type} = 'eor' and ${eor_signed_ea_at_date} >= '2023-08-01'::date then true
            when ${contract_type} = 'global_payroll' and ${start_date} >= '2023-08-16'::date then true
            else false
           end
            ;;
    }

      dimension: is_i9_section_2_approved {
        group_label: "Contract Core Info"
        type: yesno
        sql: iff(${i9_sections_2_status} = 'approved', true, false) ;;
      }

      dimension: i9_deadline_missed {
        group_label: "Contract Core Info"
        type: yesno
        sql: iff(${i9_days_left_before_deadline} < 0, true, false) ;;
        html:
              {% if value == 'Yes' %}
                <div style="color: black; background-color: #e38b78; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% else %}
                <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% endif %} ;;
      }

      dimension: i9_deadline {
        group_label: "Contract Core Info"
        type: date
        sql: case
                when ${country} = 'US' and ${is_new_i9_process} = 'no' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then '2023-08-31'::date
                when ${contract_type} = 'eor' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${eor_signed_ea_at_date}::date)
                when ${contract_type} = 'global_payroll' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${start_date}::date)
             end;;
      }

      dimension: i9_days_left_before_deadline {
        group_label: "Contract Core Info"
        type: number
        value_format_name: decimal_1
        sql: iff(${country}= 'US', datediff('hour', current_timestamp(), ${i9_deadline}) / 24, null) ;;
      }

      dimension: days_since_last_status_updated {
        group_label: "Contract Core Info"
        type: number
        sql: datediff(hours, ${last_status_updated_at_time}, current_timestamp()) / 24 ;;
        description: "Time in hours since the last contract status update."
      }

      dimension: hours_since_last_status_updated {
        group_label: "Contract Core Info"
        type: number
        sql: datediff(hours, ${last_status_updated_at_time}, current_timestamp()) ;;
        description: "Time in hours since the last contract status update."
      }


#}

#################
#--- MEASURES ---#
#################

#{

    measure: count {
      type: count
      group_label: "Contract Info measures"
      drill_fields: [detail*]
    }

  measure: count_active_contracts {
    type: count
    filters: [is_active_now: "yes"]
    group_label: "Contract Info measures"
    description: "Count of contracts where is_active_now is true"
    drill_fields: [detail*]
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct Organizations"
  }

    measure: count_contracts_w_visa {
      type: count
      group_label: "Contract Info measures"
      drill_fields: [details*]
      filters: [has_work_visa: "Yes"]
    }

    measure: count_salary_match {
      type: sum
      group_label: "Salary insight measures"
      sql: case when ${is_salary_insight_match} = 'true' then 1 else 0 end ;;
      drill_fields: [details*]
    }

    measure: sum_avg_realized_mrr_last_6_months {
      group_label: "Revenue measures"
      type: sum
      label: "Sum of Avg Realized MRR in Last 6 Months"
      description: "Sum of Avg realized SaaS revenue of past 6 closed months per contract"
      value_format_name: usd_0
      sql: ${avg_monthly_saas_revenue_last_6_months} ;;
      drill_fields: [detail*]
    }

    measure: count_i9_section_2_approved {
      type: count
      group_label: "I9 measures"
      filters: [is_i9_section_2_approved: "Yes"]
    }

    measure: count_i9_section_2_not_approved {
      type: count
      group_label: "I9 measures"
      filters: [is_i9_section_2_approved: "No", contract_type: "employee, global_payroll"]
    }

    measure: count_i9_section_2_not_approved_deadline_missed {
      type: count
      group_label: "I9 measures"
      filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "Yes"]
    }

    measure: count_i9_section_2_not_approved_deadline_in_3_days {
      type: count
      group_label: "I9 measures"
      filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "No", i9_days_left_before_deadline: "<=3"]
    }

    measure: avg_time_countersign {
      group_label: "Contract Info measures"
      type:  average
      precision: 2
      value_format: "0.00"
      sql: ${time_to_countersign} ;;
      drill_fields: [details*]
    }

    measure: avg_time_contract_create_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contract Create To Client Signed"
      description: "Avg number of hours between the moment the contract is created and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contract_create_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contract Create To Client Signed"
      description: "Median number of hours between the moment the contract is created and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_contractor_signed_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contractor Signed To Client Signed"
      description: "Avg number of hours between the moment the contractor signs and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contractor_signed_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_invited_client_at_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Invited Client At To Client Signed"
      description: "Median number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      value_format: "0.00"
      sql: ${time_invited_client_at_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_invited_client_at_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Invited Client At To Client Signed"
      description: "Average number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      value_format: "0.00"
      sql: ${time_invited_client_at_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contractor_signed_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contractor Signed To Client Signed"
      description: "Median number of hours between the moment the contractor signs and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contractor_signed_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_contract_create_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contract Create To Contractor Signed"
      description: "Avg number of hours between the moment the contract is created and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contract_create_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contract Create To Contractor Signed"
      description: "Median number of hours between the moment the contract is created and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_client_signed_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Client Signed To Contractor Signed"
      description: "Avg number of hours between the moment the client signs and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_client_signed_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_client_signed_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Client Signed To Contractor Signed"
      description: "Median number of hours between the moment the client signs and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_client_signed_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: average_time_invited_contractor_at_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Invited Contractor At To Contractor Signed"
      description: "Average number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_invited_contractor_at_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_invited_contractor_at_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Invited Contractor At To Contractor Signed"
      description: "Median number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_invited_contractor_at_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: ic_avg_onboaring_duration_days {
      type: average
      label: "IC AVG onboarding duration [days]."
      group_label: "Contract Info measures"
      sql: ${time_contractor_invited_to_contract_start} ;;
      value_format: "0.00"
      description: "AVG duration of employee onboarding in days. Calculated as a difference between the moment the contractor is invited to the moment the contract starts."
    }

    measure: sum_equity_tax_events_by_client {
      group_label: "Equity"
      type: sum
      label: "Sum of equity tax events by client"
      description: "Sum of equity tax events created by client"
      sql: ${count_equity_tax_events_by_client} ;;
      drill_fields: [detail*]
    }
    measure: sum_equity_tax_events_by_deel_admin {
      group_label: "Equity"
      type: sum
      label: "Sum of equity tax events by deel admin"
      description: "Sum of equity tax events created by deel admin"
      sql: ${count_equity_tax_events_by_deel_admin} ;;
      drill_fields: [detail*]
    }

#}
  # BENEFITS MEASURES - CONTRACT GRANULARITY

  measure: count_healthcare_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_healthcare_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count contracts with healthcare benefit offered"
  }

  measure: count_pension_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_pension_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count contracts with pension benefit offered"
  }

  measure: count_life_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_life_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_life*]
    description: "Count contracts with life insurance benefit offered"
  }

  measure: count_meal_voucher_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_meal_voucher_offered
      value: "yes"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count contracts with meal voucher benefit offered"
  }

  measure: count_fertility_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_fertility_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count contracts with fertility benefit offered"
  }

  measure: count_mental_health_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_mental_health_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count contracts with mental health benefit offered"
  }

  measure: count_healthcare_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_healthcare_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count contracts enrolled to healthcare benefit"
  }

  measure: count_pension_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_pension_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count contracts enrolled to pension benefit"
  }

  measure: count_life_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_life_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_life*]
    description: "Count contracts enrolled to life insurance benefit"
  }

  measure: count_meal_voucher_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_meal_voucher_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count contracts enrolled to meal voucher benefit"
  }

  measure: count_fertility_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_fertility_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count contracts enrolled to fertility benefit"
  }

  measure: count_mental_health_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_mental_health_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count contracts enrolled to mental health benefit"
  }

  measure: count_healthcare_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_healthcare_benefit
      value: "no"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count contracts not enrolled to healthcare benefit"
  }

  measure: count_pension_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_pension_benefit
      value: "no"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count contracts not enrolled to pension benefit"
  }

  measure: count_life_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_life_benefit
      value: "no"
    }
    drill_fields: [details_benefits_life*]
    description: "Count contracts not enrolled to life insurance benefit"
  }

  measure: count_meal_voucher_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_meal_voucher_benefit
      value: "no"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count contracts not enrolled to meal voucher benefit"
  }

  measure: count_fertility_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_fertility_benefit
      value: "no"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count contracts not enrolled to fertility benefit"
  }

  measure: count_mental_health_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_mental_health_benefit
      value: "no"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count contracts not enrolled to mental health benefit"
  }

  measure: pct_healthcare_benefit_offered {
    type: number
    label: "% Contracts with healthcare offered"
    group_label: "Benefit"
    sql: ${count_healthcare_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_healthcare*]
    value_format_name: percent_2
    description: "% of contracts with healthcare benefit offered out of all contracts"
  }

  measure: pct_pension_benefit_offered {
    type: number
    label: "% Contracts with pension offered"
    group_label: "Benefit"
    sql: ${count_pension_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_pension*]
    value_format_name: percent_2
    description: "% of contracts with pension benefit offered out of all contracts"
  }

  measure: pct_life_benefit_offered {
    type: number
    label: "% Contracts with life insurance offered"
    group_label: "Benefit"
    sql: ${count_life_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_life*]
    value_format_name: percent_2
    description: "% of contracts with life insurance benefit offered out of all contracts"
  }

  measure: pct_meal_voucher_benefit_offered {
    type: number
    label: "% Contracts with meal voucher offered"
    group_label: "Benefit"
    sql: ${count_meal_voucher_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_meal_voucher*]
    value_format_name: percent_2
    description: "% of contracts with meal voucher benefit offered out of all contracts"
  }

  measure: pct_fertility_benefit_offered {
    type: number
    label: "% Contracts with fertility offered"
    group_label: "Benefit"
    sql: ${count_fertility_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_fertility*]
    value_format_name: percent_2
    description: "% of contracts with fertility benefit offered out of all contracts"
  }

  measure: pct_mental_health_benefit_offered {
    type: number
    label: "% Contracts with mental health offered"
    group_label: "Benefit"
    sql: ${count_mental_health_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_mental_health*]
    value_format_name: percent_2
    description: "% of contracts with mental health benefit offered out of all contracts"
  }

  measure: pct_healthcare_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to healthcare"
    group_label: "Benefit"
    sql: ${count_healthcare_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_healthcare*]
    value_format_name: percent_2
    description: "% of contracts enrolled to healthcare benefit out of all contracts"
  }

  measure: pct_pension_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to pension"
    group_label: "Benefit"
    sql: ${count_pension_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_pension*]
    value_format_name: percent_2
    description: "% of contracts enrolled to pension benefit out of all contracts"
  }

  measure: pct_life_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to life insurance"
    group_label: "Benefit"
    sql: ${count_life_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_life*]
    value_format_name: percent_2
    description: "% of contracts enrolled to life insurance benefit out of all contracts"
  }

  measure: pct_meal_voucher_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to meal voucher"
    group_label: "Benefit"
    sql: ${count_meal_voucher_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_meal_voucher*]
    value_format_name: percent_2
    description: "% of contracts enrolled to meal voucher benefit out of all contracts"
  }

  measure: pct_fertility_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to fertility"
    group_label: "Benefit"
    sql: ${count_fertility_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_fertility*]
    value_format_name: percent_2
    description: "% of contracts enrolled to fertility benefit out of all contracts"
  }

  measure: pct_mental_health_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to mental health"
    group_label: "Benefit"
    sql: ${count_mental_health_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_mental_health*]
    value_format_name: percent_2
    description: "% of contracts enrolled to mental health benefit out of all contracts"
  }

}
