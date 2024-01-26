include: "/looker/views/dbt_eor/base/dim_eor_contracts.view.lkml"
view: +dim_eor_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:25/01/24;;
## Updated date:25/01/24;;
## Description: This table extends dim_eor_contracts to add custom dimensions, measures, parameters and sets. ;;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Minute" }
    allowed_value: { value: "Hour" }
    allowed_value: { value: "Date" }
    allowed_value: { value: "Day" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

  parameter: month_to_date {
    label: "Month to date - day number"
    type: string
    default_value: "Current Day - MTD"
    allowed_value: {value: "Current Day - MTD"}
    allowed_value: {value: "End of the month"}
    allowed_value: {value: "1"}
    allowed_value: {value: "2"}
    allowed_value: {value: "3"}
    allowed_value: {value: "4"}
    allowed_value: {value: "5"}
    allowed_value: {value: "6"}
    allowed_value: {value: "7"}
    allowed_value: {value: "8"}
    allowed_value: {value: "9"}
    allowed_value: {value: "10"}
    allowed_value: {value: "11"}
    allowed_value: {value: "12"}
    allowed_value: {value: "13"}
    allowed_value: {value: "14"}
    allowed_value: {value: "15"}
    allowed_value: {value: "16"}
    allowed_value: {value: "17"}
    allowed_value: {value: "18"}
    allowed_value: {value: "19"}
    allowed_value: {value: "20"}
    allowed_value: {value: "21"}
    allowed_value: {value: "22"}
    allowed_value: {value: "23"}
    allowed_value: {value: "24"}
    allowed_value: {value: "25"}
    allowed_value: {value: "26"}
    allowed_value: {value: "27"}
    allowed_value: {value: "28"}
    allowed_value: {value: "29"}
    allowed_value: {value: "30"}
    allowed_value: {value: "31"}
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      eor_contract_id,
      contract.admin_dash_link,
      employee_legal_name,
      employment_country,
      organization.company_name,
      contract.status,
      actual_start_date,
      end_date
    ]
  }

  set: detail_funnel {
    fields: [
      eor_contract_id,
      contract.admin_dash_link,
      employee_legal_name,
      employment_country,
      organization.company_name,
      contract.status,
      created_at_time,
      contract.client_signed_time,
      employee_contract.additional_information_reviewed_at_time,
      employee_contract.contractor_signed_time,
      employee_contract.client_signed_raw,
      actual_start_date,
      end_date
    ]
  }

  set: i9_detail {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employee_legal_name,
      contractor.email,
      contractor.phone_number,
      employee_profile_id,
      eor.eor_type,
      organization.csm,
      organization.csm_email,
      organization.legal_company_name_clean,
      client.name,
      client.email,
      actual_start_date,
      i9_sections_1.status,
      i9_sections_2.status,
      i9_deadline,
      i9_days_left_before_deadline,
      i9_deadline_missed
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: i9_deadline_missed {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${i9_days_left_before_deadline} < 0, true, false) ;;
    html:
    {% if value == 'Yes' %}
      <div style="color: black; background-color: #e38b78; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }

  dimension: first_month_salary {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."FIRST_MONTH_SALARY"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."FIRST_MONTH_SALARY"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Cost details"
  }

  dimension: salary {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."SALARY"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."SALARY"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract details"
  }

  dimension: salary_usd {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."SALARY_USD"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."SALARY_USD"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract details"
  }

  dimension: ammendments_count_tier {
    type: tier
    tiers: [0,1,3,5,10]
    style: integer
    sql: ${TABLE}."AMMENDMENTS_COUNT" ;;
    hidden: yes
  }

  dimension_group: sow_effective_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: convert_timezone(${contract.timezone}, ${eor_sow.effective_raw}) ;;
    group_label: "Timezones"
  }

  dimension_group: time_off_start_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${time_off_requests.start_date_raw})) ;;
    group_label: "Timezones"
  }

  dimension_group: time_off_end_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${time_off_requests.end_date_raw})) ;;
    group_label: "Timezones"
  }

  dimension_group: time_off_start_end_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: coalesce(${time_off_start_timezone_raw}, ${time_off_end_timezone_raw}) ;;
    group_label: "Timezones"
  }

  dimension: insurer_contract_status {
    type: string
    group_label: "EOR Insurer fields"
    sql: ${fact_ba_benefits.provider_custom_status} ;;
  }

  dimension: dynamic_timeframe_quote_requested {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${quote_requested_at_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${quote_requested_at_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${quote_requested_at_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${quote_requested_at_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_actual_start_date {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${actual_start_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${actual_start_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${actual_start_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${actual_start_quarter}
    END ;;
  }

  dimension: hours_from_sent_to_sign_by_client {
    type:  string
    sql:  case
            when ${sent_to_client_at_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_at_time}, ${contract.client_signed_time}) <= 0 then 'Diff <= 0'
            when ${sent_to_client_at_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_at_time}, ${contract.client_signed_time}) > 0 then 'Diff > 0'
            else 'no data'
            end ;;
  }

  dimension: hours_from_sent_to_sign_by_employee {
    type:  string
    sql:  case when datediff(hour, ${sent_to_employee_at_time}, ${contract.contractor_signed_time})  <= 0 then 'Diff <= 0' else 'Diff > 0' end ;;
  }

  dimension: proof_of_work_expiration_category {
    type: string
    sql: case
            when datediff(day, current_date(), ${proof_of_work_expiration_date}) <= 0 then 'C) PoW Expired'
            when datediff(day, current_date(), ${proof_of_work_expiration_date}) <= 90 then 'B) PoW expiring in the next 3 months'
            when datediff(day, current_date(), ${proof_of_work_expiration_date}) > 90 then 'A) PoW expiring in more than 3 months'
         end
            ;;
    html: {% if value == 'A) PoW expiring in more than 3 months' %}
      <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% elsif value == 'B) PoW expiring in the next 3 months' %}
      <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% elsif value == 'C) PoW Expired' %}
      <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% endif %}
    ;;
  }

  dimension: mobility_proof_of_work_days_until_expiry {
    type: number
    sql: datediff(day, current_date(), ${proof_of_work_expiration_date});;
  }

  dimension: mobility_proof_of_work_expiration_category {
    type: string
    sql: case
            when ${mobility_proof_of_work_days_until_expiry} <= 0 then 'PoW Expired'
            when ${mobility_proof_of_work_days_until_expiry} <= 30 and ${mobility_proof_of_work_days_until_expiry} > 0 then '1-30 days until expiry'
            when ${mobility_proof_of_work_days_until_expiry} <= 60 and ${mobility_proof_of_work_days_until_expiry} > 30 then '31-60 days until expiry'
            when ${mobility_proof_of_work_days_until_expiry} <= 90 and ${mobility_proof_of_work_days_until_expiry} > 60 then '61-90 days until expiry'
            when ${mobility_proof_of_work_days_until_expiry} > 90 then '+90 days until expiry'
            when ${proof_of_work_expiration_date} is null then 'POW expiration date missing'
        end
            ;;
  }

  dimension: tier_tenure {
    group_label: "Tenure"
    type: tier
    tiers: [0,3,6,9,12,15,18]
    style: integer
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
  }

  dimension: dynamic_timeframe_eor_anticipated_or_realized_end_date {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${contract_anticipated_or_realized_end_date_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${contract_anticipated_or_realized_end_date_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${contract_anticipated_or_realized_end_date_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${contract_anticipated_or_realized_end_date_quarter}
    END ;;
  }

  dimension: is_new_i9_process {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${actual_start_date}::date >= '2023-08-01'::date, true, false) ;;
  }

  dimension: is_i9_section_2_approved {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${i9_sections_2.status} = 'approved', true, false) ;;
  }

  dimension: i9_deadline {
    group_label: "I9 dimensions - US only"
    type: date
    sql: case
            when ${employment_country}= 'US' and ${is_new_i9_process} = 'no' and (${i9_sections_2.status} != 'approved' or ${i9_sections_2.status} is null) then '2023-08-31'::date
            when ${employment_country}= 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2.status} != 'approved' or ${i9_sections_2.status} is null) then dateadd('day', 3, ${actual_start_date}::date)
         end;;
  }

  dimension: residential_country {
    type: string
    group_label: "EOR Insurer fields"
    map_layer_name: countries
    sql: ${employment_country} ;;
  }

  dimension: residential_state_name {
    type: string
    group_label: "EOR Insurer fields"
    sql: ${employment_state_name} ;;
  }

  dimension: hire_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: coalesce(${actual_start_date}, ${contract.effective_date_date}) ;;
  }

  dimension: benefit_class {
    type:  string
    group_label: "EOR Insurer fields"
    sql: concat(coalesce(${organization.legal_company_name_clean}, ''), ' - ', coalesce(split_part(${fact_ba_benefits.client_selected_plan_name}, ' ', 1), '')) ;;
  }

  dimension: benefit_end_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: ${eor_benefit_end_date} ;;
  }

  dimension: is_insurer_list_3_months {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  (
          ${eor_benefit_end_date} >= current_date() - interval '3 month'
          or ${contract.status} in ('in_progress', 'processing_payment')
          or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
            and ${contract_end_date} >= current_date() - interval '3 month')
          )
          and ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
      ;;
  }

  dimension: confirmed_end_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${eor_benefit_end_date}, '-', 3), '-', split_part(${eor_benefit_end_date}, '-', 2), '-', split_part(${eor_benefit_end_date}, '-', 1));;
  }


  dimension: start_end_updated_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${start_end_date_updated_at_date}, '-', 3), '-', split_part(${start_end_date_updated_at_date}, '-', 2), '-', split_part(${start_end_date_updated_at_date}, '-', 1));;
  }

  dimension: health_plan_enrolled_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${health_plan_enrolled_at_date}, '-', 3), '-', split_part(${health_plan_enrolled_at_date}, '-', 2), '-', split_part(${health_plan_enrolled_at_date}, '-', 1));;
  }

  dimension: fully_working {
    type:  string
    group_label: "EOR Insurer fields"
    sql: 'Yes' ;;
  }

  dimension: deel_se_configured_health {
    type:  string
    group_label: "EOR Insurer fields"
    sql: case when ${fact_ba_benefits.client_selected_provider_name} ilike '%Soderberg & Partners%' then 'Yes' end ;;
  }

  dimension: is_insurer_list {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  (
          ${eor_benefit_end_date} >= current_date()
          or ${contract.status} in ('in_progress', 'processing_payment')
          or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
            and ${contract_end_date} >= current_date())
          )
          and ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
      ;;
  }

  dimension: payroll_lock_date_filter{
    type: yesno
    group_label: "Payroll report filters"
    sql: case
          when ${eor.payroll_cycle_type} = 'MONTHLY'
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
            and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
          when ${eor.payroll_cycle_type} != 'MONTHLY'
            and day({% parameter date_selector %}) > 14
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
            and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
          when ${eor.payroll_cycle_type} != 'MONTHLY'
            and day({% parameter date_selector %}) <= 14
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %})
            and date_trunc('month', {% parameter date_selector %}) + interval '3 day' then 'true'
          else 'false'
        end
        ;;
  }

  dimension: bimonthly_before_10th {
    type: yesno
    group_label: "Payroll report filters"
    sql: case
          when day({% parameter date_selector %}) < 10 and ${eor.payroll_cycle_type} != 'BIMONTHLY' then 'false'
          else 'true'
        end;;
  }

  dimension: eor_internal_in_payroll {
    type: yesno
    group_label: "Payroll report filters"
    sql:  case
            when ${eor.is_internal} is null or ${eor.is_internal} = 'false' or
              (${eor.is_internal} = 'true' and ${eor.country} not in ('IL', 'US', 'DE', 'GB'))
              then 'true'
            else 'false'
          end
      ;;
  }

  dimension: is_during_onboarding {
    type: yesno
    sql: case
            when ${is_fully_countersigned} = false AND ${contract.status} not in ('cancelled','completed','user_cancelled', 'in_progress', 'processing_payment','rejected') then true else false
         end ;;
  }

  dimension: days_between_requested_termination_and_contract_end_date {
    type: number
    sql: datediff(days, ${end_date}, ${requested_termination_timezone_date});;
    description: "Difference in days between requested termination date and contract end date"
  }

  dimension: premature_termination {
    type: string
    sql: case when ${days_between_requested_termination_and_contract_end_date}<0 then 'Yes'
      when ${days_between_requested_termination_and_contract_end_date} is null then 'n/a' else 'No' end;;
    description: "Indicates whether contract was terminated before contract end date. If no contract end date has been specified, results will show as n/a"
  }

  dimension: is_quote_rejected {
    type: yesno
    sql:  IFF(${TABLE}."QUOTE_REJECTION_REASON" IS NOT NULL, TRUE, FALSE) ;;
    description: "Whether the quote has been rejected"
  }

  dimension: is_quote_sitting {
    group_label: "EOR Pricing Experiment"
    description: "If the quote has been sitting for more than 4 days without the SOW being signed by the client"
    type: yesno
    sql: iff(datediff('day', ${TABLE}."CREATED_AT", current_date) >= 4 AND ${client_sign_sow_at_date} IS null, true, false) ;;
  }

  dimension: quote_sitting_period {
    group_label: "EOR Pricing Experiment"
    description: "How long the quote has been sitting for where is_quote_sitting dimension is true i.e. has been sitting for more than 4 days"
    type: number
    sql: iff(${is_quote_sitting} = TRUE, datediff('day', ${TABLE}."CREATED_AT", current_date), null) ;;
  }

  dimension: is_onboarding_solved {
    type: yesno
    label: "Is Onboarded"
    sql:  case when ${employee_contract.contractor_signed_raw}  is null then false else true end;;
  }

  dimension: is_termination_solved {
    type: yesno
    label: "Is Terminated"
    sql:  case when ${dim_eor_contracts.termination_status} = 'COMPLETED'
      then true else false  end;;
  }

  dimension_group: eor_mid_month {
    type: time
    timeframes: [
      time,
      date,
    ]
    label: "Mid-month date"
    group_label: "Payroll report filters"
    sql: case
          when ${employment_country} in ('US', 'CA', 'MX', 'RU', 'PR', 'BY', 'UA')
            then to_timestamp_ntz(convert_timezone(${contract.timezone}, coalesce(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})))
          else null
        end;;
  }

  dimension: created_approved_in_payroll {
    type: yesno
    group_label: "Payroll report filters"
    sql:  case
            when ${eor.payroll_cycle_type} = 'BIMONTHLY' and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '15 day') then 'true'
            when ${eor.payroll_cycle_type} != 'BIMONTHLY' and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '1 month') then 'true'
            when convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id} then 'true'
            else 'false'
          end
    ;;
  }

  dimension_group: duration_from_start_to_end_date_or_now {
    group_label: "Tenure"
    type: duration
    intervals: [day, week, month]
    sql_start: ${actual_start_date}::timestamp ;;
    sql_end: coalesce(${contract_anticipated_or_realized_end_date_date}::timestamp, current_timestamp()) ;;
  }

  dimension_group: eor_benefit_end {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: ${fact_ba_benefits.end_at_raw};;
  }

  dimension_group: dif_to_sign_sow {
    type: duration
    sql_start: ${created_at_time};;
    sql_end: ${client_sign_sow_at_time} ;;
    intervals: [day, hour]
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: avg_quote_ammendments {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [detail*]
  }

  measure: sum_quote_ammendments {
    type: sum
    precision: 2
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [detail*]
  }

  measure: count_contracts_ea_review_enabled {
    type: count
    filters: [is_ea_review_enabled: "true"]
    drill_fields: [detail*]
    description: "Number of contracts where reviewing the EA before sending to the employee is allowed or not"
  }

  measure: count_fx_contracts {
    type: count
    filters: [is_fx_contract: "true"]
    drill_fields: [detail*]
    description: "Number of FX contracts"
  }

  measure: count_contracts_w_mobility_rev {
    type: count
    filters: [has_mobility_revenue: "true"]
    drill_fields: [detail*]
  }

  measure: count_contracts_w_mobility_mgmt_fee {
    type: count
    filters: [has_mobility_management_fee_revenue: "true"]
    drill_fields: [detail*]
  }

  measure: count_contracts_w_mobility_mgmt_fee_subscription {
    type: count
    filters: [has_mobility_management_fee_subscription: "true"]
    drill_fields: [detail*]
  }

  measure: count_percent {
    type: percent_of_total
    hidden: yes
    sql: ${count};;
  }

  measure: count_and_percentage_hovering {
    type: count
    drill_fields: [contract.admin_dash_link,employee_legal_name, employment_country]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
  }

  measure: count_deel {
    type: sum
    sql: CASE
            WHEN ${eor.eor_type} ='deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
  }

  measure: count_non_deel {
    type: sum
    sql: CASE
            WHEN ${eor.eor_type} <> 'deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
  }

  measure: count_missing_bank_details {
    type: count
    filters: {
      field: has_up_to_date_bank_info
      value: "no"
    }
    drill_fields: [detail*]
  }

  measure: count_healthcare_benefit_offered {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_healthcare_benefit_offered
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts with healthcare benefit offered"
  }

  measure: count_pension_benefit_offered {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_pension_benefit_offered
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts with pension benefit offered"
  }

  measure: count_life_benefit_offered {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_life_benefit_offered
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts with life insurance benefit offered"
  }

  measure: count_meal_voucher_benefit_offered {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_meal_voucher_benefit_offered
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts with meal voucher benefit offered"
  }

  measure: count_healthcare_benefit_enrolled {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_enrolled_to_healthcare_benefit
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts enrolled to healthcare benefit"
  }

  measure: count_pension_benefit_enrolled {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_enrolled_to_pension_benefit
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts enrolled to pension benefit"
  }

  measure: count_life_benefit_enrolled {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_enrolled_to_life_benefit
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts enrolled to life insurance benefit"
  }

  measure: count_meal_voucher_benefit_enrolled {
    type: count
    group_label: "Benefit measures"
    filters: {
      field: is_enrolled_to_meal_voucher_benefit
      value: "yes"
    }
    drill_fields: [detail*]
    description: "Count EOR contracts enrolled to meal voucher benefit"
  }

  measure: pct_healthcare_benefit_offered {
    type: number
    label: "% Contracts with healthcare offered"
    group_label: "Benefit measures"
    sql: ${count_healthcare_benefit_offered} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts with healthcare benefit offered out of all EOR contracts"
  }

  measure: pct_pension_benefit_offered {
    type: number
    label: "% Contracts with pension offered"
    group_label: "Benefit measures"
    sql: ${count_pension_benefit_offered} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts with pension benefit offered out of all EOR contracts"
  }

  measure: pct_life_benefit_offered {
    type: number
    label: "% Contracts with life insurance offered"
    group_label: "Benefit measures"
    sql: ${count_life_benefit_offered} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts with life insurance benefit offered out of all EOR contracts"
  }

  measure: pct_meal_voucher_benefit_offered {
    type: number
    label: "% Contracts with meal voucher offered"
    group_label: "Benefit measures"
    sql: ${count_meal_voucher_benefit_offered} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts with meal voucher benefit offered out of all EOR contracts"
  }

  measure: pct_healthcare_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to healthcare"
    group_label: "Benefit measures"
    sql: ${count_healthcare_benefit_enrolled} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to healthcare benefit out of all EOR contracts"
  }

  measure: pct_pension_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to pension"
    group_label: "Benefit measures"
    sql: ${count_pension_benefit_enrolled} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to pension benefit out of all EOR contracts"
  }

  measure: pct_life_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to life insurance"
    group_label: "Benefit measures"
    sql: ${count_life_benefit_enrolled} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to life insurance benefit out of all EOR contracts"
  }

  measure: pct_meal_voucher_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to meal voucher"
    group_label: "Benefit measures"
    sql: ${count_meal_voucher_benefit_enrolled} / ${count};;
    drill_fields: [detail*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to meal voucher benefit out of all EOR contracts"
  }

  measure: sum_nonoptional_missing_contract_requirements {
    type: sum
    sql: ${total_non_optional_missing_files};;
    filters: {
      field: has_nonoptional_missing_contract_requirements
      value: "yes"
    }
    drill_fields: [employee_legal_name, employment_country, total_non_optional_missing_files, total_non_optional_requirements]
  }

  measure: sum_nonoptional_contract_requirements {
    type: sum
    sql: ${total_non_optional_requirements};;
    drill_fields: [detail*]
  }

  measure: sum_total_active_payslips {
    type: sum
    sql: ${total_active_payslips};;
    drill_fields: [detail*]
  }

  measure: sum_total_active_payslips_pending_approval {
    type: sum
    sql: ${total_active_payslips_pending_approval};;
    drill_fields: [detail*]
  }

  measure: sum_total_active_payslips_approved {
    type: sum
    sql: ${total_active_payslips_approved};;
    drill_fields: [detail*]
  }

  measure: total_invoices_after_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 1 THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
  }

  measure: total_invoices_before_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 0 THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
  }

  measure: min_salary {
    type: min
    sql: ${salary} ;;
  }

  measure: max_salary {
    type: max
    sql: ${salary} ;;
  }

  measure: median_salary {
    type: median
    sql: ${salary} ;;
  }

  measure: avg_health_allowance {
    type: average
    sql: ${health_allowance} ;;
  }

  measure: sum_management_fee_usd {
    type: sum
    precision: 2
    sql: ${management_fee_usd} ;;
    drill_fields: [detail*, management_fee_usd]
    value_format_name: currency_value_format
  }

  measure: sum_revenue_usd {
    type: sum
    precision: 2
    sql: ${management_fee_usd} * ${eor_management_commission} ;;
    description: "= Management fee USD * management commission"
    drill_fields: [detail*, management_fee_usd, eor_management_commission]
  }

  measure: count_distinct_employment_country {
    type: count_distinct
    sql: ${employment_country};;
  }

  measure: count_contracts_redline_requests {
    group_label: "Redline Requests"
    type: count
    filters: [has_redline_request: "True"]
    drill_fields: [detail*]
    description: "Number of contracts with redline requests"
  }

  measure: redlines_requested {
    group_label: "Redline Requests"
    type: sum
    drill_fields: [detail*]
    sql: ${redline_request_count} ;;
    description: "Number of redlines requested "
  }

  measure: quote_responded_time_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_median {
    type: median
    label: "p50 (median)"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time})) > 0
              then datediff(minute, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_AVG {
    type: average
    label: "AVG"
    value_format_name: decimal_2
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_at_time},${contract.created_at_time}), coalesce(${quote_responded_at_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: time_to_onboard_employee_median_days {
    type: median
    label: "p50 (median) days"
    group_label: "Time to onboard employee [days]"
    sql: datediff(days, ${contract.client_signed_time},${employee_contract.client_signed_time});;
  }

  measure: time_to_onboard_employee_average {
    type: average
    label: "AVG hours"
    group_label: "Time to onboard employee [hours]"
    sql: datediff(hours, ${contract.client_signed_time},${employee_contract.client_signed_time});;
  }

  measure: time_to_onboard_employee_average_days {
    type: average
    label: "AVG days"
    group_label: "Time to onboard employee [days]"
    sql: datediff(days, ${contract.client_signed_time},${employee_contract.client_signed_time});;
  }

  measure: time_quote_responded_to_client_signs_msa_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_at_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_from_quote_request_to_quote_send_to_client_ {
    type: median
    description: "Median time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Median p50"
    group_label: "Time from quote request to quote send"
    sql: datediff({% parameter timeframe_picker %}, ${created_at_time}, ${eor_contracts_base.quote_sent_to_client_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_from_quote_request_to_quote_send_to_client_avg {
    type: average
    description: "Average time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Average"
    group_label: "Time from quote request to quote send"
    sql: datediff({% parameter timeframe_picker %}, ${created_at_time}, ${eor_contracts_base.quote_sent_to_client_time})   ;;
    drill_fields: [detail*]
  }

  measure: median_time_from_quote_request_to_sow_sign {
    type: median
    description: "Median time in hours from quote request to SOW sign"
    group_label: "Time from quote request to SOW sign"
    sql: ${hours_dif_to_sign_sow} ;;
  }

  measure: average_time_from_quote_request_to_sow_sign {
    type: average
    description: "Average time in hours from quote request to SOW sign"
    group_label: "Time from quote request to SOW sign"
    sql: ${hours_dif_to_sign_sow} ;;
  }

  measure: time_from_employee_signup_to_ea_countersigned_median {
    type: median
    description: "Median time (parameter selection) from the time an employee signs up to when the EA is countersigned"
    label: "Median p50"
    group_label: "Time from employee signup to EA signed by both parties"
    sql: datediff({% parameter timeframe_picker %}, ${employee_signup_at_time}, ${employee_contract.client_signed_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_from_employee_signup_to_ea_countersigned_average {
    type: average
    description: "Average time (parameter selection) from the time an employee signs up to when the EA is countersigned"
    label: "Average"
    group_label: "Time from employee signup to EA signed by both parties"
    sql: datediff({% parameter timeframe_picker %}, ${employee_signup_at_time}, ${employee_contract.client_signed_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_avg {
    type: average
    label: "AVG"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from employee signs EA to Deel signs EA [hours]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_avg {
    type: average
    label: "AVG"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_median_days {
    type: median
    label: "p50 (median) days"
    group_label: "Time from quote requested to EA signed by both parties"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(day, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median) hours"
    group_label: "Time from quote requested to EA signed by both parties"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: count_distinct_employee_email {
    type: count_distinct
    sql: ${employee_email};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      contractor.birth_date,
      employee_email,
      organization.company_name
    ]
  }

  measure: count_onboarded {
    type: count_distinct
    filters: {
      field: is_onboarding_solved
      value: "Yes"
    }
    sql: ${contract_id};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      contractor.birth_date,
      employee_email,
      organization.company_name
    ]
  }

  measure: onboarded_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_onboarded}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: count_terminated {
    type: count_distinct
    filters: {
      field: is_termination_solved
      value: "Yes"
    }
    sql: ${contract_id};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      contractor.birth_date,
      employee_email,
      organization.company_name
    ]
  }

  measure: termination_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_terminated}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: count_signed_by_client_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${contract.client_signed_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_additional_info_reviewed_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${employee_contract.additional_information_reviewed_at_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_signed_by_employee_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${employee_contract.contractor_signed_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_signed_by_deel_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${employee_contract.client_signed_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_contract_started_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${eor_contracts_base.actual_start_raw}) AND ${eor_contracts_base.is_fully_countersigned} = true
          AND ${eor_contracts_base.actual_start_date} <= CURRENT_DATE
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_contract_start_in_future_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${eor_contracts_base.actual_start_raw}) AND ${eor_contracts_base.is_fully_countersigned} = true
          AND ${eor_contracts_base.actual_start_date} > CURRENT_DATE
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_contract_ended_mtd {
    type: sum
    sql: CASE WHEN
        iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${contract_anticipated_or_realized_end_date_date}))
        AND ${eor_contracts_base.is_fully_countersigned} = true
        AND ${contract_anticipated_or_realized_end_date_date} <= CURRENT_DATE
    THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_contract_end_in_future_mtd {
    type: sum
    sql: CASE WHEN
        iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${contract_anticipated_or_realized_end_date_date}))
        AND ${eor_contracts_base.is_fully_countersigned} = true
        AND ${contract_anticipated_or_realized_end_date_date} > CURRENT_DATE
  THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }


  measure: count_quotes_requested {
    type: sum
    sql: case when ${created_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "1) Count requested quotes"
    group_label:  "EX - Funnel measures"
  }

  measure: count_signed_by_client {
    type: sum
    sql: case when ${contract.client_signed_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "2) Count signed by client"
    group_label: "EX - Funnel measures"
  }

  measure: count_employee_signed_up {
    type: sum
    sql: case when ${employee_signup_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "3) Count employee signed up"
    group_label: "EX - Funnel measures"
  }

  measure: count_additional_info_reviewed {
    type: sum
    sql: case when ${employee_contract.additional_information_reviewed_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "4) Count additional info reviewed"
    group_label: "EX - Funnel measures"
  }

  measure: count_signed_by_employee {
    type: sum
    sql: case when ${employee_contract.contractor_signed_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "5) Count signed by employee"
    group_label: "EX - Funnel measures"
  }

  measure: count_signed_by_deel {
    type: sum
    sql: case when ${employee_contract.client_signed_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "6) Count signed by Deel"
    group_label: "EX - Funnel measures"
  }

  measure: count_contract_started {
    type: sum
    sql: case when ${actual_start_raw} <= CURRENT_TIMESTAMP AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "7) Count contract started"
    group_label: "EX - Funnel measures"
  }

  measure: count_contract_start_in_future {
    type: sum
    sql: case when ${actual_start_raw} > CURRENT_TIMESTAMP AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "8) Count contract starts in future"
    group_label: "EX - Funnel measures"
  }

  measure: count_contract_ended {
    type: sum
    sql: case when ${contract_anticipated_or_realized_end_date_date} <= CURRENT_DATE AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "9) Count contract ended"
    group_label: "EX - Funnel measures"
  }

  measure: count_during_onboarding {
    type: sum
    sql: case
        when ${is_fully_countersigned} = false AND ${contract.status} not in ('cancelled','completed','user_cancelled', 'in_progress', 'processing_payment','rejected') then 1
      end;;
    drill_fields: [detail_funnel*]
    label: "0) Count during onboarding"
    group_label: "EX - Funnel measures"
  }

  measure: count_contract_active {
    type: sum
    sql: case when ${contract.is_active_now} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "10) Count contract active"
    group_label: "EX - Funnel measures"
  }

#}

}
