view: fact_eor_sow {
  sql_table_name:
    -- if dev -- dev_analytics.eor.fact_eor_sow
    -- if prod -- analytics.eor.fact_eor_sow
    ;;

  dimension: amended_items {
    type: string
    sql: ${TABLE}."AMENDED_ITEMS" ;;
  }

  dimension: amended_items_for_legal_review {
    type: string
    sql: ${TABLE}."AMENDED_ITEMS_FOR_LEGAL_REVIEW" ;;
  }

  dimension: amendments_order {
    type: number
    sql: ${TABLE}."AMENDMENTS_ORDER" ;;
  }

  dimension: client_signature {
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension_group: client_signed {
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
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: client_template_id {
    type: number
    sql: ${TABLE}."CLIENT_TEMPLATE_ID" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: effective {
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: effective_timezone {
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
    sql: ${TABLE}.effective_timezone ;;
    description: "Effective date of the SOW, converted into the local timezone of the contract"
  }

  dimension: employee_address {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS" ;;
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
  }

  dimension: employee_nationality {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY" ;;
  }

  dimension: employee_personal_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PERSONAL_ID" ;;
  }

  dimension: employee_qualification {
    type: string
    sql: ${TABLE}."EMPLOYEE_QUALIFICATION" ;;
  }

  dimension: employee_signature {
    type: string
    sql: ${TABLE}."EMPLOYEE_SIGNATURE" ;;
  }

  dimension_group: employee_signed {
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
    sql: CAST(${TABLE}."EMPLOYEE_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_template_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_TEMPLATE_ID" ;;
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
  }

  dimension_group: end {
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_client_signature {
    type: string
    sql: ${TABLE}."EOR_CLIENT_SIGNATURE" ;;
  }

  dimension_group: eor_client_signed {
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
    sql: CAST(${TABLE}."EOR_CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: eor_employee_signature {
    type: string
    sql: ${TABLE}."EOR_EMPLOYEE_SIGNATURE" ;;
  }

  dimension_group: eor_employee_signed {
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
    sql: CAST(${TABLE}."EOR_EMPLOYEE_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_sow_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EOR_SOW_ID" ;;
  }

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: holidays {
    type: number
    sql: ${TABLE}."HOLIDAYS" ;;
  }

  dimension: holidays_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_TYPE" ;;
  }

  dimension: is_initial {
    type: yesno
    sql: ${TABLE}."IS_INITIAL" ;;
  }

  dimension: amendment_admin_link {
    type: string
    sql: ${TABLE}."AMENDMENT_ADMIN_LINK" ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: is_last_amendment {
    type: yesno
    sql: ${TABLE}."IS_LAST_AMENDMENT" ;;
  }

  dimension: is_legal_amendment {
    type: yesno
    sql: ${TABLE}."IS_LEGAL_AMENDMENT" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension_group: late_start {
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
    sql: CAST(${TABLE}."LATE_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: management_fee {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
  }

  dimension: management_fee_usd {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  dimension: organization_type {
    type: string
    sql: ${TABLE}."ORGANIZATION_TYPE" ;;
  }

  dimension: probation_period_type {
    type: string
    sql: ${TABLE}."PROBATION_PERIOD_TYPE" ;;
  }

  dimension: probation_period {
    type: number
    sql: ${TABLE}."PROBATION_PERIOD" ;;
  }

  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
  }

  dimension: annual_variable_compensation {
    type: number
    sql: ${TABLE}."ANNUAL_VARIABLE_COMPENSATION" ;;
  }

  dimension: scope {
    type: string
    sql: ${TABLE}."SCOPE" ;;
  }

  dimension_group: sent_to_client {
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
    sql: CAST(${TABLE}."SENT_TO_CLIENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sent_to_employee {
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
    sql: CAST(${TABLE}."SENT_TO_EMPLOYEE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: start {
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
    sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: variable {
    type: string
    sql: ${TABLE}."VARIABLE" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: days_since_last_sow_update {
    type: number
    sql: ${TABLE}."DAYS_SINCE_LAST_SOW_UPDATE" ;;
    description: "Days since last SOW update."
    value_format_name: duration_days
  }

  dimension: business_days_since_last_sow_update {
    type: number
    sql: ${TABLE}."BUSINESS_DAYS_SINCE_LAST_SOW_UPDATE" ;;
    description: "Business days (excluding weekends) since last SOW update."
    value_format_name: duration_days
  }

  dimension: hours_since_last_sow_update {
    type: number
    sql: ${TABLE}."HOURS_SINCE_LAST_SOW_UPDATE" ;;
    description: "Days since last SOW update."
    value_format_name: duration_hours
  }

  dimension: business_hours_since_last_sow_update {
    type: number
    sql: ${TABLE}."BUSINESS_HOURS_SINCE_LAST_SOW_UPDATE" ;;
    description: "Business hours (excluding weekends) since last SOW update."
    value_format_name: duration_hours
  }

  dimension: seniority_id {
    type: number
    sql: ${TABLE}."SENIORITY_ID" ;;
  }

  dimension: amendment_type {
    type: string
    sql: ${TABLE}."AMENDMENT_TYPE" ;;
  }

  dimension: eor_management_fee {
    type: number
    sql: ${TABLE}."EOR_MANAGEMENT_FEE" ;;
  }

  dimension: eor_management_fee_usd {
    type: number
    sql: ${TABLE}."EOR_MANAGEMENT_FEE_USD" ;;
  }

  dimension: actioned_by {
    type: number
    sql: ${TABLE}."ACTIONED_BY" ;;
  }

  dimension: actioner_email {
    type: string
    sql: ${TABLE}."ACTIONER_EMAIL" ;;
  }

  dimension: requested_by {
    type: number
    sql: ${TABLE}."REQUESTED_BY" ;;
  }

  dimension: requester_name {
    type: string
    sql: ${TABLE}."REQUESTER_NAME" ;;
  }

  dimension: requester_email {
    type: string
    sql: ${TABLE}."REQUESTER_EMAIL" ;;
  }

  dimension: notice_period_after_probation {
    type: number
    sql: ${TABLE}."NOTICE_PERIOD_AFTER_PROBATION" ;;
  }

  dimension: previous_active_eorsow_id {
    type: number
    sql: ${TABLE}."PREVIOUS_ACTIVE_EORSOW_ID" ;;
  }

  dimension: notice_period_type {
    type: string
    sql: ${TABLE}."NOTICE_PERIOD_TYPE" ;;
  }

  dimension: notice_period_during_probation {
    type: number
    sql: ${TABLE}."NOTICE_PERIOD_DURING_PROBATION" ;;
  }

  dimension: work_hours_per_week {
    type: number
    sql: ${TABLE}."WORK_HOURS_PER_WEEK" ;;
  }

  dimension: is_created_by_admin {
    type: yesno
    sql: ${TABLE}."IS_CREATED_BY_ADMIN" ;;
  }

  dimension: document_type {
    type: string
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }

  dimension: is_ea_countersigned {
    type: yesno
    sql: ${TABLE}."IS_EA_COUNTERSIGNED" ;;
  }

  dimension: is_amendment_pre_ea_countersignature {
    type: yesno
    sql: ${TABLE}."IS_AMENDMENT_PRE_EA_COUNTERSIGNATURE" ;;
  }

  dimension_group: deel_countersigned_ea {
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
    sql: ${TABLE}."DEEL_COUNTERSIGNED_EA_AT";;
  }


###########################
#    CUSTOM DIMENSIONS    #
###########################

  dimension: amended_start_date {
    type: string
    sql: case when ${amended_items}::text ilike '%startdate%' then ${start_date} end;;
  }

  dimension: amended_salary {
    type: number
    sql: case when ${amended_items}::text ilike '%salary%' then ${salary} end ;;
  }

  dimension: amended_item_flag {
    type: yesno
    sql: ${amended_items}::text ilike '%startdate%' or ${amended_items}::text ilike '%salary%' ;;
  }

  dimension: days_since_sow_created {
    type: number
    sql: datediff(hour, ${created_time}, current_timestamp()) / 24 ;;
    description: "Days since the SOW created."
    value_format_name: duration_days
  }

  dimension: is_start_date_delayed_without_amendment {
    type: yesno
    label: "Is start date delayed?"
    sql: case when ${late_start_date} is not null and ${is_initial} = 'Yes' then true else false end;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_eor_employee_signed {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${eor_employee_signed_date}
        when {% parameter timeframe_picker %} = 'Week' then ${eor_employee_signed_week}
        when {% parameter timeframe_picker %} = 'Month' then ${eor_employee_signed_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${eor_employee_signed_quarter}
      end ;;
  }

  dimension: dynamic_timeframe_eor_client_signed {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${eor_client_signed_date}
        when {% parameter timeframe_picker %} = 'Week' then ${eor_client_signed_week}
        when {% parameter timeframe_picker %} = 'Month' then ${eor_client_signed_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${eor_client_signed_quarter}
      end ;;
  }


# 1) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO AMENDMENT RESPONDED [MINUTES]

  dimension: time_to_amendment_review {
    type: number
    label: "1) Time to amendment review [hours]"
    group_label: "Processing times"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time}) / 60
              end;;
  }

# 2) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO CLIENT TO SIGNED BY CLIENT [MINUTES]

  dimension: time_amendment_sent_to_client_to_signed_by_client {
    type: number
    label: "2) Time from amendment sent to client to signed by client [hours]"
    group_label: "Processing times"
    sql: ${TABLE}."TIME_AMENDMENT_SENT_TO_CLIENT_TO_SIGNED_BY_CLIENT_HOURS" ;;
  }

  dimension: time_amendment_sent_to_client_to_signed_by_client_business_hours {
    type: number
    label: "2) Time from amendment sent to client to signed by client [business hours]"
    group_label: "Processing times"
    sql: ${TABLE}."TIME_AMENDMENT_SENT_TO_CLIENT_TO_SIGNED_BY_CLIENT_BUSINESS_HOURS" ;;
  }

# 3) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY CLIENT TO SENT TO EMPLOYEE [MINUTES]

  dimension: time_amendment_signed_by_client_to_sent_to_employee {
    type: number
    label: "3) Time from amendment signed by client to sent to employee [hours]"
    group_label: "Processing times"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time}) / 60
              end;;
  }

# 4) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO EMPLOYEE TO SIGNED BY EMPLOYEE [MINUTES]

  dimension: time_amendment_sent_to_employee_to_signed_by_employee {
    type: number
    label: "4) Time from amendment sent to employee to signed by employee [hours]"
    group_label: "Processing times"
    sql: ${TABLE}."TIME_AMENDMENT_SENT_TO_EMPLOYEE_TO_SIGNED_BY_EMPLOYEE_HOURS" ;;
  }

  dimension: time_amendment_sent_to_employee_to_signed_by_employee_business_hours {
    type: number
    label: "4) Time from amendment sent to employee to signed by employee [business hours]"
    group_label: "Processing times"
    sql: ${TABLE}."TIME_AMENDMENT_SENT_TO_EMPLOYEE_TO_SIGNED_BY_EMPLOYEE_BUSINESS_HOURS" ;;
  }

# 5) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EMPLOYEE TO SIGNED BY EOR CLIENT [MINUTES]

  dimension: time_amendment_signed_by_employee_to_signed_by_eor_client {
    type: number
    label: "5) Time from amendment signed by employee to signed by EOR client [hours]"
    group_label: "Processing times"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time}) / 60
              end;;
  }

# 6) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EOR CLIENT TO SIGNED BY EOR EMPLOYEE [MINUTES]

  dimension: time_amendment_signed_by_eor_client_to_signed_by_eor_employee {
    type: number
    label: "6) Time from amendment signed by EOR client to signed by EOR employee [hours]"
    group_label: "Processing times"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time}) / 60
              end;;
  }

# 0) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO SIGNED BY ALL PARTIES [HOURS]

  dimension: total_processing_time {
    type: number
    label: "Total processing time [hours]"
    group_label: "Processing times"
    value_format_name: duration_hours
    sql: ${TABLE}."TOTAL_PROCESSING_TIME_HOURS" ;;
  }

  dimension: total_processing_time_business_hours {
    type: number
    label: "Total processing time [business hours]"
    group_label: "Processing times"
    value_format_name: duration_hours
    sql: ${TABLE}."TOTAL_PROCESSING_TIME_BUSINESS_HOURS" ;;
  }

# 0) EOR EX DASHBOARD: DEEL PROCESSING TIME [HOURS]

  dimension: deel_processing_time {
    type: number
    label: "Deel processing time [hours]"
    group_label: "Processing times"
    value_format_name: duration_hours
    sql: ${TABLE}."DEEL_PROCESSING_TIME_HOURS" ;;
  }

  dimension: deel_processing_time_business_hours {
    type: number
    label: "Deel processing time [business hours]"
    group_label: "Processing times"
    value_format_name: duration_hours
    sql: ${TABLE}."DEEL_PROCESSING_TIME_BUSINESS_HOURS" ;;
  }

  dimension: is_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is total amendment duration SLA breached (5d)?"
    sql: case when ${total_processing_time} > 5 * 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which amendment breached resolution SLA (5d)."
  }

  dimension: is_deel_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is amendment HRX processing time SLA breached (24h)?"
    sql: case when ${deel_processing_time} > 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which amendment breached HRX processing time SLA (24h)."
  }

  dimension: is_deel_duration_business_hours_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is amendment HRX processing time SLA breached (24h) - business hours?"
    sql: case when ${deel_processing_time_business_hours} > 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which amendment breached HRX processing time SLA (24h) - business hours."
  }

  dimension: days_between_amendment_and_client_sow_signature {
    type: number
    sql: datediff(days, ${contract.client_signed_at_time}, ${created_time});;
    description: "Difference in days between first amendment date and date of client SOW signature"
  }

  dimension: amendment_within_30_days_of_client_sign {
    type: yesno
    sql: case when ${days_between_amendment_and_client_sow_signature}<=30 then true else false end;;
    description: "Indicates whether the first amendment was made within 30 days of client SOW signature"
  }

  dimension: months_between_contract_start_and_amendment{
    type: number
    sql: datediff(month, ${start_date}, ${created_date});;
    description: "Difference in months between amendment date and contract start date"
  }


##################
#    MEASURES    #
##################

  measure: count {
    type: count
    drill_fields: [detail*]
    #link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ hrx_daily_tasks._link }}&sorts=eor_sow.business_hours_since_last_sow_update+desc"}
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ hrx_daily_tasks._link }}&sorts=eor_sow.deel_processing_time_business_hours+desc"}
    link: {label: "Deel actionable - HRX Daily Tasks - Aged / Expired"  url: "{{ created_over_14_days_ago._link }}&sorts=eor_sow.days_since_sow_created+desc"}
  }

  measure: count_general_duration_sla_breached {
    type: count_distinct
    label: "Count amendments with general SLA breached (5d)"
    sql: ${eor_sow_id} ;;
    filters: [is_general_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_deel_duration_sla_breached {
    type: count_distinct
    label: "Count amendments with HRX processing time SLA breached (24h)"
    sql: ${eor_sow_id} ;;
    filters: [is_deel_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
    link: {label: "Detailed list - SLA missed"  url: "{{ deel_duration_sla_breached._link }}&sorts=eor_sow.deel_processing_time_business_hours+desc"}
  }

  measure: pct_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% offboardings with general SLA breached (5d)"
    sql: ${count_general_duration_sla_breached} / ${count} ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of amendments with general SLA breached (5d)."
  }

  measure: pct_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% offboardings with EX processing time SLA breached (24h)"
    sql: ${count_deel_duration_sla_breached} / ${count} ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of amendments with HRX processing time SLA breached (24h)."
  }


# 1) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO AMENDMENT RESPONDED [MINUTES]

  measure: time_to_amendment_review_AVG {
    type: average
    label: "1) AVG time to amendment review [hours]"
    group_label: "Processing times"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_to_amendment_review_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "1) Time to amendment review [minutes]"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_to_amendment_review_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "1) Time to amendment review [minutes]"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_to_amendment_review_median {
    type: median
    label: "p50 (median)"
    group_label: "1) Time to amendment review [minutes]"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_to_amendment_review_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "1) Time to amendment review [minutes]"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_to_amendment_review_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "1) Time to amendment review [minutes]"
    sql: ${time_to_amendment_review} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]

  }


# 2) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO CLIENT TO SIGNED BY CLIENT [MINUTES]

  measure: time_amendment_sent_to_client_to_signed_by_client_AVG {
    type: average
    label: "2) AVG Time from amendment sent to client to signed by client [hours]"
    group_label: "Processing times"
    sql: ${time_amendment_sent_to_client_to_signed_by_client} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_MEDIAN {
    type: median
    label: "2) MEDIAN Time from amendment sent to client to signed by client [hours]"
    group_label: "Processing times"
    sql: ${time_amendment_sent_to_client_to_signed_by_client} ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

# 3) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY CLIENT TO SENT TO EMPLOYEE [MINUTES]

  measure: time_amendment_signed_by_client_to_sent_to_employee_AVG {
    type: average
    label: "3) AVG Time from amendment signed by client to sent to employee [hours]"
    group_label: "Processing times"
    sql: ${time_amendment_signed_by_client_to_sent_to_employee} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

# 4) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO EMPLOYEE TO SIGNED BY EMPLOYEE [MINUTES]

  measure: time_amendment_sent_to_employee_to_signed_by_employee_AVG {
    type: average
    label: "4) AVG Time from amendment sent to employee to signed by employee [hours]"
    group_label: "Processing times"
    sql: ${time_amendment_sent_to_employee_to_signed_by_employee} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

# 5) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EMPLOYEE TO SIGNED BY EOR CLIENT [MINUTES]

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_AVG {
    type: average
    label: "5) AVG Time from amendment signed by employee to signed by EOR client [hours]"
    group_label: "Processing times"
    sql:  ${time_amendment_signed_by_employee_to_signed_by_eor_client};;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

# 6) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EOR CLIENT TO SIGNED BY EOR EMPLOYEE [MINUTES]

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_AVG {
    type: average
    label: "6) AVG Time from amendment signed by EOR client to signed by EOR employee [hours]"
    group_label: "Processing times"
    sql: ${time_amendment_signed_by_eor_client_to_signed_by_eor_employee};;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

# 0) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO SIGNED BY ALL PARTIES [HOURS]

  measure: total_processing_time_AVG {
    type: average
    label: "AVG Total processing time [hours]"
    group_label: "Processing times"
    sql: ${total_processing_time} ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: median_total_processing_time {
    type: number
    label: "Median Total processing time [hours]"
    group_label: "Processing times"
    sql: median(${total_processing_time});;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: p95_total_processing_time {
    type: percentile
    percentile: 95
    label: "p95 Total processing time [hours]"
    group_label: "Processing times"
    sql: ${total_processing_time};;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_amendment_requested_to_signed_by_all_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }


# 0) EOR EX DASHBOARD: DEEL PROCESSING TIME [HOURS]

  measure: deel_processing_time_AVG {
    type: average
    label: "AVG Deel processing time [hours]"
    group_label: "Processing times"
    sql: ${deel_processing_time};;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: avg_deel_processing_time_business_hours {
    type: average
    label: "AVG Deel processing time [business hours]"
    group_label: "Processing times"
    sql: ${deel_processing_time_business_hours};;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: avg_deel_processing_time_business_days {
    type: average
    label: "AVG Deel processing time [business days]"
    group_label: "Processing times"
    sql: ${deel_processing_time_business_hours} / 24 ;;
    value_format_name: duration_days
  }

  measure: median_deel_processing_time {
    type: number
    label: "Median Deel processing time [hours]"
    group_label: "Processing times"
    sql: median(${deel_processing_time});;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: avg_days_since_last_sow_update {
    type: average
    label: "AVG days since last SOW update"
    group_label: "Time since last update"
    sql: ${days_since_last_sow_update} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
  }

  measure: avg_business_days_since_last_sow_update {
    type: average
    label: "AVG business days since last SOW update"
    group_label: "Time since last update"
    sql: ${business_days_since_last_sow_update} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
  }

  measure: avg_hours_since_last_sow_update {
    type: average
    label: "AVG hours since last SOW update"
    group_label: "Time since last update"
    sql: ${hours_since_last_sow_update} ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: avg_business_hours_since_last_sow_update {
    type: average
    label: "AVG business hours since last SOW update"
    group_label: "Time since last update"
    sql: ${business_hours_since_last_sow_update} ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
  }

  measure: avg_days_since_sow_created {
    type: average
    label: "Avg days since the SOW created"
    sql: ${days_since_sow_created} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
  }

  # 0) EOR OC OKRS Q3 2023

  measure: amendments_pre_ea_countersignature {
    type: count
    label: "Amendments Pre EA Countersignature"
    filters: [is_amendment_pre_ea_countersignature: "TRUE"]
    drill_fields: [detail*]
  }

##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Daily Tasks dashboard

  measure: deel_duration_sla_breached {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: hrx_daily_tasks {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: created_over_14_days_ago {
    drill_fields: [detail*, days_since_sow_created]
    hidden:yes
    sql: 1=1 ;;
  }


############
#---SETS---#
############

  set: detail {
    fields: [
      contract.admin_dash_link,
      amendment_admin_link,
      eor_contract_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.actual_start_date,
      status,
      amendment_type,
      created_time,
      updated_time,
      business_hours_since_last_sow_update,
      business_days_since_last_sow_update,
      total_processing_time,
      deel_processing_time_business_hours
    ]
  }

}
