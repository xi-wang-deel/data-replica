view: client_onboarding_and_feature_usage_funnel {
  sql_table_name: "DBT_SUCCESS"."CLIENT_ONBOARDING_AND_FEATURE_USAGE_FUNNEL"
    ;;

  dimension_group: profile_create_date {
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
    sql: ${TABLE}."PROFILE_CREATE_DATE" ;;
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}."DEEL_REGION" ;;
  }

  dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: csm_username {
    type: string
    sql: ${TABLE}."CSM_USERNAME" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: total_profile {
    type: count_distinct
    sql: ${TABLE}."PROFILE_ID" ;;
    drill_fields: []
  }

  measure: user_registered {
    type: count_distinct
    sql: case when ${TABLE}."TIME_USER_REGISTERED" is not null
                   or ${TABLE}."TIME_TEAM_CREATED" is not null
                   or ${TABLE}."TIME_USER_VERIFIED" is not null
                   or ${TABLE}."TIME_LEGAL_ENTITY_CREATED" is not null
                   or ${TABLE}."TIME_PROFILE_CREATED" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: team_created {
    type: count_distinct
    sql: case when ${TABLE}."TIME_TEAM_CREATED" is not null
                   or ${TABLE}."TIME_USER_VERIFIED" is not null
                   or ${TABLE}."TIME_LEGAL_ENTITY_CREATED" is not null
                   or ${TABLE}."TIME_PROFILE_CREATED" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: user_verified {
    type: count_distinct
    sql: case when ${TABLE}."TIME_USER_VERIFIED" is not null
                   or ${TABLE}."TIME_LEGAL_ENTITY_CREATED" is not null
                   or ${TABLE}."TIME_PROFILE_CREATED" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: legal_entity_created {
    type: count_distinct
    sql: case when ${TABLE}."TIME_LEGAL_ENTITY_CREATED" is not null
                   or ${TABLE}."TIME_PROFILE_CREATED" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: profile_created {
    type: count_distinct
    sql: case when ${TABLE}."TIME_PROFILE_CREATED" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: requested_quote_eor {
    type: count_distinct
    sql: case when ${TABLE}."TIME_REQUESTED_EOR_QUOTE" is not null
                   or ${TABLE}."TIME_SIGNED_SOW_EOR" is not null
                   or ${TABLE}."TIME_PAID_DEPOSIT_EOR" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: signed_sow_eor {
    type: count_distinct
    sql: case when ${TABLE}."TIME_SIGNED_SOW_EOR" is not null
                   or ${TABLE}."TIME_PAID_DEPOSIT_EOR" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    html:
        <ul>
          <li> Average hour diff: {{ avg_requested_quote_to_sow_diff }} </li>
          <li> Average hour diff of 90% of clients: {{ avg_requested_quote_to_sow_diff_p90 }} </li>
        </ul> ;;
    drill_fields: []
  }

  measure: avg_requested_quote_to_sow_diff {
    type: average
    sql: ${TABLE}."REQUESTED_QUOTE_TO_SOW_DIFF" ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: avg_requested_quote_to_sow_diff_p90 {
    type: average
    sql: case when ${TABLE}."REQUESTED_QUOTE_TO_SOW_DIFF" < ${TABLE}."REQUESTED_QUOTE_TO_SOW_DIFF_P90" then ${TABLE}."REQUESTED_QUOTE_TO_SOW_DIFF" end ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: paid_deposit_eor {
    type: count_distinct
    sql: case when ${TABLE}."TIME_PAID_DEPOSIT_EOR" is not null then ${TABLE}."PROFILE_ID" end ;;
    html:
        <ul>
          <li> Average hour diff: {{ avg_sow_to_paid_deposit_diff }} </li>
          <li> Average hour diff of 90% of clients: {{ avg_sow_to_paid_deposit_diff_p90 }} </li>
        </ul> ;;
    drill_fields: []
  }

  measure: avg_sow_to_paid_deposit_diff {
    type: average
    sql: ${TABLE}."SOW_TO_PAID_DEPOSIT_DIFF" ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: avg_sow_to_paid_deposit_diff_p90 {
    type: average
    sql: case when ${TABLE}."SOW_TO_PAID_DEPOSIT_DIFF" < ${TABLE}."SOW_TO_PAID_DEPOSIT_DIFF_P90" then ${TABLE}."SOW_TO_PAID_DEPOSIT_DIFF" end ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: created_contract_ic {
    type: count_distinct
    sql: case when ${TABLE}."TIME_CREATED_CONTRACT_IC" is not null
                   or ${TABLE}."TIME_ADDED_PAYMENT_METHOD_IC" is not null
                   or ${TABLE}."TIME_PAID_INVOICE_IC" is not null
                   or ${TABLE}."TIME_USED_MASS_PAY_IC" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    drill_fields: []
  }

  measure: added_payment_method_ic {
    type: count_distinct
    sql: case when ${TABLE}."TIME_ADDED_PAYMENT_METHOD_IC" is not null
                   or ${TABLE}."TIME_PAID_INVOICE_IC" is not null
                   or ${TABLE}."TIME_USED_MASS_PAY_IC" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    html:
        <ul>
          <li> Average hour diff: {{ avg_contract_to_payment_method_diff }} </li>
          <li> Average hour diff of 90% of clients: {{ avg_contract_to_payment_method_diff_p90 }} </li>
        </ul> ;;
    drill_fields: []
  }

  measure: avg_contract_to_payment_method_diff {
    type: average
    sql: ${TABLE}."CONTRACT_TO_PAYMENT_METHOD_DIFF" ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: avg_contract_to_payment_method_diff_p90 {
    type: average
    sql: case when ${TABLE}."CONTRACT_TO_PAYMENT_METHOD_DIFF" < ${TABLE}."CONTRACT_TO_PAYMENT_METHOD_DIFF_P90" then ${TABLE}."CONTRACT_TO_PAYMENT_METHOD_DIFF" end ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: paid_invoice_ic {
    type: count_distinct
    sql: case when ${TABLE}."TIME_PAID_INVOICE_IC" is not null
                   or ${TABLE}."TIME_USED_MASS_PAY_IC" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    html:
        <ul>
          <li> Average hour diff: {{ avg_payment_method_to_invoice_diff }} </li>
          <li> Average hour diff of 90% of clients: {{ avg_payment_method_to_invoice_diff_p90 }} </li>
        </ul> ;;
    drill_fields: []
  }

  measure: avg_payment_method_to_invoice_diff {
    type: average
    sql: ${TABLE}."PAYMENT_METHOD_TO_INVOICE_DIFF" ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: avg_payment_method_to_invoice_diff_p90 {
    type: average
    sql: case when ${TABLE}."PAYMENT_METHOD_TO_INVOICE_DIFF" < ${TABLE}."PAYMENT_METHOD_TO_INVOICE_DIFF_P90" then ${TABLE}."PAYMENT_METHOD_TO_INVOICE_DIFF" end ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: used_mass_pay_ic {
    type: count_distinct
    sql: case when ${TABLE}."TIME_USED_MASS_PAY_IC" is not null
                   then ${TABLE}."PROFILE_ID" end ;;
    html:
        <ul>
          <li> Average hour diff: {{ avg_invoice_to_mass_pay_diff }} </li>
          <li> Average hour diff of 90% of clients: {{ avg_invoice_to_mass_pay_diff_p90 }} </li>
        </ul> ;;
    drill_fields: []
  }

  measure: avg_invoice_to_mass_pay_diff {
    type: average
    sql: ${TABLE}."INVOICE_TO_MASS_PAY_DIFF" ;;
    value_format: "0.##"
    drill_fields: []
  }

  measure: avg_invoice_to_mass_pay_diff_p90 {
    type: average
    sql: case when ${TABLE}."INVOICE_TO_MASS_PAY_DIFF" < ${TABLE}."INVOICE_TO_MASS_PAY_DIFF_P90" then ${TABLE}."INVOICE_TO_MASS_PAY_DIFF" end ;;
    value_format: "0.##"
    drill_fields: []
  }
}
