include: "/looker/views/dbt_contracts/base/dim_contracts.view.lkml"

view: +dim_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:07/05/24;;
## Updated date:07/05/24;;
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
      effective_date_time,
      client_signed_at_time,
      worker_signed_at_time,
      actual_end_date_date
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

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

    dimension: admin_web_link {
      type: string
      sql: concat(${TABLE}."ADMIN_DASH_LINK", '/details');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension: admin_payslip_link {
      type: string
      sql: concat(${TABLE}."ADMIN_DASH_LINK", '/payslips');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension_group: contractor_signed_timezone {
      type: time
      timeframes: [
        date,
        time,
      ]
      sql: convert_timezone(${timezone}, ${TABLE}."WORKER_SIGNED_AT") ;;
    }

    dimension_group: client_signed_timezone {
      group_label: "Contract Info"
      type: time
      timeframes: [
        date,
        time,
      ]
      sql: convert_timezone(${timezone}, ${TABLE}."CLIENT_SIGNED_AT") ;;
    }

    dimension: status_order {
      type: number
      sql: CASE
                WHEN ${status} = 'new' THEN 0
                WHEN ${status} = 'under_review' THEN 1
                WHEN ${status} = 'rejected' THEN 2
                WHEN ${status} = 'waiting_for_employee_contract' THEN 3
                WHEN ${status} = 'waiting_for_eor_sign' THEN 4
                WHEN ${status} = 'waiting_for_employee_sign' THEN 6
                WHEN ${status} = 'waiting_for_contractor_sign' THEN 7
                WHEN ${status} = 'awaiting_deposit_payment' THEN 8
                WHEN ${status} = 'waiting_for_client_payment' THEN 9
                WHEN ${status} = 'processing_payment' THEN 10
                WHEN ${status} = 'in_progress' THEN 11
                WHEN ${status} = 'completed' THEN 12
                WHEN ${status} = 'cancelled' THEN 13
                WHEN ${status} = 'user_cancelled' THEN 14
                ELSE 15
              END;;
    }

    dimension: payment_cycle_status_is_overdue_or_on_time {
      type: string
      sql:  case when ${payment_cycle_status} in ('overdue') then 'Overdue'
              else 'On_Time'
        end   ;;
      description: "Groups to Indicates if payment was made on time or overdue"
    }

    dimension: days_since_last_update {
      type: number
      label: "Days since last contract update"
      value_format: "0.00"
      sql: datediff('hour', ${updated_at_time}, current_timestamp()) / 24 ;;
    }

    dimension: hours_since_last_status_updated {
      type: number
      sql: datediff(hours, ${last_status_updated_at_time}, current_timestamp()) ;;
      description: "Time in hours since the last contract status update."
    }

    dimension: days_since_last_status_updated {
      type: number
      sql: datediff(hours, ${last_status_updated_at_time}, current_timestamp()) / 24 ;;
      description: "Time in hours since the last contract status update."
    }

    dimension: days_since_last_update_sla_status {
      type: string
      label: "SLA status based on days since last update"
      sql: case
              when ${days_since_last_status_updated} < 1.0 then 'A) Within SLA'
              when ${days_since_last_status_updated} < 2.0 then 'B) SLA in risk'
              when ${days_since_last_status_updated} >= 2.0 then 'C) SLA missed'
             end ;;
      html: {% if value == 'A) Within SLA' %}
                <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
                {% elsif value == 'B) SLA in risk' %}
                <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
                {% elsif value == 'C) SLA missed' %}
                <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
                {% else %}
                <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
                {% endif %}
                ;;
    }

    dimension: days_since_last_update_sla_status_country_specific {
      type: string
      label: "SLA status based on days since last update"
      sql: case
              when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 0 then 'C) SLA missed'
              when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 1 then 'B) SLA in risk'
              when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} >= 1 then 'A) Within SLA'
             end ;;
      html: {% if value == 'A) Within SLA' %}
              <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% elsif value == 'B) SLA in risk' %}
              <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% elsif value == 'C) SLA missed' %}
              <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% else %}
              <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
              {% endif %}
              ;;
      description: "SLA category based on eor country data - valid only for contracts awaiting EOR to send EA."
    }

    dimension: days_to_miss_country_specific_SLA {
      type: number
      sql: ${eor_start_date_buffer} - ${days_since_last_status_updated} ;;
      description: "Days left to miss SLA for sending EA."
    }

    dimension: dynamic_timeframe_contractor_signed {
      type: string
      sql:
            case
              when {% parameter timeframe_picker %} = 'Date' THEN ${worker_signed_at_date}
              when {% parameter timeframe_picker %} = 'Week' THEN ${worker_signed_at_week}
              when {% parameter timeframe_picker %} = 'Month' THEN ${worker_signed_at_month}
              when {% parameter timeframe_picker %} = 'Quarter' THEN ${worker_signed_at_quarter}
            end ;;
    }

    dimension: ic_paid_work_last_complete_month {
      group_label: "IC Earnings"
      label: "IC Paid Submitted Work Last Complete Month (USD)"
      description: "Total amount paid to the contractor for the submitted work in the last complete month (USD)"
      type: number
      value_format: "0.00"
      sql: ${TABLE}."PAID_WORK_LAST_COMPLETE_MONTH_AMOUNT_USD" ;;
    }

    dimension: annualized_ic_earnings {
      group_label: "IC Earnings"
      label: "Annualized IC Earnings (USD)"
      description: "Annualized contractor's earnings based on the amount paid to the contractor for the submitted work in the last complete month (USD)"
      type: number
      value_format: "0.00"
      sql: ${paid_work_last_complete_month_amount_usd} * 12 ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs before the contractor
    dimension: time_contract_create_to_client_signed {
      label: "# Hours Contract Create To Client Signed"
      description: "Number of hours between the moment the contract is created and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs after the contractor
    dimension: time_contractor_signed_to_client_signed {
      label: "# Hours Contractor Signed To Client Signed"
      description: "Number of hours between the moment the contractor signs and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${worker_signed_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate client signing time when the contractor creates the contract
    dimension: time_invited_client_at_to_client_signed {
      label: "# Hours Invited Client At To Client Signed"
      description: "Number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_client_invited_at_time}, ${client_signed_at_time}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs before the client
    dimension: time_contract_create_to_contractor_signed {
      label: "# Hours Contract Create To Contractor Signed"
      description: "Number of hours between the moment the contract is created and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_time}, ${worker_signed_at_time}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs after the client
    dimension: time_client_signed_to_contractor_signed {
      label: "# Hours Client Signed To Contractor Signed"
      description: "Number of hours between the moment the client signs and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${client_signed_at_time}, ${worker_signed_at_time}) ;;
    }

    # to calculate contractor signing time when the client creates the contract
    dimension: time_invited_contractor_at_to_contractor_signed {
      label: "# Hours Invited Contractor At To Contractor Signed"
      description: "Number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_contractor_invited_at_time}, ${worker_signed_at_time}) ;;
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

    measure: count_contracts_w_visa {
      type: sum
      group_label: "Global mobility measures"
      sql: case when ${eor_has_work_visa} = 'true' then 1 else 0 end ;;
      drill_fields: [details*]
    }

    measure: count_salary_match {
      type: sum
      group_label: "Salary insight measures"
      sql: case when ${is_salary_insight_match} = 'true' then 1 else 0 end ;;
      drill_fields: [details*]
    }

    measure: avg_time_countersign {
      group_label: "Contract Info measures"
      type:  average
      precision: 2
      value_format: "0.00"
      sql: ${time_to_countersign} ;;
      drill_fields: [details*]
    }

    measure: median_time_countersign {
      group_label: "Contract Info measures"
      type:  number
      value_format: "0.00"
      sql: median(${time_to_countersign}) ;;
      drill_fields: [details*]
    }

    measure: avg_days_since_last_update {
      group_label: "Contract Info measures"
      type: average
      label: "Avg days since last contract update"
      value_format: "0.00"
      sql: ${days_since_last_update} ;;
      drill_fields: [detail*]
    }

    measure: avg_days_since_last_status_updated {
      group_label: "Contract Info measures"
      type: average
      label: "Avg days since last status updated"
      value_format: "0.00"
      sql: ${days_since_last_status_updated} ;;
      drill_fields: [detail*]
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

#}
}
