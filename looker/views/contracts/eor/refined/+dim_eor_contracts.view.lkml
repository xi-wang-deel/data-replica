include: "../base/dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/benefits/base/fact_ba_benefits.view.lkml"
include: "/looker/views/contracts/eor/documents/base/i9_sections_2.view.lkml"
include: "/looker/views/contracts/eor/sow_and_amendments/base/fact_eor_sow.view.lkml"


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
#------SETS------#
##################

#{

  set: pure_set {
    fields: [
      contract_id,
      contract_oid,
      employee_legal_name,
      employment_country,
      employee_nationality,
      actual_start_date,
      contract_end_date
    ]
  }

  set: all_measures {
    fields: [
      count,
      count_distinct_organizations,
      avg_quote_ammendments,
      sum_quote_ammendments,
      count_contracts_ea_review_enabled,
      count_fx_contracts,
      count_contracts_w_mobility_rev,
      count_contracts_w_mobility_mgmt_fee,
      count_contracts_w_mobility_mgmt_fee_subscription,
      count_and_percentage_hovering,
      count_deel,
      count_non_deel,
      count_missing_bank_details,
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
      pct_mental_health_benefit_enrolled,
      count_orgs_healthcare_benefit_offered,
      count_orgs_pension_benefit_offered,
      count_orgs_life_benefit_offered,
      count_orgs_meal_voucher_benefit_offered,
      count_orgs_fertility_benefit_offered,
      count_orgs_mental_health_benefit_offered,
      pct_orgs_healthcare_benefit_offered,
      pct_orgs_pension_benefit_offered,
      pct_orgs_life_benefit_offered,
      pct_orgs_meal_voucher_benefit_offered,
      pct_orgs_fertility_benefit_offered,
      pct_orgs_mental_health_benefit_offered,
      sum_nonoptional_missing_contract_requirements,
      sum_nonoptional_contract_requirements,
      sum_total_active_payslips,
      sum_total_active_payslips_pending_approval,
      sum_total_active_payslips_approved,
      total_invoices_after_15th,
      total_invoices_before_15th,
      min_compensation_rate,
      max_compensation_rate,
      median_compensation_rate,
      avg_health_allowance,
      sum_management_fee_usd,
      sum_revenue_usd,
      count_distinct_employment_country,
      count_contracts_redline_requests,
      redlines_requested,
      quote_responded_time_p10,
      quote_responded_time_p25,
      quote_responded_time_median,
      quote_responded_time_p75,
      quote_responded_time_p90,
      quote_responded_time_AVG,
      time_to_onboard_employee_median_days,
      time_to_onboard_employee_median,
      time_to_onboard_employee_average,
      time_to_onboard_employee_average_days,
      time_quote_responded_to_client_signs_msa_median,
      time_quote_responded_to_client_signs_msa_avg,
      time_quote_responded_to_client_signs_msa_p10,
      time_quote_responded_to_client_signs_msa_p25,
      time_quote_responded_to_client_signs_msa_p75,
      time_quote_responded_to_client_signs_msa_p90,
      time_from_quote_request_to_quote_send_to_client_,
      time_from_quote_request_to_quote_send_to_client_avg,
      median_time_from_quote_request_to_sow_sign,
      average_time_from_quote_request_to_sow_sign,
      time_from_employee_signup_to_ea_countersigned_median,
      time_from_employee_signup_to_ea_countersigned_average,
      time_client_signs_msa_to_deposit_paid_median,
      time_client_signs_msa_to_deposit_paid_avg,
      time_client_signs_msa_to_deposit_paid_p10,
      time_client_signs_msa_to_deposit_paid_p25,
      time_client_signs_msa_to_deposit_paid_p75,
      time_client_signs_msa_to_deposit_paid_p90,
      time_employee_signs_ea_to_client_signs_ea_median,
      time_employee_signs_ea_to_client_signs_ea_avg,
      time_employee_signs_ea_to_client_signs_ea_p10,
      time_employee_signs_ea_to_client_signs_ea_p25,
      time_employee_signs_ea_to_client_signs_ea_p75,
      time_employee_signs_ea_to_client_signs_ea_p90,
      time_quote_requested_to_ea_sign_by_both_parties_median_days,
      time_quote_requested_to_ea_sign_by_both_parties_median,
      time_quote_requested_to_ea_sign_by_both_parties_avg,
      time_quote_requested_to_ea_sign_by_both_parties_p10,
      time_quote_requested_to_ea_sign_by_both_parties_p25,
      time_quote_requested_to_ea_sign_by_both_parties_p75,
      time_quote_requested_to_ea_sign_by_both_parties_p90,
      time_deposit_paid_to_ea_sign_by_both_parties_median,
      time_deposit_paid_to_ea_sign_by_both_parties_avg,
      time_deposit_paid_to_ea_sign_by_both_parties_p10,
      time_deposit_paid_to_ea_sign_by_both_parties_p25,
      time_deposit_paid_to_ea_sign_by_both_parties_p75,
      time_deposit_paid_to_ea_sign_by_both_parties_p90,
      time_quote_requested_to_deposit_created_median,
      time_quote_requested_to_deposit_created_avg,
      time_quote_requested_to_deposit_created_p10,
      time_quote_requested_to_deposit_created_p25,
      time_quote_requested_to_deposit_created_p75,
      time_quote_requested_to_deposit_created_p90,
      count_distinct_employee_email,
      count_onboarded,
      onboarded_rate,
      count_terminated,
      termination_rate,
      count_signed_by_client_mtd,
      count_additional_info_reviewed_mtd,
      count_signed_by_employee_mtd,
      count_signed_by_deel_mtd,
      count_contract_started_mtd,
      count_contract_start_in_future_mtd,
      count_contract_ended_mtd,
      count_contract_end_in_future_mtd,
      count_quotes_requested,
      count_signed_by_client,
      count_employee_signed_up,
      count_additional_info_reviewed,
      count_signed_by_employee,
      count_signed_by_deel,
      count_contract_started,
      count_contract_start_in_future,
      count_contract_ended,
      count_during_onboarding,
      count_contract_active,
      avg_tenure,
      median_tenure,
      count_i9_section_2_approved,
      count_i9_section_2_not_approved,
      count_i9_section_2_not_approved_deadline_missed,
      count_i9_section_2_not_approved_deadline_in_3_days,
      count_quotes_requested_mtd
    ]
  }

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
      status,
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
      status,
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
      eor_type,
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

  set: details_benefits_healthcare {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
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
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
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
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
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
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
      end_date,
      organization.csm,
      is_meal_voucher_benefit_offered,
      is_enrolled_to_meal_voucher_benefit
    ]
  }

  set: details_benefits_fertility {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employment_country,
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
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
      employee_legal_name,
      is_active_now,
      status,
      actual_start_date,
      end_date,
      organization.csm,
      is_mental_health_benefit_offered,
      is_enrolled_to_mental_health_benefit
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
        when ${is_internal} = false then ${TABLE}."FIRST_MONTH_SALARY"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."FIRST_MONTH_SALARY"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract Core Info"
  }

  dimension: compensation_rate {
    type: number
    sql:
      case
        when ${is_internal} = false then ${TABLE}."COMPENSATION_RATE"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."COMPENSATION_RATE"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract Core Info"
  }

  dimension: compensation_rate_usd {
    type: number
    sql:
      case
        when ${is_internal} = false then ${TABLE}."COMPENSATION_RATE_USD"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."COMPENSATION_RATE_USD"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract Core Info"
  }

  dimension: ammendments_count_tier {
    type: tier
    tiers: [0,1,3,5,10]
    style: integer
    sql: ${TABLE}."AMMENDMENTS_COUNT" ;;
    hidden: yes
  }

  # dimension_group: sow_effective_timezone {
  #   type: time
  #   timeframes: [
  #     time,
  #     date,
  #   ]
  #   sql: convert_timezone(${contract.timezone}, ${eor_sow.effective_raw}) ;;
  #   group_label: "Timezones"
  # }

  dimension: dynamic_timeframe_quote_requested {
    group_label: "Quote Timestamps"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${quote_requested_at_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${quote_requested_at_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${quote_requested_at_month}
    END ;;
  }

  dimension: dynamic_timeframe_contract_created {
    type: string
    group_label: "Created/Updated Timestamps"
    description: "Dynamic timeframe of contract creation - adjusted using 'Timeframe picker'"
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' THEN ${created_at_date}
      when {% parameter timeframe_picker %} = 'Week' THEN ${created_at_week}
      when {% parameter timeframe_picker %} = 'Month' THEN ${created_at_month}
    end ;;
  }

  dimension: dynamic_timeframe_invitation_sent {
    type: string
    group_label: "Contract Milestones"
    description: "Dynamic timeframe of invitation sent at - adjusted using 'Timeframe picker'"
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' THEN ${invitation_sent_at_date}
      when {% parameter timeframe_picker %} = 'Week' THEN ${invitation_sent_at_week}
      when {% parameter timeframe_picker %} = 'Month' THEN ${invitation_sent_at_month}
    end ;;
  }


  dimension: dynamic_timeframe_actual_start_date {
    type: string
    group_label: "Contract Milestones"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${actual_start_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${actual_start_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${actual_start_month}
    END ;;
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
    group_label: "Mobility"
  }

  dimension: mobility_proof_of_work_days_until_expiry {
    type: number
    group_label: "Mobility"
    sql: datediff(day, current_date(), ${proof_of_work_expiration_date});;
  }

  dimension: mobility_proof_of_work_expiration_category {
    type: string
    group_label: "Mobility"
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
    group_label: "Contract Core Info"
    type: tier
    tiers: [0,3,6,9,12,15,18]
    style: integer
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
  }

  dimension: dynamic_timeframe_eor_anticipated_or_realized_end_date {
    type: string
    group_label: "Contract Milestones"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${contract_anticipated_or_realized_end_date_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${contract_anticipated_or_realized_end_date_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${contract_anticipated_or_realized_end_date_month}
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
    sql: ${TABLE}.is_i9_section_2_approved ;;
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

  dimension: start_end_updated_date_dd_mm_yyyy {
    group_label: "Created/Updated Timestamps"
    type: string
    sql: concat(split_part(${start_end_date_updated_at_date}, '-', 3), '-', split_part(${start_end_date_updated_at_date}, '-', 2), '-', split_part(${start_end_date_updated_at_date}, '-', 1));;
  }

  dimension: health_plan_enrolled_date_dd_mm_yyyy {
    group_label: "Benefit Info"
    type: string
    sql: concat(split_part(${health_plan_enrolled_at_date}, '-', 3), '-', split_part(${health_plan_enrolled_at_date}, '-', 2), '-', split_part(${health_plan_enrolled_at_date}, '-', 1));;
  }

  dimension: fully_working {
    type:  string
    group_label: "EOR Insurer fields"
    sql: 'Yes' ;;
  }

  # dimension: is_insurer_list {
  #   type: yesno
  #   group_label: "EOR Insurer fields"
  #   sql:  (
  #         ${fact_ba_benefits.end_at_date} >= current_date()
  #         or ${contract.status} in ('in_progress', 'processing_payment')
  #         or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
  #           and ${contract_end_date} >= current_date())
  #         )
  #         and ${contract.client_signed_raw} is not null
  #         and ${contract.contractor_signed_raw} is not null
  #         and ${employee_contract.client_signed_raw} is not null
  #         and ${employee_contract.contractor_signed_raw} is not null
  #     ;;
  # }

  # dimension: payroll_lock_date_filter{
  #   type: yesno
  #   group_label: "Payroll report filters"
  #   sql: case
  #         when ${eor_payroll_cycle_type} = 'MONTHLY'
  #           and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
  #           and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
  #         when ${eor_payroll_cycle_type} != 'MONTHLY'
  #           and day({% parameter date_selector %}) > 14
  #           and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
  #           and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
  #         when ${eor_payroll_cycle_type} != 'MONTHLY'
  #           and day({% parameter date_selector %}) <= 14
  #           and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %})
  #           and date_trunc('month', {% parameter date_selector %}) + interval '3 day' then 'true'
  #         else 'false'
  #       end
  #       ;;
  # }

  dimension: bimonthly_before_10th {
    type: yesno
    group_label: "Payroll Info"
    sql: case
          when day({% parameter date_selector %}) < 10 and ${eor_payroll_cycle_type} != 'BIMONTHLY' then 'false'
          else 'true'
        end;;
  }

  dimension: eor_internal_in_payroll {
    type: yesno
    group_label: "Payroll Info"
    sql:  case
            when ${is_internal} is null or ${is_internal} = 'false' or
              (${is_internal} = 'true' and ${employment_country} not in ('IL', 'US', 'DE', 'GB'))
              then 'true'
            else 'false'
          end
      ;;
  }

  dimension: days_between_requested_termination_and_contract_end_date {
    group_label: "Termination Durations"
    type: number
    sql: datediff(days, ${end_date}, ${requested_termination_timezone_date});;
    description: "Difference in days between requested termination date and contract end date"
  }

  dimension: premature_termination {
    group_label: "Termination Flags"
    type: string
    sql: case when ${days_between_requested_termination_and_contract_end_date}<0 then 'Yes'
      when ${days_between_requested_termination_and_contract_end_date} is null then 'n/a' else 'No' end;;
    description: "Indicates whether contract was terminated before contract end date. If no contract end date has been specified, results will show as n/a"
  }

  dimension: is_quote_rejected {
    group_label: "Quote Info"
    type: yesno
    sql:  IFF(${TABLE}."QUOTE_REJECTION_REASON" IS NOT NULL, TRUE, FALSE) ;;
    description: "Whether the quote has been rejected"
  }

  dimension: is_quote_sitting {
    group_label: "Quote Info"
    description: "If the quote has been sitting for more than 4 days without the SOW being signed by the client"
    type: yesno
    sql: iff(datediff('day', ${TABLE}."CREATED_AT", current_date) >= 4 AND ${client_sign_sow_at_date} IS null, true, false) ;;
  }

  dimension: quote_sitting_period {
    group_label: "Quote Info"
    description: "How long the quote has been sitting for where is_quote_sitting dimension is true i.e. has been sitting for more than 4 days"
    type: number
    sql: iff(${is_quote_sitting} = TRUE, datediff('day', ${TABLE}."CREATED_AT", current_date), null) ;;
  }

  dimension: is_onboarding_solved {
    type: yesno
    group_label: "Onboarding flags"
    label: "Is Onboarded"
    sql: ${TABLE}.is_onboarding_solved ;;
  }

  dimension: is_termination_solved {
    type: yesno
    group_label: "Termination Flags"
    label: "Is Terminated"
    sql:  case when ${termination_status} = 'COMPLETED'
      then true else false  end;;
  }

  # dimension: created_approved_in_payroll {
  #   type: yesno
  #   group_label: "Payroll report filters"
  #   sql:  case
  #           when ${eor_payroll_cycle_type} = 'BIMONTHLY' and convert_timezone(${timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
  #             and convert_timezone(${timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '15 day') then 'true'
  #           when ${eor_payroll_cycle_type} != 'BIMONTHLY' and convert_timezone(${timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
  #             and convert_timezone(${timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '1 month') then 'true'
  #           when convert_timezone(${timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
  #             and ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id} then 'true'
  #           else 'false'
  #         end
  #   ;;
  # }

  dimension_group: duration_from_start_to_end_date_or_now {
    group_label: "Contract Durations"
    type: duration
    intervals: [day, week, month]
    sql_start: ${actual_start_date}::timestamp ;;
    sql_end: coalesce(${contract_anticipated_or_realized_end_date_date}::timestamp, current_timestamp()) ;;
  }

  dimension_group: dif_to_sign_sow {
    type: duration
    sql_start: ${created_at_time};;
    sql_end: ${client_sign_sow_at_time} ;;
    intervals: [day, hour]
    group_label: "Contract Durations"
  }

  dimension: is_quote_resubmitted {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if quote was resubmitted."
    sql:  case when ${resubmitted_at_date} is not null
      then true else false end ;;
  }

  dimension: is_vip {
    type: yesno
    group_label: "Contract Core Info"
    description: "Boolean field to determine if contract belongs to VIP."
    sql:  case when ARRAY_CONTAINS('vip eor'::VARIANT,${current_tags}) = true
      then true else false end ;;
  }

  dimension: is_on_site {
    type: yesno
    group_label: "Onboarding flags"
    description: "Boolean field to determine if contract belongs to onsite worker"
    sql:  case when ARRAY_CONTAINS('on site'::VARIANT,${current_tags}) = true
      then true else false end ;;
  }

  dimension: is_expedite {
    type: yesno
    group_label: "Onboarding flags"
    description: "Boolean field to determine if expedite onboarding was requested during quote creation"
    sql:  case when ARRAY_CONTAINS('expedite'::VARIANT,${current_tags}) = true
      then true else false end ;;
  }

  dimension: is_benefit_exception {
    type: yesno
    group_label: "Benefit Info"
    description: "Boolean field to flag cases we make Benefits discrimination exceptions and approve the risk"
    sql:  case when ARRAY_CONTAINS('benefit exception'::VARIANT,${current_tags}) = true
      then true else false end ;;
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

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct Organizations"
  }

  measure: avg_quote_ammendments {
    type: average
    group_label: "Contract Features"
    precision: 2
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [detail*]
  }

  measure: sum_quote_ammendments {
    type: sum
    precision: 2
    group_label: "Contract Features"
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [detail*]
  }

  measure: count_contracts_ea_review_enabled {
    type: count
    filters: [is_ea_review_enabled: "true"]
    drill_fields: [detail*]
    group_label: "Contract Counts"
    description: "Number of contracts where reviewing the EA before sending to the employee is allowed or not"
  }

  measure: count_fx_contracts {
    type: count
    filters: [is_fx_contract: "true"]
    drill_fields: [detail*]
    description: "Number of FX contracts"
    group_label: "Contract Counts"
  }

  measure: count_contracts_w_mobility_rev {
    type: count
    filters: [has_mobility_revenue: "true"]
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  measure: count_contracts_w_mobility_mgmt_fee {
    type: count
    filters: [has_mobility_management_fee_revenue: "true"]
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  measure: count_contracts_w_mobility_mgmt_fee_subscription {
    type: count
    filters: [has_mobility_management_fee_subscription: "true"]
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  measure: count_percent {
    type: percent_of_total
    hidden: yes
    sql: ${count};;
  }

  measure: count_and_percentage_hovering {
    type: count
    group_label: "Contract Counts"
    drill_fields: [contract.admin_dash_link,employee_legal_name, employment_country]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
  }

  measure: count_deel {
    type: sum
    sql: CASE
            WHEN ${eor_type} ='deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  measure: count_non_deel {
    type: sum
    sql: CASE
            WHEN ${eor_type} <> 'deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  measure: count_missing_bank_details {
    type: count
    filters: {
      field: has_up_to_date_bank_info
      value: "no"
    }
    drill_fields: [detail*]
    group_label: "Contract Counts"
  }

  # BENEFITS MEASURES - CONTRACT GRANULARITY

  measure: count_healthcare_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_healthcare_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count EOR contracts with healthcare benefit offered"
  }

  measure: count_pension_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_pension_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count EOR contracts with pension benefit offered"
  }

  measure: count_life_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_life_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_life*]
    description: "Count EOR contracts with life insurance benefit offered"
  }

  measure: count_meal_voucher_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_meal_voucher_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count EOR contracts with meal voucher benefit offered"
  }

  measure: count_fertility_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_fertility_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count EOR contracts with fertility benefit offered"
  }

  measure: count_mental_health_benefit_offered {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_mental_health_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count EOR contracts with mental health benefit offered"
  }

  measure: count_healthcare_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_healthcare_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count EOR contracts enrolled to healthcare benefit"
  }

  measure: count_pension_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_pension_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count EOR contracts enrolled to pension benefit"
  }

  measure: count_life_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_life_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_life*]
    description: "Count EOR contracts enrolled to life insurance benefit"
  }

  measure: count_meal_voucher_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_meal_voucher_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count EOR contracts enrolled to meal voucher benefit"
  }

  measure: count_fertility_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_fertility_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count EOR contracts enrolled to fertility benefit"
  }

  measure: count_mental_health_benefit_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_mental_health_benefit
      value: "yes"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count EOR contracts enrolled to mental health benefit"
  }

  measure: count_healthcare_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_healthcare_benefit
      value: "no"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count EOR contracts not enrolled to healthcare benefit"
  }

  measure: count_pension_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_pension_benefit
      value: "no"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count EOR contracts not enrolled to pension benefit"
  }

  measure: count_life_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_life_benefit
      value: "no"
    }
    drill_fields: [details_benefits_life*]
    description: "Count EOR contracts not enrolled to life insurance benefit"
  }

  measure: count_meal_voucher_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_meal_voucher_benefit
      value: "no"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count EOR contracts not enrolled to meal voucher benefit"
  }

  measure: count_fertility_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_fertility_benefit
      value: "no"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count EOR contracts not enrolled to fertility benefit"
  }

  measure: count_mental_health_benefit_not_enrolled {
    type: count
    group_label: "Benefit"
    filters: {
      field: is_enrolled_to_mental_health_benefit
      value: "no"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count EOR contracts not enrolled to mental health benefit"
  }

  measure: pct_healthcare_benefit_offered {
    type: number
    label: "% Contracts with healthcare offered"
    group_label: "Benefit"
    sql: ${count_healthcare_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_healthcare*]
    value_format_name: percent_2
    description: "% of EOR contracts with healthcare benefit offered out of all EOR contracts"
  }

  measure: pct_pension_benefit_offered {
    type: number
    label: "% Contracts with pension offered"
    group_label: "Benefit"
    sql: ${count_pension_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_pension*]
    value_format_name: percent_2
    description: "% of EOR contracts with pension benefit offered out of all EOR contracts"
  }

  measure: pct_life_benefit_offered {
    type: number
    label: "% Contracts with life insurance offered"
    group_label: "Benefit"
    sql: ${count_life_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_life*]
    value_format_name: percent_2
    description: "% of EOR contracts with life insurance benefit offered out of all EOR contracts"
  }

  measure: pct_meal_voucher_benefit_offered {
    type: number
    label: "% Contracts with meal voucher offered"
    group_label: "Benefit"
    sql: ${count_meal_voucher_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_meal_voucher*]
    value_format_name: percent_2
    description: "% of EOR contracts with meal voucher benefit offered out of all EOR contracts"
  }

  measure: pct_fertility_benefit_offered {
    type: number
    label: "% Contracts with fertility offered"
    group_label: "Benefit"
    sql: ${count_fertility_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_fertility*]
    value_format_name: percent_2
    description: "% of EOR contracts with fertility benefit offered out of all EOR contracts"
  }

  measure: pct_mental_health_benefit_offered {
    type: number
    label: "% Contracts with mental health offered"
    group_label: "Benefit"
    sql: ${count_mental_health_benefit_offered} / nullif(${count}, 0);;
    drill_fields: [details_benefits_mental_health*]
    value_format_name: percent_2
    description: "% of EOR contracts with mental health benefit offered out of all EOR contracts"
  }

  measure: pct_healthcare_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to healthcare"
    group_label: "Benefit"
    sql: ${count_healthcare_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_healthcare*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to healthcare benefit out of all EOR contracts"
  }

  measure: pct_pension_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to pension"
    group_label: "Benefit"
    sql: ${count_pension_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_pension*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to pension benefit out of all EOR contracts"
  }

  measure: pct_life_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to life insurance"
    group_label: "Benefit"
    sql: ${count_life_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_life*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to life insurance benefit out of all EOR contracts"
  }

  measure: pct_meal_voucher_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to meal voucher"
    group_label: "Benefit"
    sql: ${count_meal_voucher_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_meal_voucher*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to meal voucher benefit out of all EOR contracts"
  }

  measure: pct_fertility_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to fertility"
    group_label: "Benefit"
    sql: ${count_fertility_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_fertility*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to fertility benefit out of all EOR contracts"
  }

  measure: pct_mental_health_benefit_enrolled {
    type: number
    label: "% Contracts enrolled to mental health"
    group_label: "Benefit"
    sql: ${count_mental_health_benefit_enrolled} / nullif(${count}, 0);;
    drill_fields: [details_benefits_mental_health*]
    value_format_name: percent_2
    description: "% of EOR contracts enrolled to mental health benefit out of all EOR contracts"
  }

  # BENEFITS MEASURES - ORGANIZATION GRANULARITY

  measure: count_orgs_healthcare_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_healthcare_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_healthcare*]
    description: "Count Organizations with healthcare benefit offered"
  }

  measure: count_orgs_pension_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_pension_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_pension*]
    description: "Count Organizations with pension benefit offered"
  }

  measure: count_orgs_life_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_life_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_life*]
    description: "Count Organizations with life insurance benefit offered"
  }

  measure: count_orgs_meal_voucher_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_meal_voucher_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_meal_voucher*]
    description: "Count Organizations with meal voucher benefit offered"
  }

  measure: count_orgs_fertility_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_fertility_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_fertility*]
    description: "Count Organizations with fertility benefit offered"
  }

  measure: count_orgs_mental_health_benefit_offered {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "Benefits - Orgs"
    filters: {
      field: is_mental_health_benefit_offered
      value: "yes"
    }
    drill_fields: [details_benefits_mental_health*]
    description: "Count Organizations with mental health benefit offered"
  }

   measure: pct_orgs_healthcare_benefit_offered {
    type: number
    label: "% Orgs with healthcare offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_healthcare_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_healthcare_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with healthcare benefit offered out of all Orgs"
  }

  measure: pct_orgs_pension_benefit_offered {
    type: number
    label: "% Orgs with pension offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_pension_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_pension_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with pension benefit offered out of all Orgs"
  }

  measure: pct_orgs_life_benefit_offered {
    type: number
    label: "% Orgs with life insurance offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_life_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_life_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with life insurance benefit offered out of all Orgs"
  }

  measure: pct_orgs_meal_voucher_benefit_offered {
    type: number
    label: "% Orgs with meal voucher offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_meal_voucher_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_meal_voucher_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with meal voucher benefit offered out of all Orgs"
  }

  measure: pct_orgs_fertility_benefit_offered {
    type: number
    label: "% Orgs with fertility offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_fertility_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_fertility_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with fertility benefit offered out of all Orgs"
  }

  measure: pct_orgs_mental_health_benefit_offered {
    type: number
    label: "% Orgs with mental health offered"
    group_label: "Benefits - Orgs"
    sql: ${count_orgs_mental_health_benefit_offered} / ${count_distinct_organizations};;
    drill_fields: [organization_id, count_mental_health_benefit_offered]
    value_format_name: percent_2
    description: "% of Orgs with mental health benefit offered out of all Orgs"
  }

  measure: sum_nonoptional_missing_contract_requirements {
    type: sum
    sql: ${total_non_optional_missing_files};;
    filters: {
      field: has_nonoptional_missing_contract_requirements
      value: "yes"
    }
    drill_fields: [employee_legal_name, employment_country, total_non_optional_missing_files, total_non_optional_requirements]
    group_label: "Contract Requirements"
  }

  measure: sum_nonoptional_contract_requirements {
    type: sum
    sql: ${total_non_optional_requirements};;
    drill_fields: [detail*]
    group_label: "Contract Requirements"
  }

  measure: sum_total_active_payslips {
    type: sum
    sql: ${total_active_payslips};;
    drill_fields: [detail*]
    group_label: "Payroll"
  }

  measure: sum_total_active_payslips_pending_approval {
    type: sum
    sql: ${total_active_payslips_pending_approval};;
    drill_fields: [detail*]
    group_label: "Payroll"
  }

  measure: sum_total_active_payslips_approved {
    type: sum
    sql: ${total_active_payslips_approved};;
    drill_fields: [detail*]
    group_label: "Payroll"
  }

  measure: total_invoices_after_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 1 THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
    group_label: "Payments and Invoices"
  }

  measure: total_invoices_before_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 0 THEN 1
            ELSE 0
         END;;
    drill_fields: [detail*]
    group_label: "Payments and Invoices"
  }

  measure: min_compensation_rate {
    type: min
    sql: ${compensation_rate} ;;
    group_label: "Salary"
  }

  measure: max_compensation_rate {
    type: max
    sql: ${compensation_rate} ;;
    group_label: "Salary"
  }

  measure: median_compensation_rate {
    type: median
    sql: ${compensation_rate} ;;
    group_label: "Salary"
  }

  measure: avg_health_allowance {
    type: average
    sql: ${health_allowance} ;;
    group_label: "Benefit"
  }

  measure: sum_management_fee_usd {
    type: sum
    precision: 2
    sql: ${management_fee_usd} ;;
    drill_fields: [detail*, management_fee_usd]
    value_format_name: usd
    group_label: "Fees and Revenue"
  }

  measure: sum_revenue_usd {
    type: sum
    precision: 2
    sql: ${management_fee_usd} * ${eor_management_commission} ;;
    description: "= Management fee USD * management commission"
    drill_fields: [detail*, management_fee_usd, eor_management_commission]
    group_label: "Fees and Revenue"
  }

  measure: count_distinct_employment_country {
    type: count_distinct
    group_label: "Counts"
    sql: ${employment_country};;

  }

  measure: count_contracts_redline_requests {
    # group_label: "Redline Requests"
    type: count
    filters: [has_redline_request: "True"]
    drill_fields: [detail*]
    description: "Number of contracts with redline requests"
    group_label: "Contract Counts"
  }

  measure: redlines_requested {
    group_label: "Redline Requests"
    type: sum
    drill_fields: [detail*]
    sql: ${redline_request_count} ;;
    description: "Number of redlines requested "
  }

  measure: quote_responded_time_p10 {
    type: percentile
    percentile: 10
    label: "p10 Quote Responded Minutes"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p25 {
    type: percentile
    percentile: 25
    label: "p25 Quote Responded Minutes"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_median {
    type: median
    label: "Median Quote Responded Minutes"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p75 {
    type: percentile
    percentile: 75
    label: "p75 Quote Responded Minutes"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_p90 {
    type: percentile
    percentile: 90
    label: "p90 Quote Responded Minutes"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: quote_responded_time_AVG {
    type: average
    label: "AVG Quote Responded Minutes"
    value_format_name: decimal_2
    group_label: "Quote Durations"
    sql: ${TABLE}.time_to_quote_responded_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_to_onboard_employee_median_days {
    type: median
    label: "Median Days to Onboard Employee"
    group_label: "Onboarding Durations"
    sql: ${TABLE}.time_to_onboard_employee_days ;;
  }

  measure: time_to_onboard_employee_median {
    type: median
    label: "Median Hours to Onboard Employee"
    group_label: "Onboarding Durations"
    sql: ${TABLE}.time_to_onboard_employee_hours ;;
  }

  measure: time_to_onboard_employee_average {
    type: average
    label: "AVG Hours to Onboard Employee"
    group_label: "Onboarding Durations"
    sql: ${TABLE}.time_to_onboard_employee_hours ;;
  }

  measure: time_to_onboard_employee_average_days {
    type: average
    label: "AVG Days to Onboard Employee"
    group_label: "Onboarding Durations"
    sql: ${TABLE}.time_to_onboard_employee_days ;;
  }

  measure: time_quote_responded_to_client_signs_msa_median {
    type: median
    label: "Median Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_avg {
    type: average
    label: "Avg Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p10 {
    type: percentile
    percentile: 10
    label: "p10 Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p25 {
    type: percentile
    percentile: 25
    label: "p25 Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p75 {
    type: percentile
    percentile: 75
    label: "p75 Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_responded_to_client_signs_msa_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hours Quote Response to Client Sign MSA"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_quote_responded_to_client_signs_msa_hours ;;
    drill_fields: [detail*]
  }

  measure: time_from_quote_request_to_quote_send_to_client_ {
    type: median
    description: "Median time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Median Minutes Quote Request to Sent to Client"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_from_quote_request_to_quote_send_to_client_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_from_quote_request_to_quote_send_to_client_avg {
    type: average
    description: "Average time (parameter selection) from the time a quote has been requested to it being sent back to the client"
    label: "Average Minutes Quote Request to Sent to Client"
    group_label: "Quote Durations"
    sql: ${TABLE}.time_from_quote_request_to_quote_send_to_client_minutes ;;
    drill_fields: [detail*]
  }

  measure: median_time_from_quote_request_to_sow_sign {
    type: median
    label: "Median Hours Quote Request to SOW Sign"
    description: "Median time in hours from quote request to SOW sign"
    group_label: "Quote Durations"
    sql: ${hours_dif_to_sign_sow} ;;
  }

  measure: average_time_from_quote_request_to_sow_sign {
    type: average
    description: "Average time in hours from quote request to SOW sign"
    group_label: "Contract Sign Durations"
    label: "Average Hours Quote Request to SOW Sign"
    sql: ${hours_dif_to_sign_sow} ;;
  }

  measure: time_from_employee_signup_to_ea_countersigned_median {
    type: median
    description: "Median time (parameter selection) from the time an employee signs up to when the EA is countersigned"
    label: "Median Time Employee Signup to EA Countersign"
    group_label: "Contract Sign Durations"
    sql: datediff({% parameter timeframe_picker %}, ${employee_signup_at_time}, ${ea_client_reviewed_at_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_from_employee_signup_to_ea_countersigned_average {
    type: average
    description: "Average time (parameter selection) from the time an employee signs up to when the EA is countersigned"
    label: "Average Time Employee Signup to EA Countersign"
    group_label: "Contract Sign Durations"
    sql: datediff({% parameter timeframe_picker %}, ${employee_signup_at_time}, ${ea_client_reviewed_at_time})   ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_median {
    type: median
    label: "Median Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_avg {
    type: average
    label: "Average Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p10 {
    type: percentile
    percentile: 10
    label: "p10 Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p25 {
    type: percentile
    percentile: 25
    label: "p25 Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p75 {
    type: percentile
    percentile: 75
    label: "p75 Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_client_signs_msa_to_deposit_paid_p90 {
    type: percentile
    percentile: 90
    label: "p90 Minutes Client MSA Sign to Deposit Paid"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_client_signs_msa_to_deposit_paid_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_median {
    type: median
    label: "Median Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_avg {
    type: average
    label: "Average Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p10 {
    type: percentile
    percentile: 10
    label: "p10 Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p25 {
    type: percentile
    percentile: 25
    label: "p25 Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p75 {
    type: percentile
    percentile: 75
    label: "p75 Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p90 {
    type: percentile
    percentile: 90
    label: "p90 Minutes Employee EA Sign to Deel EA Sign"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_employee_signs_ea_to_client_signs_ea_minutes ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_median_days {
    type: median
    label: "Median Days Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours/24  ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_median {
    type: median
    label: "Median Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_avg {
    type: average
    label: "Average Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10 Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25 Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75 Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hours Quote Requested to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_quote_requested_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_median {
    type: median
    label: "Median Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_avg {
    type: average
    label: "Average Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10 Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25 Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75 Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hours Deposit Paid to EA Signed by Both Parties"
    group_label: "Contract Sign Durations"
    sql: ${TABLE}.time_deposit_paid_to_ea_sign_by_both_parties_hours ;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_median {
    type: median
    label: "Median Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_avg {
    type: average
    label: "Average Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p10 {
    type: percentile
    percentile: 10
    label: "p10 Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p25 {
    type: percentile
    percentile: 25
    label: "p25 Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p75 {
    type: percentile
    percentile: 75
    label: "p75 Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: time_quote_requested_to_deposit_created_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hours Quote Requested to Deposit Created"
    group_label: "Quote Durations"
    sql: case when datediff(millisecond, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_at_time},${created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [detail*]
  }

  measure: count_distinct_employee_email {
    type: count_distinct
    sql: ${employee_email};;
    drill_fields: [
      contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      status,
      employee_legal_name,
      employee_address,
      contractor.birth_date,
      employee_email,
      organization.company_name
    ]
    group_label: "Counts"
  }

  measure: count_onboarded {
    type: count_distinct
    filters: {
      field: is_onboarding_solved
      value: "Yes"
    }
    group_label: "Contract Counts"
    sql: ${contract_id};;
    drill_fields: [
      contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      status,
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
    group_label: "Onboarding Counts and %"
  }

  measure: count_terminated {
    type: count_distinct
    filters: {
      field: is_termination_solved
      value: "Yes"
    }
    group_label: "Contract Counts"
    sql: ${contract_id};;
    drill_fields: [
      contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      status,
      employee_legal_name,
      employee_address,
      contractor.birth_date,
      employee_email,
      organization.company_name
    ]
  }

  measure: termination_rate {
    group_label: "Termination Counts and %"
    type: number
    value_format: "0.0%"
    sql: ${count_terminated}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: count_signed_by_client_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${client_sign_sow_at_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_additional_info_reviewed_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${additional_information_reviewed_at_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_signed_by_employee_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${employee_sign_ea_at_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_signed_by_deel_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${client_sign_sow_at_raw})
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_contract_started_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${actual_start_raw}) AND ${is_fully_countersigned} = true
          AND ${actual_start_date} <= CURRENT_DATE
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_contract_start_in_future_mtd {
    type: sum
    sql: CASE WHEN
          iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${actual_start_raw}) AND ${is_fully_countersigned} = true
          AND ${actual_start_date} > CURRENT_DATE
          THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_contract_ended_mtd {
    type: sum
    sql: CASE WHEN
        iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${contract_anticipated_or_realized_end_date_date}))
        AND ${is_fully_countersigned} = true
        AND ${contract_anticipated_or_realized_end_date_date} <= CURRENT_DATE
    THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }

  measure: count_contract_end_in_future_mtd {
    type: sum
    sql: CASE WHEN
        iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', to_date(${contract_anticipated_or_realized_end_date_date}))
        AND ${is_fully_countersigned} = true
        AND ${contract_anticipated_or_realized_end_date_date} > CURRENT_DATE
  THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label: "EX - Month to date"
  }


  measure: count_quotes_requested {
    type: sum
    sql: case when ${created_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "1) Count requested quotes"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_signed_by_client {
    type: sum
    sql: case when ${client_sign_sow_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "2) Count signed by client"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_employee_signed_up {
    type: sum
    sql: case when ${employee_signup_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "3) Count employee signed up"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_additional_info_reviewed {
    type: sum
    sql: case when ${additional_information_reviewed_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "4) Count additional info reviewed"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_signed_by_employee {
    type: sum
    sql: case when ${employee_sign_ea_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "5) Count signed by employee"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_signed_by_deel {
    type: sum
    sql: case when ${deel_countersign_ea_at_raw} is not null then 1 end;;
    drill_fields: [detail_funnel*]
    label: "6) Count signed by Deel"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_contract_started {
    type: sum
    sql: case when ${actual_start_raw} <= CURRENT_TIMESTAMP AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "7) Count contract started"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_contract_start_in_future {
    type: sum
    sql: case when ${actual_start_raw} > CURRENT_TIMESTAMP AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "8) Count contract starts in future"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_contract_ended {
    type: sum
    sql: case when ${contract_anticipated_or_realized_end_date_date} <= CURRENT_DATE AND ${is_fully_countersigned} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "9) Count contract ended"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_during_onboarding {
    type: sum
    sql: case
        when ${is_fully_countersigned} = false AND ${status} not in ('cancelled','completed','user_cancelled', 'in_progress', 'processing_payment','rejected') then 1
      end;;
    drill_fields: [detail_funnel*]
    label: "0) Count during onboarding"
    group_label:  "Funnel Stage Counts"
  }

  measure: count_contract_active {
    type: sum
    sql: case when ${is_active_now} = true then 1 end;;
    drill_fields: [detail_funnel*]
    label: "10) Count contract active"
    group_label:  "Funnel Stage Counts"
  }

  measure: avg_tenure {
    group_label: "Contract Features"
    type: average
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
  }

  measure: median_tenure {
    group_label: "Contract Features"
    type: median
    sql: ${months_duration_from_start_to_end_date_or_now} ;;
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

  measure: count_quotes_requested_mtd {
    type: sum
    sql: CASE WHEN
      iff({% parameter month_to_date %} = 'Current Day - MTD', date_part('day', CURRENT_TIMESTAMP), iff({% parameter month_to_date %} = 'End of the month', '31', {% parameter month_to_date %})) >= date_part('day', ${created_at_raw})
      THEN 1 END ;;
    drill_fields: [detail_funnel*]
    group_label:  "EX - Month to date"
  }


#}

}
