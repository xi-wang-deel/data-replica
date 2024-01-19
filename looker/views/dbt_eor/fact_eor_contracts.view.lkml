include: "fact_eor_contracts_base.view.lkml"

view: fact_eor_contracts {
  extends: [fact_eor_contracts_base]

  ##################
  #---PARAMETERS---#
  ##################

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


  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: dynamic_timeframe_quote_requested {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${quote_requested_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${quote_requested_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${quote_requested_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${quote_requested_quarter}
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

  dimension: employment_state_name {
    type: string
    sql: case
          when ${employment_state} = 'ON' then 'Ontario'
          when ${employment_state} = 'QC' then 'Quebec'
          when ${employment_state} = 'NS' then 'Nova Scotia'
          when ${employment_state} = 'NB' then 'New Brunswick'
          when ${employment_state} = 'MB' then 'Manitoba'
          when ${employment_state} = 'BC' then 'British Columbia'
          when ${employment_state} = 'PE' then 'Prince Edward Island'
          when ${employment_state} = 'SK' then 'Saskatchewan'
          when ${employment_state} = 'AB' then 'Alberta'
          when ${employment_state} = 'NL' then 'Newfoundland and Labrador'
          else ${employment_state}
        end
          ;;
  }

  dimension: hours_from_sent_to_sign_by_client {
    type:  string
    sql:  case
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_time}, ${contract.client_signed_time}) <= 0 then 'Diff <= 0'
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_time}, ${contract.client_signed_time}) > 0 then 'Diff > 0'
            else 'no data'
            end ;;
  }

  dimension: hours_from_sent_to_sign_by_employee {
    type:  string
    sql:  case when datediff(hour, ${sent_to_employee_time}, ${contract.contractor_signed_time})  <= 0 then 'Diff <= 0' else 'Diff > 0' end ;;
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

  #Maciej: Use termination date, if not available use SOW end date
  dimension_group: eor_anticipated_or_realized_end_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: coalesce(${dim_eor_contracts.termination_end_date_raw}, ${end_raw}) ;;
  }

  dimension_group: duration_from_start_to_end_date_or_now {
    group_label: "Tenure"
    type: duration
    intervals: [day, week, month]
    sql_start: ${actual_start_date}::timestamp ;;
    sql_end: coalesce(${eor_anticipated_or_realized_end_date_date}::timestamp, current_timestamp()) ;;
  }

  dimension: tier_tenure {
    group_label: "Tenure"
    type: tier
    tiers: [0,3,6,9,12,15,18]
    style: integer
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
  }

  measure: avg_tenure {
    group_label: "Tenure"
    type: average
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
  }

  measure: median_tenure {
    group_label: "Tenure"
    type: number
    sql: median(${months_duration_from_start_to_end_date_or_now}) ;;
  }

  #Maciej
  dimension: dynamic_timeframe_eor_anticipated_or_realized_end_date {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${eor_anticipated_or_realized_end_date_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${eor_anticipated_or_realized_end_date_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${eor_anticipated_or_realized_end_date_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${eor_anticipated_or_realized_end_date_quarter}
    END ;;
  }

  # If natural end date has passed on active sow then use that if not termination date
  # Else termination date only
  dimension_group: eor_end_date {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: case
          when ${dim_eor_contracts.termination_status} = 'CANCELLED' then null
          when ${end_raw} < current_date() then coalesce(${dim_eor_contracts.termination_end_date_raw}, ${end_raw})
          else coalesce(${dim_eor_contracts.termination_end_date_raw}, ${contract.completed_at_time})
        end
        ;;
  }

  dimension_group: eor_benefit_end {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: ${fact_ba_benefits.end_at_raw};;
  }

  # FIELDS FOR I9 US VERIFICATION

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

  dimension: i9_days_left_before_deadline {
    group_label: "I9 dimensions - US only"
    type: number
    value_format_name: decimal_1
    sql: iff(${employment_country}= 'US', datediff('hour', current_timestamp(), ${i9_deadline}) / 24, null) ;;
  }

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

  measure: count_i9_section_2_approved {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "Yes"]
    drill_fields: [i9_detail*]
  }

  measure: count_i9_section_2_not_approved {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No"]
    drill_fields: [i9_detail*]
  }

  measure: count_i9_section_2_not_approved_deadline_missed {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "Yes"]
    drill_fields: [i9_detail*]
  }

  measure: count_i9_section_2_not_approved_deadline_in_3_days {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "No", i9_days_left_before_deadline: "<=3"]
    drill_fields: [i9_detail*]
  }


  # FIELDS FOR INSURER VALUES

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

  dimension: payroll_file_number {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: position_id {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: middle_name {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: known_as {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: residential_address2 {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: mobile_phone_number {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: payroll_group {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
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

  dimension: benefit_effective_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: coalesce(${actual_start_date}, ${contract.effective_date_date}) ;;
  }


  dimension: benefit_end_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: ${eor_benefit_end_date} ;;
  }

  dimension: salary_end_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: ${eor_end_date_date} ;;
  }

  dimension: inactive_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: rehire_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: smoker {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: disabled {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: tax_exempt {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: division_code {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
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

  dimension: insurer_contract_status {
    type: string
    group_label: "EOR Insurer fields"
    sql: ${fact_ba_benefits.provider_custom_status} ;;
  }

  dimension: is_insurer_list {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  (
          ${eor_benefit_end_date} >= current_date()
          or ${contract.status} in ('in_progress', 'processing_payment')
          or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
            and ${eor_end_date_date} >= current_date())
          )
          and ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
      ;;
  }

  dimension: is_insurer_list_3_months {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  (
          ${eor_benefit_end_date} >= current_date() - interval '3 month'
          or ${contract.status} in ('in_progress', 'processing_payment')
          or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
            and $${eor_end_date_date} >= current_date() - interval '3 month')
          )
          and ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
      ;;
  }

  dimension: is_insurer_full_file {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
          and ${contract.status} in ('in_progress', 'processing_payment', 'completed', 'cancelled', 'user_cancelled')
      ;;
  }

  # dd-mm-yyyy for MX providers

  dimension: health_plan_enrolled_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${health_plan_enrolled_date}, '-', 3), '-', split_part(${health_plan_enrolled_date}, '-', 2), '-', split_part(${health_plan_enrolled_date}, '-', 1));;
  }

  dimension: actual_start_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${actual_start_date}, '-', 3), '-', split_part(${actual_start_date}, '-', 2), '-', split_part(${actual_start_date}, '-', 1));;
  }

  dimension: confirmed_end_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${eor_benefit_end_date}, '-', 3), '-', split_part(${eor_benefit_end_date}, '-', 2), '-', split_part(${eor_benefit_end_date}, '-', 1));;
  }


  dimension: start_end_updated_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${start_end_date_updated_date}, '-', 3), '-', split_part(${start_end_date_updated_date}, '-', 2), '-', split_part(${start_end_date_updated_date}, '-', 1));;
  }

