view: metrics_onboarding__product_org_daily {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.metrics_onboarding__product_org_daily
   -- if prod -- analytics.onboarding.metrics_onboarding__product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/22/25;;
## Updated date:01/22/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Primary key"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Unique key of the organization"
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Date for the record"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "PLT for these products"
  }

  dimension: onboarding_services_revenue_usd {
    type: string
    sql: ${TABLE}.onboarding_services_revenue_usd ;;
    description: "Revenue from all onboarding services accrued by the organization on the specified date"
  }

  dimension: mobility_revenue_usd {
    type: string
    sql: ${TABLE}.mobility_revenue_usd ;;
    description: "Revenue from mobility services accrued by the organization on the specified date"
  }

  dimension: background_checks_revenue_usd {
    type: string
    sql: ${TABLE}.background_checks_revenue_usd ;;
    description: "The revenue accrued for BGC services by the organization on the specified date."
  }

  dimension: count_background_checks {
    type: number
    sql: ${TABLE}.count_background_checks ;;
    description: "The number of BGC created by the organization on the specified date."
  }

  dimension: active_contracts_with_background_checks {
    type: number
    sql: ${TABLE}.active_contracts_with_background_checks ;;
    description: "The number of active contracts with background checks owned by the organization on the specified date."
  }

  dimension: pctg_active_contracts_with_background_checks {
    type: number
    sql: ${TABLE}.pctg_active_contracts_with_background_checks ;;
    description: "Pctg of total active contracts with BGC owned by the organization on the specified date"
  }

  dimension: count_registration_submissions {
    type: number
    sql: ${TABLE}.count_registration_submissions ;;
    description: "The number of registration submissions by the organization on the specified date."
  }

  dimension: count_sv_files {
    type: number
    sql: ${TABLE}.count_sv_files ;;
    description: "The number of Secure Vault Files created by the organization on the specified date."
  }

  dimension: count_client_sv_files {
    type: number
    sql: ${TABLE}.count_client_sv_files ;;
    description: "The number of Secure Vault Files created by the organization on the specified date."
  }

  dimension: count_worker_sv_files {
    type: number
    sql: ${TABLE}.count_worker_sv_files ;;
    description: "The number of Secure Vault Files created by the organization workers on the specified date."
  }

  dimension: count_custom_documents {
    type: number
    sql: ${TABLE}.count_custom_documents ;;
    description: "The number of custom documents created by the organization on the specified date."
  }

  dimension: count_termination_reasons {
    type: number
    sql: ${TABLE}.count_termination_reasons ;;
    description: "The number of termination reasons created by the organization on the specified date."
  }

  dimension: count_termination_letters {
    type: number
    sql: ${TABLE}.count_termination_letters ;;
    description: "The number of termination letters created by the organization on the specified date."
  }

  dimension: count_mobility_cases {
    type: number
    sql: ${TABLE}.count_mobility_cases ;;
    description: "The number of mobility cases created by the organization on the specified date."
  }

  dimension: count_mobility_sponsored_cases {
    type: number
    sql: ${TABLE}.count_mobility_sponsored_cases ;;
    description: "The number of sponsored mobility cases created by the organization on the specified date."
  }

  dimension: count_mobility_non_sponsored_cases {
    type: number
    sql: ${TABLE}.count_mobility_non_sponsored_cases ;;
    description: "The number of non sponsored mobility cases created by the organization on the specified date."
  }

  dimension: count_mobility_visa_cases {
    type: number
    sql: ${TABLE}.count_mobility_visa_cases ;;
    description: "The number of visa mobility cases created by the organization on the specified date."
  }

  dimension: count_mobility_non_visa_cases {
    type: number
    sql: ${TABLE}.count_mobility_non_visa_cases ;;
    description: "Total number of created Mobility Non Visa Cases (Documentation Cases) by organization up until the specified date"
  }

  dimension: count_mobility_completed_cases {
    type: number
    sql: ${TABLE}.count_mobility_completed_cases ;;
    description: "The number of sponsored mobility cases completed by the organization on the specified date."
  }

  dimension: count_mobility_completed_sponsored_cases {
    type: number
    sql: ${TABLE}.count_mobility_completed_sponsored_cases ;;
    description: "The number of sponsored mobility cases completed by the organization on the specified date."
  }

  dimension: count_mobility_completed_non_sponsored_cases {
    type: number
    sql: ${TABLE}.count_mobility_completed_non_sponsored_cases ;;
    description: "The number of non sponsored mobility cases completed by the organization on the specified date."
  }

  dimension: count_mobility_completed_visa_cases {
    type: number
    sql: ${TABLE}.count_mobility_completed_visa_cases ;;
    description: "The number of visa mobility cases completed by the organization on the specified date."
  }

  dimension: count_mobility_completed_non_visa_cases {
    type: number
    sql: ${TABLE}.count_mobility_completed_non_visa_cases ;;
    description: "The number of non visa (documentation) mobility cases completed by the organization on the specified date."
  }

  dimension: count_ndas {
    type: number
    sql: ${TABLE}.count_ndas ;;
    description: "The number of NDAs created by the organization on the specified date."
  }

  dimension: count_dpas {
    type: number
    sql: ${TABLE}.count_dpas ;;
    description: "The number of DPAs created by the organization on the specified date."
  }

  dimension: total_onboarding_services_revenue_usd {
    type: string
    sql: ${TABLE}.total_onboarding_services_revenue_usd ;;
    description: "Total revenue accrued for onboarding services by organization up until the specified date"
  }

  dimension: total_mobility_revenue_usd {
    type: string
    sql: ${TABLE}.total_mobility_revenue_usd ;;
    description: "Total revenue accrued for Mobility services by organization up until the specified date"
  }

  dimension: total_background_checks_revenue_usd {
    type: string
    sql: ${TABLE}.total_background_checks_revenue_usd ;;
    description: "Total revenue accrued for BGC services by organization up until the specified date"
  }

  dimension: total_background_checks {
    type: number
    sql: ${TABLE}.total_background_checks ;;
    description: "Total number of created BGC by organization up until the specified date"
  }

  dimension: total_registration_submissions {
    type: number
    sql: ${TABLE}.total_registration_submissions ;;
    description: "Total number of Registration Submissions by organization up until the specified date"
  }

  dimension: total_sv_files {
    type: number
    sql: ${TABLE}.total_sv_files ;;
    description: "Total number of created SV Files by organization up until the specified date"
  }

  dimension: total_client_sv_files {
    type: number
    sql: ${TABLE}.total_client_sv_files ;;
    description: "Total number of created SV Files by organization up until the specified date"
  }

  dimension: total_worker_sv_files {
    type: number
    sql: ${TABLE}.total_worker_sv_files ;;
    description: "Total number of created SV Files by organization workers up until the specified date"
  }

  dimension: total_custom_documents {
    type: number
    sql: ${TABLE}.total_custom_documents ;;
    description: "Total number of created Custom Documents by organization up until the specified date"
  }

  dimension: total_termination_reasons {
    type: number
    sql: ${TABLE}.total_termination_reasons ;;
    description: "Total number of created Termination Reasons by organization up until the specified date"
  }

  dimension: total_termination_letters {
    type: number
    sql: ${TABLE}.total_termination_letters ;;
    description: "Total number of created Termination Letters by organization up until the specified date"
  }

  dimension: total_mobility_cases {
    type: number
    sql: ${TABLE}.total_mobility_cases ;;
    description: "Total number of created Mobility Cases by organization up until the specified date"
  }

  dimension: total_mobility_sponsored_cases {
    type: number
    sql: ${TABLE}.total_mobility_sponsored_cases ;;
    description: "Total number of created Sponsored Mobility Cases by organization up until the specified date"
  }

  dimension: total_mobility_non_sponsored_cases {
    type: number
    sql: ${TABLE}.total_mobility_non_sponsored_cases ;;
    description: "Total number of created Non Sponsored Mobility Cases by organization up until the specified date"
  }

  dimension: total_mobility_visa_cases {
    type: number
    sql: ${TABLE}.total_mobility_visa_cases ;;
    description: "Total number of created Mobility Visa Cases by organization up until the specified date"
  }

  dimension: total_mobility_non_visa_cases {
    type: number
    sql: ${TABLE}.total_mobility_non_visa_cases ;;
    description: ""
  }

  dimension: total_mobility_completed_cases {
    type: number
    sql: ${TABLE}.total_mobility_completed_cases ;;
    description: "Total number of completed Mobility Cases by organization up until the specified date"
  }

  dimension: total_mobility_completed_sponsored_cases {
    type: number
    sql: ${TABLE}.total_mobility_completed_sponsored_cases ;;
    description: "Total number of completed Mobility Sponsored Cases by organization up until the specified date"
  }

  dimension: total_mobility_completed_non_sponsored_cases {
    type: number
    sql: ${TABLE}.total_mobility_completed_non_sponsored_cases ;;
    description: "Total number of completed Mobility Non Sponsored Cases by organization up until the specified date"
  }

  dimension: total_mobility_completed_visa_cases {
    type: number
    sql: ${TABLE}.total_mobility_completed_visa_cases ;;
    description: "Total number of completed Mobility Visa Cases by organization up until the specified date"
  }

  dimension: total_mobility_completed_non_visa_cases {
    type: number
    sql: ${TABLE}.total_mobility_completed_non_visa_cases ;;
    description: "Total number of completed Mobility Non Visa Cases (Documentation Cases) by organization up until the specified date"
  }

  dimension: total_ndas {
    type: number
    sql: ${TABLE}.total_ndas ;;
    description: "Total number of created NDAs by organization up until the specified date"
  }

  dimension: total_dpas {
    type: number
    sql: ${TABLE}.total_dpas ;;
    description: "Total number of created DPAs by organization up until the specified date"
  }

  dimension: is_background_checks_adopted {
    type: yesno
    sql: ${TABLE}.is_background_checks_adopted ;;
    description: "Boolean for the organization adoption of BGC, if at least one of the last 3 created contracts has a BGC"
  }

  dimension: is_background_checks_client {
    type: yesno
    sql: ${TABLE}.is_background_checks_client ;;
    description: "Boolean for the organization use of BGC at any point"
  }

  dimension: is_registration_adopted {
    type: yesno
    sql: ${TABLE}.is_registration_adopted ;;
    description: "Boolean for the organization adoption of Registration"
  }

  dimension: is_sv_files_adopted {
    type: yesno
    sql: ${TABLE}.is_sv_files_adopted ;;
    description: "Boolean for the organization adoption of SV Files"
  }

  dimension: is_client_sv_files_adopted {
    type: yesno
    sql: ${TABLE}.is_client_sv_files_adopted ;;
    description: "Boolean for the organization adoption of SV Files"
  }

  dimension: is_worker_sv_files_adopted {
    type: yesno
    sql: ${TABLE}.is_worker_sv_files_adopted ;;
    description: "Boolean for the organization workers adoption of SV Files"
  }

  dimension: is_custom_documents_adopted {
    type: yesno
    sql: ${TABLE}.is_custom_documents_adopted ;;
    description: "Boolean for the organization adoption of custom documents"
  }

  dimension: is_termination_reasons_adopted {
    type: yesno
    sql: ${TABLE}.is_termination_reasons_adopted ;;
    description: "Boolean for the organization adoption of Termination Reasons"
  }

  dimension: is_termination_letters_adopted {
    type: yesno
    sql: ${TABLE}.is_termination_letters_adopted ;;
    description: "Boolean for the organization adoption of Termination Letters"
  }

  dimension: is_mobility_adopted {
    type: yesno
    sql: ${TABLE}.is_mobility_adopted ;;
    description: "Boolean for the organization adoption of Mobility"
  }

  dimension: is_nda_adopted {
    type: yesno
    sql: ${TABLE}.is_nda_adopted ;;
    description: "Boolean for the organization adoption of NDAs"
  }

  dimension: is_dpa_adopted {
    type: yesno
    sql: ${TABLE}.is_dpa_adopted ;;
    description: "Boolean for the organization adoption of DPAs"
  }

#}

}
