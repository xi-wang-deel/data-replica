view: fact_hourly_report {
  sql_table_name:
    -- if dev -- dev_analytics.core.fact_hourly_report
    -- if prod -- analytics.core.fact_hourly_report
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: bonus_amount {
    type: number
    sql: ${TABLE}."BONUS_AMOUNT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      month_name,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: deel_commission {
    type: number
    sql: ${TABLE}."DEEL_COMMISSION" ;;
  }

  dimension: delete_reason {
    type: string
    sql: ${TABLE}."DELETE_REASON" ;;
  }

  dimension_group: deleted {
    description: "Date when the hourly report record was deleted"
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
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: deposit_id {
    type: number
    sql: ${TABLE}."DEPOSIT_ID" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension: hourly_report_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: ic_mass_csv_upload_id {
    type: number
    group_label: "IC Mass Work Uploads"
    sql: ${TABLE}."IC_MASS_CSV_UPLOAD_ID" ;;
    description: "FK to the async task table. If not null, it means that the hourly report was submitted via mass upload flow. Each ic_mass_csv_upload_id is a single csv upload and each csv can have multiple work submissions (hourly reports). Many to 1 relationship."
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_confirmed {
    type: yesno
    sql: ${TABLE}."IS_CONFIRMED" ;;
  }

  dimension: was_amount_edited {
    type: yesno
    sql: ${TABLE}."WAS_AMOUNT_EDITED" ;;
  }

  # dimension: is_on_payroll {
  #   type: yesno
  #   sql: ${TABLE}."IS_ON_PAYROLL" ;;
  # }

  dimension: payment_cycle_id {
    type: number
    sql: ${TABLE}."PAYMENT_CYCLE_ID" ;;
  }

  dimension: recurring_report_id {
    type: number
    sql: ${TABLE}."RECURRING_REPORT_ID" ;;
  }

  dimension: remover_profile_id {
    type: number
    sql: ${TABLE}."REMOVER_PROFILE_ID" ;;
  }

  dimension_group: reported {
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
    sql: ${TABLE}."REPORTED_AT" ;;
  }

  dimension: reporter_profile_id {
    type: number
    sql: ${TABLE}."REPORTER_PROFILE_ID" ;;
  }

  dimension: reporter_type {
    type: string
    description: "Type of the reporter profile id. (worker, client or other)"
    sql: ${TABLE}."REPORTER_TYPE" ;;
  }

  dimension: ic_hourly_report_source_type {
    type: string
    description: "Source type of how ic hourly report was created"
    sql: ${TABLE}."IC_HOURLY_REPORT_SOURCE_TYPE" ;;
  }
  
  dimension: is_ic_auto_approved {
    type: yesno
    description: "True if ic hourly report was auto approved"
    sql: ${TABLE}."IS_IC_AUTO_APPROVED" ;;
  }

  dimension: review_reason {
    type: string
    sql: ${TABLE}."REVIEW_REASON" ;;
  }

  dimension_group: reviewed {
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
    sql: CAST(${TABLE}."REVIEWED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: reviewer_profile_id {
    type: number
    sql: ${TABLE}."REVIEWER_PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: total {
    type: number
    sql: ${TABLE}."TOTAL" ;;
  }

  dimension: total_usd {
    type: number
    sql: ${TABLE}."TOTAL_USD" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: service_report_id {
    type: number
    sql: ${TABLE}."SERVICE_REPORT_ID" ;;
  }

  dimension: shield_au_prt_amount {
    type: number
    group_label: "Shield AU Taxes"
    sql: ${TABLE}.shield_au_prt_amount ;;
  }

  dimension: shield_au_super_amount {
    type: number
    group_label: "Shield AU Taxes"
    sql: ${TABLE}.shield_au_super_amount ;;
  }

  dimension: shield_source_contract_id {
    type: number
    sql: ${TABLE}.shield_source_contract_id ;;
    description: "References public.contract.id. This is the contract ID of the COR worker rather than the MSA contract ID."
  }

  dimension_group: eor_mid_month {
    type: time
    timeframes: [
      time,
      date,
    ]
    label: "Mid-month date"
    sql: ${TABLE}.eor_mid_month ;;
    description: "For employment countries in ('US', 'CA', 'MX', 'RU', 'PR', 'BY', 'UA'), the reviewed date converted to the contract timezone"
  }

  ############################
  # CUSTOM DIMENSIONS
  ############################

  dimension: is_recurring {
    type: yesno
    sql: ${recurring_report_id} is not null ;;
  }

  dimension_group: created_approved {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: coalesce(${reviewed_raw}, ${created_raw});;
  }

  dimension: is_custom_category {
    type: yesno
    description: "Invoice item belongs to custom category"
    sql: ${TABLE}."IS_CUSTOM_CATEGORY";;
  }

  dimension: is_deduction {
    type: yesno
    sql: ${type} = 'deduction' ;;
  }

  dimension: mobility_line_item_category {
    type: string
    description: ""
    sql:
      case
        when lower(description) ilike any (
        '%immigration%processing%fee%',
        '%immigration%business%letter%'
    ) then 'immigration_fees'
        when lower(description) ilike any (
        '%government%statutory%legal%',
        '%government%fee%'
    ) then 'government_fees'
        when lower(description) ilike any ('%documentation%fee%') then 'documentation_fees'
        else 'other'
    end;;
  }



  ############################
  # MEASURES
  ############################

  measure: count {
    type: count
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total, description ]
  }

  measure: count_distinct_mass_work_submissions {
    type: count_distinct
    sql:  case when ${ic_mass_csv_upload_id} is not null then ${hourly_report_id} end ;;
    label: "Count IC mass work submissions"
    group_label: "IC Mass Work Uploads"
    description: "Count of distinct IC mass work submissions"
  }

  measure: count_distinct_mass_csv_uploads {
    type: count_distinct
    sql:  ${ic_mass_csv_upload_id} ;;
    label: "Count IC CSV Uploads"
    group_label: "IC Mass Work Uploads"
    description: "Count distinct IC CSV Upload"
  }

  measure: count_immigration_fees {
    type: count
    filters: [mobility_line_item_category: "immigration_fees"]
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
  }

  measure: count_government_fees {
    type: count
    filters: [mobility_line_item_category: "government_fees"]
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
  }

  measure: count_documentation_fees {
    type: count
    filters: [mobility_line_item_category: "documentation_fees"]
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
  }

  measure: count_deductions {
    type: count_distinct
    filters: {
      field: is_deduction
      value: "Yes"
    }
    sql: ${invoice_id};;
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total, description ]
  }

  measure: sum_total {
    type: sum
    sql:  ${total} ;;
    drill_fields: [filename]
  }

  measure: sum_total_usd {
    type: sum
    value_format: "0.00,,\" M\""
    sql:  ${total_usd} ;;
    drill_fields: [filename]
  }

  measure: sum_offboarding_fee_paid_usd {
    type: sum
    sql:  case when ${type} = 'off_boarding_fee' and ${status} = 'paid' then ${total_usd} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
    description: "Sum of total USD amount where type = 'off_boarding_fee' and invoice is paid."
  }

  measure: sum_offcycle_fee_usd {
    type: sum
    sql:  case when ${type} = 'offcycle' then ${total_usd} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
    description: "Sum of total USD amount where type = 'offcycle'."
}

  measure: sum_management_fee {
    type: sum
    sql:  case when ${type} = 'management_fee' then ${total} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total, description ]
    description: "Sum of total amount where type = 'management_fee'."
  }


  measure: sum_management_fee_usd {
    type: sum
    sql:  case when ${type} = 'management_fee' then ${total_usd} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
    description: "Sum of total USD amount where type = 'management_fee'."
  }

  measure: sum_health_insurance_fee {
    type: sum
    sql:  case when ${type} = 'health_insurance_fee' then ${total} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total, description ]
    description: "Sum of total amount where type = 'health_insurance_fee'."
  }

  measure: sum_additional_fee {
    type: sum
    sql:  case when ${type} = 'additional_fee' then ${total} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total, description ]
    description: "Sum of total amount where type = 'additional_fee'."
  }


  measure: sum_additional_fee_usd {
    type: sum
    sql:  case when ${type} = 'additional_fee' then ${total_usd} end ;;
    value_format_name: usd
    drill_fields: [contract_id, contractor.first_name, contractor.last_name,
      hourly_report_id, type, created_date, status, total_usd, description ]
    description: "Sum of total USD amount where type = 'additional_fee'."
  }
}
