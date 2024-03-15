include: "/looker/views/dbt_product/base/signup_and_onboarding.view.lkml"
view: +signup_and_onboarding {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
             profile_type,
             onboarding_completed_datetime_raw,
             is_signup_completed,
             is_onboarding_completed,
             is_activation_completed
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{
#COUNTERSIGN DIMENSIONS
  dimension: months_since_signup_created_till_contractor_signed {
    group_label: "Cohort Dimensions"
    type: number
    sql: iff(datediff(month, ${created_at_date},${first_contract_contractor_signed_at_date})<0,0,datediff(month, ${created_at_date},${first_contract_contractor_signed_at_date}));;
  }

  dimension: time_passed_since_signup_created_till_contractor_signed {
    type: string
    sql:
      case
        when minutes_from_sign_up_start_to_contractor_signed < 0 then '<0'
        when minutes_from_sign_up_start_to_contractor_signed >= 0 and minutes_from_sign_up_start_to_contractor_signed <= 60 then '0-1h'
        when minutes_from_sign_up_start_to_contractor_signed > 60 and minutes_from_sign_up_start_to_contractor_signed <= 1440 then '1h-1d'
        when minutes_from_sign_up_start_to_contractor_signed > 1440 and minutes_from_sign_up_start_to_contractor_signed <= 2880 then '1d-2d'
        when minutes_from_sign_up_start_to_contractor_signed > 2880 and minutes_from_sign_up_start_to_contractor_signed <= 4320 then '2d-3d'
        when minutes_from_sign_up_start_to_contractor_signed > 4320 and minutes_from_sign_up_start_to_contractor_signed <= 5760 then '3d-4d'
        when minutes_from_sign_up_start_to_contractor_signed > 5760 and minutes_from_sign_up_start_to_contractor_signed <= 7200 then '4d-5d'
        when minutes_from_sign_up_start_to_contractor_signed > 7200 and minutes_from_sign_up_start_to_contractor_signed <= 8640 then '5d-6d'
        when minutes_from_sign_up_start_to_contractor_signed > 8640 and minutes_from_sign_up_start_to_contractor_signed <= 10080 then '6d-7d'
        when minutes_from_sign_up_start_to_contractor_signed > 10080 and minutes_from_sign_up_start_to_contractor_signed <= 20160 then '7d-14d'
        when minutes_from_sign_up_start_to_contractor_signed > 20160 and minutes_from_sign_up_start_to_contractor_signed <= 43200 then '14d-30d'
        when minutes_from_sign_up_start_to_contractor_signed > 43200 and minutes_from_sign_up_start_to_contractor_signed <= 86400 then '30d-60d'
        when minutes_from_sign_up_start_to_contractor_signed > 86400 and minutes_from_sign_up_start_to_contractor_signed <= 129600 then '60d-90d'
        else '>90d'
      end;;
  }

  dimension: time_passed_since_signup_created_till_contractor_signed_ordering {
    type: number
    sql:
      case
        when ${time_passed_since_signup_created_till_contractor_signed} = '<0' then 1
        when ${time_passed_since_signup_created_till_contractor_signed} = '0-1h' then 2
        when ${time_passed_since_signup_created_till_contractor_signed} = '1h-1d' then 3
        when ${time_passed_since_signup_created_till_contractor_signed} = '1d-2d' then 4
        when ${time_passed_since_signup_created_till_contractor_signed} = '2d-3d' then 5
        when ${time_passed_since_signup_created_till_contractor_signed} = '3d-4d' then 6
        when ${time_passed_since_signup_created_till_contractor_signed} = '4d-5d' then 7
        when ${time_passed_since_signup_created_till_contractor_signed} = '5d-6d' then 8
        when ${time_passed_since_signup_created_till_contractor_signed} = '6d-7d' then 9
        when ${time_passed_since_signup_created_till_contractor_signed} = '7d-14d' then 10
        when ${time_passed_since_signup_created_till_contractor_signed} = '14d-30d' then 11
        when ${time_passed_since_signup_created_till_contractor_signed} = '30d-60d' then 12
        when ${time_passed_since_signup_created_till_contractor_signed} = '60d-90d' then 13
        when ${time_passed_since_signup_created_till_contractor_signed} = '>90d' then 14
      end;;
  }

#ACTIVATION DIMENSIONS
  dimension: months_since_signup_created_till_first_payment {
    group_label: "Cohort Dimensions"
    type: number
    sql: iff(datediff(month, ${created_at_date},${first_invoice_paid_at_date})<0,0,datediff(month, ${created_at_date},${first_invoice_paid_at_date}));;
  }

  dimension: time_passed_since_signup_created_till_first_payment {
    type: string
    sql:
      case
        when minutes_from_sign_up_start_to_first_invoice < 0 then '<0'
        when minutes_from_sign_up_start_to_first_invoice >= 0 and minutes_from_sign_up_start_to_first_invoice <= 60 then '0-1h'
        when minutes_from_sign_up_start_to_first_invoice > 60 and minutes_from_sign_up_start_to_first_invoice <= 1440 then '1h-1d'
        when minutes_from_sign_up_start_to_first_invoice > 1440 and minutes_from_sign_up_start_to_first_invoice <= 2880 then '1d-2d'
        when minutes_from_sign_up_start_to_first_invoice > 2880 and minutes_from_sign_up_start_to_first_invoice <= 4320 then '2d-3d'
        when minutes_from_sign_up_start_to_first_invoice > 4320 and minutes_from_sign_up_start_to_first_invoice <= 5760 then '3d-4d'
        when minutes_from_sign_up_start_to_first_invoice > 5760 and minutes_from_sign_up_start_to_first_invoice <= 7200 then '4d-5d'
        when minutes_from_sign_up_start_to_first_invoice > 7200 and minutes_from_sign_up_start_to_first_invoice <= 8640 then '5d-6d'
        when minutes_from_sign_up_start_to_first_invoice > 8640 and minutes_from_sign_up_start_to_first_invoice <= 10080 then '6d-7d'
        when minutes_from_sign_up_start_to_first_invoice > 10080 and minutes_from_sign_up_start_to_first_invoice <= 20160 then '7d-14d'
        when minutes_from_sign_up_start_to_first_invoice > 20160 and minutes_from_sign_up_start_to_first_invoice <= 43200 then '14d-30d'
        when minutes_from_sign_up_start_to_first_invoice > 43200 and minutes_from_sign_up_start_to_first_invoice <= 86400 then '30d-60d'
        when minutes_from_sign_up_start_to_first_invoice > 86400 and minutes_from_sign_up_start_to_first_invoice <= 129600 then '60d-90d'
        else '>90d'
      end;;
  }

  dimension: time_passed_since_signup_created_till_first_payment_ordering {
    type: number
    sql:
      case
        when ${time_passed_since_signup_created_till_first_payment} = '<0' then 1
        when ${time_passed_since_signup_created_till_first_payment} = '0-1h' then 2
        when ${time_passed_since_signup_created_till_first_payment} = '1h-1d' then 3
        when ${time_passed_since_signup_created_till_first_payment} = '1d-2d' then 4
        when ${time_passed_since_signup_created_till_first_payment} = '2d-3d' then 5
        when ${time_passed_since_signup_created_till_first_payment} = '3d-4d' then 6
        when ${time_passed_since_signup_created_till_first_payment} = '4d-5d' then 7
        when ${time_passed_since_signup_created_till_first_payment} = '5d-6d' then 8
        when ${time_passed_since_signup_created_till_first_payment} = '6d-7d' then 9
        when ${time_passed_since_signup_created_till_first_payment} = '7d-14d' then 10
        when ${time_passed_since_signup_created_till_first_payment} = '14d-30d' then 11
        when ${time_passed_since_signup_created_till_first_payment} = '30d-60d' then 12
        when ${time_passed_since_signup_created_till_first_payment} = '60d-90d' then 13
        when ${time_passed_since_signup_created_till_first_payment} = '>90d' then 14
      end;;
  }

  dimension: profile_country {
    type: string
    description: "If tax_residence country is available then tax_residence country, if not, then country field from dim_profile table"
    sql: case when ${profiles.tax_residence_country} is not null then ${profiles.tax_residence_country} else ${profiles.country} end;;
  }

  dimension: minutes_in_onboarding {
    type: number
    description: "minutes spent in signup plus minutes in onboarding funnels"
    sql: ${onboarding_minutes_start_to_finish} + ${signup_minutes_start_to_finish};;
  }

######## MEASURES #########

  measure: count {
    type: count
  }

  measure: total_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: []
  }

  measure: profiles_signups_completed {
    type: count_distinct
    sql:
      case
        when ${is_signup_completed} = true
          then ${profile_id} end;;
    drill_fields: []
  }

  measure: profiles_activated {
    type: count_distinct
    sql:
      case
      when ${is_activation_completed} = true
        then ${profile_id} end;;
    drill_fields: []
  }

  measure: profiles_contractor_countersigned {
    type: count_distinct
    sql:
      case
      when ${first_contract_contractor_signed_at_date} IS NOT NULL
        then ${profile_id} end;;
    drill_fields: []
  }

  measure: profiles_first_payment_received {
    type: count_distinct
    sql:
      case
      when ${first_invoice_paid_at_date} IS NOT NULL
        then ${profile_id} end;;
    drill_fields: []
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: signup_rate {
    type: number
    description: "Percent of users who completed signup out of those who started the signup process"
    value_format_name: percent_2
    sql: ${profiles_signups_completed}/NULLIF(${total_profiles},0) ;;
  }

  measure: activation_rate {
    type: number
    description: "Percent of users who paid/got paid out of those who completed a signup process"
    value_format_name: percent_2
    sql: ${profiles_activated}/NULLIF(${profiles_signups_completed},0) ;;
  }

  measure: signup_and_activation_rate {
    type: number
    description: "Percent of users who paid/got paid out of those who started a signup process"
    value_format_name: percent_2
    sql: ${profiles_activated}/NULLIF(${total_profiles},0) ;;
  }

  measure: signup_contractor_countersigned_distribution {
    type: number
    description: "Percent of users who have a contract which was countersigned in the first 7 days devided by total countersigned users"
    #value_format_name: percent_2
    sql:
              iff(${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '<0'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '0-1h'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '1h-1d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '1d-2d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '2d-3d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '3d-4d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '4d-5d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '5d-6d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_contractor_signed} = '6d-7d'
              , ${signup_and_onboarding.profiles_contractor_countersigned},null)
           ;;
  }

  measure: signup_first_received_payment_distribution {
    type: number
    description: "Percent of users who received their first payment in the first 30 days devided by total countersigned users"
    #value_format_name: percent_2
    sql:
              iff(${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '<0'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '0-1h'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '1h-1d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '1d-2d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '2d-3d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '3d-4d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '4d-5d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '5d-6d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '6d-7d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '7d-14d'
              OR ${signup_and_onboarding.time_passed_since_signup_created_till_first_payment} = '14d-30d'
              , ${signup_and_onboarding.profiles_first_payment_received},null)
           ;;
  }

  measure: activated_profiles_without_tickets_30_days {
    type: sum
    description: "Percent of users who got activated and had a ticket in the first 30 days after the signup process has started"
    sql: case when zd_ticket_in_30day_activation = 'no' and minutes_from_sign_up_start_to_first_invoice <=43200 then 1 else 0 end ;;
  }

  measure: activated_profiles_30_days {
    type: sum
    description: "Percent of users who got activated in the first 30 days after the signup process has started"
    sql: case when minutes_from_sign_up_start_to_first_invoice <=43200 then 1 else 0 end ;;
  }

  measure: count_onboarding_csat {
    label: "Count Onboarding CSATs"
    type: count_distinct
    sql:  ${onboarding_csat_review_id} ;;
  }

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null then ${profile_id} end ;;
  }

  measure: count_platform_completions {
    label: "Count Platform completions"
    type: count_distinct
    sql:  case when ${csat_ratings.product} in ('organization management','organization settings','team management','organization teams') then ${profile_id} end ;;
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.0"
    sql:  ${minutes_in_onboarding}/1440 ;;
  }

  measure: onboarded_in_30_days {
    label: "Onboarded in 30 days"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${profile_id} end ;;
  }

  measure: onboarded_in_30_days_avg_days {
    label: "Onboarded in 30 days - AVG Onboarding Days"
    type: average
    value_format: "0.0"
    sql:  (case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${minutes_in_onboarding} end)/1440 ;;
  }

  measure: onboarded_in_30_days_out_total_signed_up {
    label: "Onboarded in 30 days over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  div0(${onboarded_in_30_days}, ${profiles_signups_completed});;
  }

  measure: total_onboarded_out_of_total_signed_up {
    label: "Total Onboarded over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  div0(${count_onboarding_completions} , ${profiles_signups_completed});;
  }

  measure: received_payment_without_compliance_documents {
    label: "Received payment without compliance documents"
    type: count_distinct
    sql:  case when ${first_invoice_paid_at_raw} is not null and ((${compliance_docs_raw} is null) or (datediff(second,${first_invoice_paid_at_raw},${compliance_docs_raw})>0)) then ${profile_id} end;;
  }

  measure: completed_compliance_documents_after_payment {
    label: "Completed compliance documents after received payment"
    type: count_distinct
    sql:  case when ${first_invoice_paid_at_raw} is not null and datediff(second,${first_invoice_paid_at_raw},${compliance_docs_raw})>0 then ${profile_id} end;;
  }

  measure: received_payment_without_compliance_documents_ratio {
    label: "Received payment without compliance documents on Total profiles ratio"
    type: number
    value_format: "0.0%"
    sql:  ${received_payment_without_compliance_documents} / nullif(${total_profiles},0);;
  }

  measure: completed_compliance_documents_after_payment_ratio {
    label: "Completed compliance documents after received payment on Total profiles ratio"
    type: number
    value_format: "0.0%"
    sql:  ${completed_compliance_documents_after_payment} / nullif(${total_profiles},0);;
  }

  measure: count_activated_30days_after_onboarding {
    label: "Count Activated in 30 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_30days_after_onboarding} = 'yes' then ${profile_id} end ;;
  }

  measure: count_activated_60days_after_onboarding {
    label: "Count Activated in 60 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_60days_after_onboarding} = 'yes' then ${profile_id} end ;;
  }

  measure: total_activated_30days__out_of_total_onboarded {
    label: "Total Activated in 30 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated_60days__out_of_total_onboarded {
    label: "Total Activated in 60 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated__out_of_total_onboarded {
    label: "Total Activated over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${profiles_activated} / nullif(${count_onboarding_completions},0);;
  }

  measure: count_completed_signup_not_started_onboarding{
    label: "Profiles which completed signup but not started the Onboarding"
    type: count_distinct
    sql: case when ${completed_signup_no_onboarding_started} = 'yes' then ${profile_id} end ;;
  }

  measure: Signup_completed_not_started_onboarding__out_of_total_signup_completions {
    label: "Profiles which completed signup but not started the Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_completed_signup_not_started_onboarding} / nullif(${profiles_signups_completed},0);;
  }

}