# PAYROLL FILTER FIELDS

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

  dimension_group: eor_mid_month_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    label: "Created/approved date"
    group_label: "Payroll report filters"
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, coalesce(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})));;
  }

  # If monthly then lock between 14th and 18th of month
  # If not monthly (bimonthly) and after 14th, then lock between 14th and 18th of month
  # If not monthly (bimonthly). and 14th or earlier then lock between 1st and 4th of month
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

  dimension: registered_by_icp {
    type: yesno
    sql: ${TABLE}."REGISTERED_BY_ICP" ;;
  }

  dimension_group: registered_by_icp_at {
    type: time
    timeframes: [
        date,
        week,
        month,
        quarter,
        year
    ]
    sql: CAST(${TABLE}."REGISTERED_BY_ICP_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: has_adjs_to_approve {
    type: yesno
    sql: ${TABLE}."HAS_ADJS_TO_APPROVE" ;;
  }

  dimension: is_employment_country_different_from_nationality {
    type: yesno
    sql: case when ${employee_nationality} != ${employment_country} then true else false end;;
  }

  # Dimension is_during_onboarding is required for EOR funnel in order to exclude all contracts that are during onboarding process and it's hard to indicate their final outcome.
  dimension: is_during_onboarding {
    type: yesno
    sql: case
            when ${is_fully_countersigned} = false AND ${contract.status} not in ('cancelled','completed','user_cancelled', 'in_progress', 'processing_payment','rejected') then true else false
         end ;;
  }

  dimension_group: employee_signup_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."STEP_SIGNUP_AT" ;;
  }

  dimension: days_between_requested_termination_and_contract_end_date {
    type: number
    sql: datediff(days, ${eor_end_date_date}, ${requested_termination_date_date});;
    description: "Difference in days between requested termination date and contract end date"
  }

  dimension: premature_termination {
    type: string
    sql: case when ${days_between_requested_termination_and_contract_end_date}<0 then 'Yes'
              when ${days_between_requested_termination_and_contract_end_date} is null then 'n/a' else 'No' end;;
    description: "Indicates whether contract was terminated before contract end date. If no contract end date has been specified, results will show as n/a"
  }

  dimension: has_mobility_revenue {
    type: yesno
    sql:  ${TABLE}."HAS_MOBILITY_REVENUE" ;;
    description: "Indicates whether any invoice related to the contract has an immigration-related line item."
  }

  dimension: has_mobility_management_fee_revenue {
    type: yesno
    sql:  ${TABLE}."HAS_MOBILITY_MANAGEMENT_FEE_REVENUE" ;;
    description: "Indicates whether any invoice related to the contract has a mobility management fee subscription."
  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    sql:  ${TABLE}."HAS_MOBILITY_MANAGEMENT_FEE_SUBSCRIPTION" ;;
    description: "Indicates whether a contract has a related mobility management fee subscription, but doesn't necessarily indicate revenue."
  }

  dimension_group: client_sign_sow_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CLIENT_SIGN_SOW_AT" ;;
  }

