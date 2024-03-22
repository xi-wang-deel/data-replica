view: deel_premium {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.deel_premium
    -- if prod -- analytics.dbt_product.deel_premium
    ;;

  dimension: assessment {
    type: string
    sql: ${TABLE}."ASSESSMENT" ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension_group: contract_created {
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
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
  }

  dimension: contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: guaran_contract_id {
    type: number
    sql: ${TABLE}."GUARAN_CONTRACT_ID" ;;
  }
  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }
  dimension: questionnaire_status {
    type: string
    sql: ${TABLE}."QUESTIONNAIRE_STATUS" ;;
  }
  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }

  dimension: question_one_answer {
    type: string
    sql: ${TABLE}."QUESTION_ONE_ANSWER" ;;
  }
  measure: question_1 {
    type: sum
    sql: case when ${TABLE}."QUESTION_ONE_ANSWER" = 'Yes' then 1 else 0 end ;;
  }
  dimension: question_two_answer {
    type: string
    sql: ${TABLE}."QUESTION_TO_ANSWER" ;;
  }
  measure: question_2 {
    type: string
    sql: case when ${TABLE}."QUESTION_TO_ANSWER" = 'None of the above' then 1 else 0 end;;
  }

  dimension: question_three_answer {
    type: string
    sql:${TABLE}."QUESTION_THREE_ANSWER" ;;
  }

  dimension: question_3 {
    type: string
    sql: case when ${TABLE}."QUESTION_THREE_ANSWER" = 'Yes' then '1'
              when ${TABLE}."QUESTION_THREE_ANSWER" = 'No' then '2'
              when ${TABLE}."QUESTION_THREE_ANSWER" is null then '3' end;;
  }

  dimension: question_four_answer {
    type: string
    sql: ${TABLE}."QUESTION_FOUR_ANSWER" ;;
  }
  dimension: question_five_answer {
    type: string
    sql: ${TABLE}."QUESTION_FIVE_ANSWER" ;;
  }

  dimension: question_six_answer {
    type: string
    sql: ${TABLE}."QUESTION_SIX_ANSWER" ;;
  }

  dimension: question_seven_answer {
    type: string
    sql: ${TABLE}."QUESTION_SEVEN_ANSWER" ;;
  }

  dimension: question_eight_answer {
    type: string
    sql: ${TABLE}."QUESTION_EIGHT_ANSWER" ;;
  }

  dimension: question_nine_answer {
    type: string
    sql: ${TABLE}."QUESTION_NINE_ANSWER" ;;
  }

  dimension: question_ten_answer {
    type: string
    sql: ${TABLE}."QUESTION_TEN_ANSWER" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: org_country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."ORG_COUNTRY" ;;
  }

  dimension: down_or_upgrade {
    type: string
    sql: ${TABLE}."DOWN_OR_UPGRADE" ;;
  }

  dimension: eligible {
    type: yesno
    sql: ${TABLE}."ELIGIBLE" ;;
  }

  dimension: plan {
    type: string
    sql: ${TABLE}."PLAN" ;;
  }

  dimension: plan_notice_period {
    type: string
    sql: ${TABLE}."PLAN_NOTICE_PERIOD" ;;
  }


  dimension_group: guaran_created {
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
    sql: CAST(${TABLE}."GUARAN_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

# Custom Measures for Deel Premium Dashboard Metrics

  measure: count_overall_contracts {
    type: count_distinct
    sql: ${contract_id};;
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_active_contracts {
    type: count_distinct
    sql:
        CASE WHEN ${status} IN ('in_progress', 'processing_payment')
        THEN ${contract_id}
        END;;
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_eligible_contracts {
    type: count_distinct
    sql:
       CASE WHEN ${eligible} = 'TRUE'
       THEN ${contract_id}
       END ;;
    drill_fields: [assessment, admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_approved_contracts {
    type: count_distinct
    sql:
       CASE WHEN ${eligible} = 'TRUE' AND ${assessment} = 'APPROVED'
       THEN ${contract_id}
       END ;;
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_deel_premium_contracts {
    type: count_distinct
    sql:
      CASE WHEN ${eligible} = 'TRUE' AND ${assessment} = 'APPROVED' AND ${plan} IS NOT NULL
      THEN ${contract_id}
      END ;;
    drill_fields: [assessment, admin_dash_link,questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_deel_premium_active_contracts {
    type: count_distinct
    sql:
      CASE WHEN ${eligible} = 'TRUE' AND ${assessment} = 'APPROVED' AND ${plan} IS NOT NULL AND ${status} IN ('in_progress', 'processing_payment')
      THEN ${contract_id}
      END ;;
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count_guarantee_contracts {
    type: count_distinct
    sql: ${guaran_contract_id};;
    drill_fields: [assessment, admin_dash_link,questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]}


  measure: eligibility_rate {
    type: number
    value_format: "0.00%"
    sql:  ${count_eligible_contracts}/NULLIF(${count_guarantee_contracts},0) ;;
    drill_fields: [assessment, admin_dash_link,questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: approval_rate {
    type: number
    value_format: "0.0%"
    sql:  ${count_approved_contracts}/NULLIF(${count_eligible_contracts},0) ;;
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: premium_vs_eligible_rate {
    type: number
    value_format: "0.00%"
    sql:  ${count_deel_premium_contracts}/NULLIF(${count_eligible_contracts},0) ;;
    drill_fields: [assessment, contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: premium_vs_approved_rate {
    type: number
    value_format: "0.00%"
    sql:  ${count_deel_premium_contracts}/NULLIF(${count_approved_contracts},0) ;;
    drill_fields: [assessment, contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: deel_premium_vs_all_contracts {
    type: number
    value_format: "0.00%"
    sql:  ${count_deel_premium_contracts}/NULLIF(${count_overall_contracts},0) ;;
    drill_fields: [assessment, contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: deel_premium_vs_active_contracts {
    type: number
    value_format: "0.00%"
    sql:  ${count_deel_premium_contracts}/NULLIF(${count_active_contracts},0) ;;
    drill_fields: [assessment, contract_type, status, country, contract_created_date, guaran_created_date]
  }

  measure: count {
    type: count
    drill_fields: [assessment,admin_dash_link, questionnaire_status, question_one_answer,question_two_answer,question_three_answer,question_four_answer,
      question_five_answer, question_six_answer, question_seven_answer, question_eight_answer,question_nine_answer,question_ten_answer,
      contract_type, status, country, contract_created_date, guaran_created_date]
  }
}
