view: fact_signup_and_onboarding_organizations {
  sql_table_name: "DBT_PRODUCT"."FACT_SIGNUP_AND_ONBOARDING_ORGANIZATIONS"
    ;;

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension_group: created_at {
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}."MINUTES_IN_ONBOARDING" ;;
  }

  dimension_group: signup_completed_datetime {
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
    sql: CAST(${TABLE}."SIGNUP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: onboarding_completed_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_paid_invoice_at {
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
    sql: CAST(${TABLE}."FIRST_PAID_INVOICE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: activated_30days_after_onboarding {
    type: string
    sql: ${TABLE}."ACTIVATED_30DAYS_AFTER_ONBOARDING" ;;
  }

  dimension: activated_60days_after_onboarding {
    type: string
    sql: ${TABLE}."ACTIVATED_60DAYS_AFTER_ONBOARDING" ;;
  }

  dimension: completed_signup_no_onboarding_started {
    type: yesno
    sql: ${TABLE}."COMPLETED_SIGNUP_NO_ONBOARDING_STARTED" ;;
  }



##### METRICS ######

##### GENERAL Metrics #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: []
  }


##### SIGNUP Metrics #####

## Base Metrics

  measure: count_signup_completions {
    label: "Count Signup completions"
    type: count_distinct
    sql:  case when ${signup_completed_datetime_date} is not null then ${organization_id} end ;;
  }

  measure: count_signup_completions_30day_after_creation {
    label: "Count Signup Completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_signup_completions_60day_after_creation {
    label: "Count Signup Completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) <= 86400 then ${organization_id} end ;;
  }


## Ratio Metrics

  measure: total_signedup__out_of_total_created {
    label: "Total Signed-up over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_30days_out_total_created {
    label: "Total Signed up in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_60days_out_total_created {
    label: "Total Signed up in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_60day_after_creation} / nullif(${total_organizations},0);;
  }


##### ONBOARDING METRICS #####


## Base Metrics

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null then ${organization_id} end ;;
  }

  measure: onboarded_in_30_days_avg_days {
    label: "Onboarded in 30 days - AVG Onboarding Days"
    type: average
    value_format: "0.0"
    sql:  (case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${minutes_in_onboarding} end)/1440 ;;
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: onboarded_in_30_days {
    label: "Onboarded in 30 days"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_30day_after_creation {
    label: "Count Onboarding completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_60day_after_creation {
    label: "Count Onboarding completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) <= 86400 then ${organization_id} end ;;
  }

  measure: count_completed_signup_not_started_onboarding{
    label: "Orgs which completed signup but not started the Onboarding"
    type: count_distinct
    sql: case when ${completed_signup_no_onboarding_started} = 'yes' then ${TABLE}."ORGANIZATION_ID" end ;;
  }


## Ratio Metrics

  measure: total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_out_of_total_signed_up {
    label: "Total Onboarded over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

  measure: onboarded_in_30_days_out_total_signed_up {
    label: "Onboarded in 30 days over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: Signup_completed_not_started_onboarding__out_of_total_signup_completions {
    label: "Orgs which completed signup but not started the Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_completed_signup_not_started_onboarding} / nullif(${count_signup_completions},0);;
  }

  measure: Onboarding_completed__out_of_total_signup_completions {
    label: "Completed Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

  measure: onboarded_in_30_days_out_total_signed_up_completions {
    label: "Onboarded in 30 days over Total Signedup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: total_onboarded_30days_out_total_created {
    label: "Total Onboarded in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_60days_out_total_created {
    label: "Total Onboarded in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_60day_after_creation} / nullif(${total_organizations},0);;
  }


##### ACTIVATION Metrics #####

## Base Metrics

  measure: count_activation_completions {
    label: "Count Activation Completions"
    type: count_distinct
    sql:  case when ${first_paid_invoice_at_date} is not null then ${organization_id} end ;;
  }

  measure: count_activated_30days_after_onboarding {
    label: "Count Activated in 30 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_30days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_60days_after_onboarding {
    label: "Count Activated in 60 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_60days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_30day_after_creation {
    label: "Count Activation completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_activated_60day_after_creation {
    label: "Count Activation completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) <= 86400 then ${organization_id} end ;;
  }


## Ratio Metrics

  measure: total_activated_out_of_total_created {
    label: "Total Activated over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${total_organizations},0);;
  }

  measure: total_activatedd__out_total_onboarded_completions {
    label: "Total Activated over Total Onboarded Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated_30days_out_total_created {
    label: "Total Activated in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_activated_60days_out_total_created {
    label: "Total Activated in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60day_after_creation} / nullif(${total_organizations},0);;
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



}