dimension_group: dif_to_sign_sow {
  type: duration
  sql_start: ${created_time};;
  sql_end: ${client_sign_sow_at_time} ;;
  intervals: [day, hour]
}

  dimension_group: deel_countersign_ea_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DEEL_COUNTERSIGN_EA_AT" ;;
  }

  # QUOTE REJECTION FIELDS

  dimension: quote_rejection_reason {
    type: string
    sql:  ${TABLE}."QUOTE_REJECTION_REASON" ;;
    description: "Reason as to why the quote has been rejected by Deel"
  }

  dimension: is_quote_rejected {
    type: yesno
    sql:  IFF(${TABLE}."QUOTE_REJECTION_REASON" IS NOT NULL, TRUE, FALSE) ;;
    description: "Whether the quote has been rejected"
  }

  dimension: first_rejection_type {
    type: string
    sql:  ${TABLE}."FIRST_REJECTION_TYPE" ;;
    description: "Whether first quote was rejected by Deel / Client"
  }

  dimension: first_rejection_reason {
    type: string
    sql:  ${TABLE}."FIRST_REJECTION_REASON" ;;
    description: "First rejection reason"
  }

  dimension: first_rejection_message {
    type: string
    sql:  ${TABLE}."FIRST_REJECTION_MESSAGE" ;;
    description: "First detailed rejection reason"
  }

  dimension_group: first_rejection_at {
    description: "First rejection time"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_REJECTION_AT" ;;
  }


   # CLIENT EA REVIEW FIELDS

  dimension: is_ea_review_enabled {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."IS_EA_REVIEW_ENABLED" ;;
    description: "Indicates whether the client has requested to review the EA before Deel sends to employee"
  }

    dimension_group: ea_client_reviewed_at {
    group_label: "EA Client Review"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EA_CLIENT_REVIEW_AT" ;;
  }

  dimension: ea_request_changes_reason {
    group_label: "EA Client Review"
    type: string
    sql:  ${TABLE}."EA_REQUEST_CHANGES_REASON" ;;
    description: "Type of change client would like to make to the EA before sending to the employee"
  }

  # FX CONTRACTS FEATURE FIELD

  dimension: is_fx_contract {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."IS_FX_CONTRACT" ;;
    description: "Whether contract currency is different to local employement country currency"
  }

  # QUOTE AUTOMATION FEATURE

  dimension: is_auto_quote_validation_passed {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."IS_AUTO_QUOTE_VALIDATION_PASSED" ;;
    description: "Whether quote passed the title and scope of work validation"
  }

  # REDLINE REQUESTS

  dimension: has_redline_request {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."HAS_REDLINE_REQUEST" ;;
    description: "Whether contract has a redline request"
  }

  dimension: redline_request_count {
    group_label: "Redline Requests"
    type: number
    sql:  ${TABLE}."REDLINE_REQUEST_COUNT" ;;
    description: "THe number of redline requests"
  }

  dimension_group: first_redline_requested_at {
    group_label: "Redline Requests"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_REDLINE_REQUESTED_AT" ;;
  }

  # WENT INK CONTRACTS

  dimension: is_ea_wet_ink_signature_required {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."IS_EA_WET_INK_SIGNATURE_REQUIRED" ;;
    description: "Whether the contract requires a wet ink signature"
  }

  # EOR CONTRACTS FLAGS

  dimension: has_signing_bonus {
    group_label: "EOR Contract Type Flags"
    type: yesno
    sql:  ${TABLE}."HAS_SIGNING_BONUS" ;;
    description: "Whether the contract has a signing bonus included"
  }

  dimension: has_variable_compensation {
    type: yesno
    sql:  ${TABLE}."HAS_VARIABLE_COMPENSATION" ;;
    description: "Whether the contract has variable compensation included"
  }

  dimension: has_probation_period {
    type: yesno
    sql:  ${TABLE}."HAS_PROBATION_PERIOD" ;;
    description: "Whether the contract has a probation period"
  }

  dimension: is_definite_contract {
    type: yesno
    sql:  ${TABLE}."IS_DEFINITE_CONTRACT" ;;
    description: "Whether contract is a definite one"
  }

  dimension: time_off_type {
    type: string
    sql:  ${TABLE}."TIME_OFF_TYPE" ;;
    description: "Standard of specific time off"
  }

  dimension: has_fixed_adjustment_from_quote_flow {
    type: yesno
    sql:  ${TABLE}."HAS_FIXED_ADJUSTMENT_FROM_QUOTE_FLOW" ;;
    description: "Whether contract is a definite one"
  }

  # ONBOARDING CANCELLATION OR DELAYS

  dimension: is_tenure_shorter_than_6_months {
    group_label: "Tenure"
    type: yesno
    sql:  ${TABLE}."IS_TENURE_SHORTER_THAN_6_MONTHS" ;;
  }

  dimension: termination_end_date {
    group_label: "Tenure"
    type: yesno
    sql:  ${TABLE}."TERMINATION_END_DATE" ;;
  }

  dimension: cancellation_reason {
    group_label: "Onboarding related"
    type: string
    sql:  ${TABLE}."CANCELLATION_REASON" ;;
  }

  dimension: cancellation_message {
    group_label: "Onboarding related"
    type: string
    sql:  ${TABLE}."CANCELLATION_MESSAGE" ;;
  }

  dimension: is_employee_onboarding_delayed {
    group_label: "Onboarding related"
    type: yesno
    sql:  ${TABLE}."IS_EMPLOYEE_ONBOARDING_DELAYED" ;;
  }

