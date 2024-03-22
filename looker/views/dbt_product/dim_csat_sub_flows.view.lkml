view: dim_csat_sub_flows {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_csat_sub_flows
    -- if prod -- analytics.dbt_product.dim_csat_sub_flows
    ;;

  dimension: onboarding_set_a_withdrawal_method_bad_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SET_A_WITHDRAWAL_METHOD_BAD_RATING" ;;
  }

  dimension: onboarding_sign_up_to_deel_bad_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SIGN_UP_TO_DEEL_BAD_RATING" ;;
  }

  dimension: onboarding_sign_your_contract_bad_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SIGN_YOUR_CONTRACT_BAD_RATING" ;;
  }

  dimension: onboarding_upload_compliance_documents_bad_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_UPLOAD_COMPLIANCE_DOCUMENTS_BAD_RATING" ;;
  }

  dimension: onboarding_verify_your_identity_bad_rating {
    type: number
    value_format_name: id
    sql: ${TABLE}."ONBOARDING_VERIFY_YOUR_IDENTITY_BAD_RATING" ;;
  }

  dimension: other_bad_rating {
    type: number
    sql: ${TABLE}."OTHER_BAD_RATING" ;;
  }

  dimension: onboarding_set_a_withdrawal_method_neutral_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SET_A_WITHDRAWAL_METHOD_NEUTRAL_RATING" ;;
  }

  dimension: onboarding_sign_up_to_deel_neutral_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SIGN_UP_TO_DEEL_NEUTRAL_RATING" ;;
  }

  dimension: onboarding_sign_your_contract_neutral_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_SIGN_YOUR_CONTRACT_NEUTRAL_RATING" ;;
  }

  dimension: onboarding_upload_compliance_documents_neutral_rating {
    type: number
    sql: ${TABLE}."ONBOARDING_UPLOAD_COMPLIANCE_DOCUMENTS_NEUTRAL_RATING" ;;
  }

  dimension: onboarding_verify_your_identity_neutral_rating {
    type: number
    value_format_name: id
    sql: ${TABLE}."ONBOARDING_VERIFY_YOUR_IDENTITY_NEUTRAL_RATING" ;;
  }

  dimension: other_neutral_rating {
    type: number
    sql: ${TABLE}."OTHER_NEUTRAL_RATING" ;;
  }

  dimension: product_review_id {
    type: number
    sql: ${TABLE}."PRODUCT_REVIEW_ID" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: Withdrawal_method_total_bad {
    type: sum
    sql: ${onboarding_set_a_withdrawal_method_bad_rating};;
  }

  measure: Withdrawal_method_total_neutral {
    type: sum
    sql: ${onboarding_set_a_withdrawal_method_neutral_rating};;
  }

  measure: Signup_to_Deel_total_bad {
    type: sum
    sql: ${onboarding_sign_up_to_deel_bad_rating};;
  }

  measure: Signup_to_Deel_total_neutral {
    type: sum
    sql: ${onboarding_sign_up_to_deel_neutral_rating};;
  }

  measure: Upload_compliance_documents_total_bad {
    type: sum
    sql: ${onboarding_upload_compliance_documents_bad_rating};;
  }

  measure: Upload_compliance_documents_total_neutral {
    type: sum
    sql: ${onboarding_upload_compliance_documents_neutral_rating};;
  }

  measure: Verify_your_identity_total_bad {
    type: sum
    sql: ${onboarding_verify_your_identity_bad_rating};;
  }

  measure: Verify_your_identity_total_neutral {
    type: sum
    sql: ${onboarding_verify_your_identity_neutral_rating};;
  }

  measure: Sign_your_contract_total_bad {
    type: sum
    sql: ${onboarding_sign_your_contract_bad_rating};;
  }

  measure: Sign_your_contract_total_neutral {
    type: sum
    sql: ${onboarding_sign_your_contract_neutral_rating};;
  }

  measure: Other_total_bad {
    type: sum
    sql: ${other_bad_rating};;
  }

  measure: Other_total_neutral {
    type: sum
    sql: ${other_neutral_rating};;
  }
}
