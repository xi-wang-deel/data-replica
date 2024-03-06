include: "/looker/views/dbt_eor/base/dim_eor_contracts.view.lkml"
view: +dim_eor_contracts {
  drill_fields: [detail*]


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description: This table contains details about obstacles that can happen during EOR employee onboarding process.;;

#}


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      eor_contract_id,
      contract.admin_dash_link,
      onboarding_onboarding_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.start_date,
      eor_contracts_base.actual_start_date,
      organization.organization_id,
      organization.company_name,
      organization.account_csm_segment,
      organization.csm_email,
      organization.account_owner,
      organization.account_owner_email,
      eor_employee_onboarding_flows.created_time,
      eor_employee_onboarding_flows.deel_countersigned_ea_timestamp_time,
      eor_employee_onboarding_flows.onboarding_duration_days,
      eor_employee_onboarding_flows.current_step,
      onboarding_has_no_obstacles,
      onboarding_has_amendment_pre_ea,
      onboarding_has_ea_client_review,
      onboarding_has_mobility_visa,
      onboarding_has_qes,
      has_redline_request,
      is_ea_wet_ink_signature_required,
      is_hourly
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: onboarding_duration_percentile_group_categorized {
    type: string
    sql: case
            when ${onboarding_duration_percentile_group} = 1 then '0-10'
            when ${onboarding_duration_percentile_group} = 2 then '10-20'
            when ${onboarding_duration_percentile_group} = 3 then '20-30'
            when ${onboarding_duration_percentile_group} = 4 then '30-40'
            when ${onboarding_duration_percentile_group} = 5 then '40-50'
            when ${onboarding_duration_percentile_group} = 6 then '50-60'
            when ${onboarding_duration_percentile_group} = 7 then '60-70'
            when ${onboarding_duration_percentile_group} = 8 then '70-80'
            when ${onboarding_duration_percentile_group} = 9 then '80-90'
            when ${onboarding_duration_percentile_group} = 10 then '90-100'
          end ;;
  }


#}

#################
#--- MEASURES ---#
#################

#{

  # Counts

  measure: count {
    type: count
    label: "Count all completed onboardings"
    group_label: "Counts"
    description: "Count completed onboardings"
  }

  measure: count_onboadings_with_no_obstacles {
    type: count
    label: "Count onboardings with no complexity"
    group_label: "Counts"
    filters: [onboarding_has_no_obstacles: "Yes"]
    description: "Count onboardings with no complexity"
  }

  measure: count_onboadings_with_wet_ink {
    type: count
    label: "Count onboardings with wet ink"
    group_label: "Counts"
    filters: [is_ea_wet_ink_signature_required: "Yes"]
    description: "Count onboardings with wet ink"
  }

  measure: count_onboadings_with_redline {
    type: count
    label: "Count onboardings with redline"
    group_label: "Counts"
    filters: [has_redline_request: "Yes"]
    description: "Count onboardings with redline"
  }

  measure: count_onboadings_with_pre_ea_amendment {
    type: count
    label: "Count onboardings with pre EA amendment"
    group_label: "Counts"
    filters: [onboarding_has_amendment_pre_ea: "Yes"]
    description: "Count onboardings with pre EA amendment"
  }

  measure: count_onboadings_with_visa {
    type: count
    label: "Count onboardings with visa"
    group_label: "Counts"
    filters: [onboarding_has_mobility_visa: "Yes"]
    description: "Count onboardings with visa"
  }

  measure: count_onboadings_with_qes {
    type: count
    label: "Count onboardings with QES"
    group_label: "Counts"
    filters: [onboarding_has_qes: "Yes"]
    description: "Count onboardings with QES"
  }

  measure: count_onboardings_with_hourly_eor {
    type: count
    label: "Count onboardings with hourly EOR"
    group_label: "Counts"
    filters: [is_hourly: "Yes"]
    description: "Count onboardings with hourly EOR"
  }

  measure: count_onboardings_with_ea_client_review {
    type: count
    label: "Count onboardings with EA client review"
    group_label: "Counts"
    filters: [onboarding_has_ea_client_review: "Yes"]
    description: "Count onboardings with EA client review"
  }

  # Percentages

  measure: pct_onboadings_with_no_obstacles {
    type: number
    label: "% onboardings with no complexity"
    sql: ${count_onboadings_with_no_obstacles} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with no complexity"
  }

  measure: pct_onboadings_with_wet_ink {
    type: number
    label: "% onboardings with wet ink"
    group_label: "% share"
    sql: ${count_onboadings_with_wet_ink} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with wet ink"
  }

  measure: pct_onboadings_with_redline {
    type: number
    label: "% onboardings with redline"
    group_label: "% share"
    sql: ${count_onboadings_with_redline} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with redline"
  }

  measure: pct_onboadings_with_pre_ea_amendment {
    type: number
    label: "% onboardings with pre EA amendment"
    group_label: "% share"
    sql: ${count_onboadings_with_pre_ea_amendment} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with pre EA amendment"
  }

  measure: pct_onboadings_with_visa {
    type: number
    label: "% onboardings with visa"
    group_label: "% share"
    sql: ${count_onboadings_with_visa} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with visa"
  }

  measure: pct_onboadings_with_qes {
    type: number
    label: "% onboardings with QES"
    group_label: "% share"
    sql: ${count_onboadings_with_qes} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with QES"
  }

  measure: pct_onboardings_with_hourly_eor {
    type: number
    label: "% onboardings with hourly EOR"
    group_label: "% share"
    sql: ${count_onboardings_with_hourly_eor} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with hourly EOR"
  }

  measure: pct_onboardings_with_ea_client_review {
    type: number
    label: "% onboardings with EA client review"
    group_label: "% share"
    sql: ${count_onboardings_with_ea_client_review} / ${count};;
    value_format_name: percent_1
    description: "Percentage share of onboardings with EA client review"
  }

  # Processing times

  measure: median_duration_days_onboarding_with_no_obstacles {
    type: number
    label: "Median duration - onboarding with no complexity [days]"
    group_label: "Processing times"
    sql: median(iff(${onboarding_has_no_obstacles} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with no complexity [days]."
  }

  measure: median_duration_days_onboarding_with_wet_ink {
    type: number
    label: "Median duration - onboarding with wet ink [days]"
    group_label: "Processing times"
    sql: median(iff(${is_ea_wet_ink_signature_required} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with wet ink [days]."
  }

  measure: median_duration_days_onboarding_with_redline {
    type: number
    label: "Median duration - onboarding with redline [days]"
    group_label: "Processing times"
    sql: median(iff(${has_redline_request} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with redline [days]."
  }

  measure: median_duration_days_onboarding_with_pre_ea_amendment {
    type: number
    label: "Median duration - onboarding with pre EA amendment [days]"
    group_label: "Processing times"
    sql: median(iff(${onboarding_has_amendment_pre_ea} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with pre EA amendment [days]."
  }

  measure: median_duration_days_onboarding_with_visa {
    type: number
    label: "Median duration - onboarding with visa [days]"
    group_label: "Processing times"
    sql: median(iff(${onboarding_has_mobility_visa} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with visa [days]."
  }

  measure: median_duration_days_onboarding_with_qes {
    type: number
    label: "Median duration - onboarding with QES [days]"
    group_label: "Processing times"
    sql: median(iff(${onboarding_has_qes} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with QES [days]."
  }

  measure: median_duration_days_onboarding_with_hourly_eor {
    type: number
    label: "Median duration - onboarding with hourly EOR [days]"
    group_label: "Processing times"
    sql: median(iff(${is_hourly} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with EOR hourly [days]."
  }

  measure: median_duration_days_onboarding_with_ea_client_review {
    type: number
    label: "Median duration - onboarding with EA client review [days]"
    group_label: "Processing times"
    sql: median(iff(${onboarding_has_ea_client_review} = 'Yes', ${onboarding_onboarding_duration_days}, null)) ;;
    drill_fields: [detail*]
    value_format_name: duration_days
    description: "Median duration of onboarding with EA client review [days]."
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