# EOR PRICING EXPERIMENT FLAG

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

  ################
  #---  SETS  ---#
  ################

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
      created_time,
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


  ################
  #---MEASURES---#
  ################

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

  dimension: has_uptodate_bank_info{
    type:  yesno
    sql:  ${bank_info_payload} is not null;;
    hidden: yes
  }

  measure: count_missing_bank_details {
    type: count
    filters: {
      field: has_uptodate_bank_info
      value: "no"
    }
    drill_fields: [detail*]
  }

  dimension: has_nonoptional_missing_contract_requirements{
    type:  yesno
    sql:  ${total_non_optional_missing_files} > 0;;
    hidden: yes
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


# EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO QUOTE RESPONDED [MINUTES]
  measure: quote_responded_time_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_median {
    type: median
    label: "p50 (median)"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0
              then datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_AVG {
    type: average
    label: "AVG"
    value_format_name: decimal_2
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [detail*]
  }

# EOR EX DASHBOARD: TIME FROM QUOTE RESPONDED TO MSA SIGNED BY CLIENT [HOURS]
  measure: time_to_onboard_employee_median {
    type: median
    label: "p50 (median) hours"
    group_label: "Time to onboard employee [hours]"
    sql: datediff(hours, ${contract.client_signed_time},${employee_contract.client_signed_time});;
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
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

# EOR EX DASHBOARD: TIME FROM QUOTE REQUEST BY CLIENT TO QUOTE SIGNED/SENT BY EOR

  measure: time_from_quote_request_to_quote_send_to_client_ {
    type: median
    description: "Median time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Median p50"
    group_label: "Time from quote request to quote send"
    sql: datediff({% parameter timeframe_picker %}, ${created_time}, ${eor_contracts_base.quote_sent_to_client_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_from_quote_request_to_quote_send_to_client_avg {
    type: average
    description: "Average time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Average"
    group_label: "Time from quote request to quote send"
    sql: datediff({% parameter timeframe_picker %}, ${created_time}, ${eor_contracts_base.quote_sent_to_client_time})   ;;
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

# EOR EX DASHBOARD: TIME FROM EMPLOYEE SIGNUP TO EA COUNTERSIGN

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

# EOR EX DASHBOARD: TIME FROM MSA SIGNED BY CLIENT TO DEPOSIT PAID [HOURS]

  measure: time_client_signs_msa_to_deposit_paid_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_avg {
    type: average
    label: "AVG"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_time})
              end;;
    drill_fields: [detail*]
  }

# EOR EX DASHBOARD: TIME FROM EA SIGNED BY EMPLOYEE TO DEEL COUNTERSIGN [HOURS]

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

# EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO EA SIGNED BY BOTH PARTIES [HOURS]

  measure: time_quote_requested_to_ea_sign_by_both_parties_median_days {
    type: median
    label: "p50 (median) days"
    group_label: "Time from quote requested to EA signed by both parties"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(day, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median) hours"
    group_label: "Time from quote requested to EA signed by both parties"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }


# EOR EX DASHBOARD: TIME FROM FIRST DEPOSIT PAID TO EA SIGNED BY BOTH PARTIES [HOURS]

  measure: time_deposit_paid_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [detail*]
  }

  # EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO FIRST DEPOSIT CREATED [hours]

  measure: time_quote_requested_to_deposit_created_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_time})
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

  dimension: is_onboarding_solved {
    type: yesno
    label: "Is Onboarded"
    sql:  case when ${employee_contract.contractor_signed_raw}  is null then false else true end;;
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

  dimension: is_termination_solved {
    type: yesno
    label: "Is Terminated"
    sql:  case when ${dim_eor_contracts.termination_status} = 'COMPLETED'
      then true else false  end;;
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


# Month to date measures
  measure: count_quotes_requested_mtd {
    type: sum
    sql: CASE WHEN
      iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${created_raw})
      THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label:  "EX - Month to date measures"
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
            iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${eor_anticipated_or_realized_end_date_date}))
            AND ${eor_contracts_base.is_fully_countersigned} = true
            AND ${eor_anticipated_or_realized_end_date_date} <= CURRENT_DATE
        THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

  measure: count_contract_end_in_future_mtd {
    type: sum
    sql: CASE WHEN
            iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${eor_anticipated_or_realized_end_date_date}))
            AND ${eor_contracts_base.is_fully_countersigned} = true
            AND ${eor_anticipated_or_realized_end_date_date} > CURRENT_DATE
      THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date measures"
  }

# Funnel measures


  measure: count_quotes_requested {
    type: sum
    sql: case when ${created_raw} is not null then 1 end;;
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
    sql: case when ${eor_anticipated_or_realized_end_date_date} <= CURRENT_DATE AND ${is_fully_countersigned} = true then 1 end;;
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

}

#####################
#---DERIVED TABLE---#
#####################


view: derived_active_nondeel_country_count {

  derived_table: {
    sql:
        select
          ecs.employment_country,
          count(*) as total_count,
          rank() over (order by count(*) desc) AS rnk
        from "DBT_EOR"."FACT_EOR_CONTRACTS" ecs
          left join "DBT_POSTGRES_RDS"."FACT_CONTRACTS" c
          on ecs.contract_id = c.contract_id
          left join "DBT_EOR"."DIM_EORS" eor
        where
          c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')
          and eor.eor_type <> 'deel'
        group by 1
        order by 2 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
  }

  dimension: total_count {
    type: number
    sql: ${TABLE}.total_count ;;
  }

  dimension: rnk {
    type: number
    sql: ${TABLE}.rnk ;;
  }

  dimension: ranked_country {
    type: string
    sql:
        case
          when ${rnk} < 10 THEN '0'|| ${rnk} || ') ' || ${employment_country}
          else ${rnk} || ') ' || ${employment_country}
        end ;;
  }

}
