view: fact_eor_sow {
  sql_table_name: "DBT_EOR"."FACT_EOR_SOW"
    ;;

  dimension: amended_items {
    type: string
    sql: ${TABLE}."AMENDED_ITEMS" ;;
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

  dimension: holidays_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_TYPE" ;;
  }

  dimension: is_initial {
    type: yesno
    sql: ${TABLE}."IS_INITIAL" ;;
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

  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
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

  dimension: days_since_last_sow_update {
    type: number
    sql: datediff(hour, ${updated_time}, current_timestamp()) / 24 ;;
    description: "Days since the last SOW update."
  }

############
#---SETS---#
############

  set: detail {
    fields: [
      eor_contract_id,
      status,
      days_since_last_sow_update,
      updated_time,
      fact_contracts.admin_dash_link
    ]
  }

##################
#    MEASURES    #
##################

  measure: count {
    type: count
    drill_fields: [employee_legal_name]
  }

# 1) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO AMENDMENT RESPONDED [MINUTES]
  measure: time_to_amendment_review_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: time_to_amendment_review_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: time_to_amendment_review_median {
    type: median
    label: "p50 (median)"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: time_to_amendment_review_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: time_to_amendment_review_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: time_to_amendment_review_AVG {
    type: average
    label: "AVG"
    group_label: "1) Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

# 2) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO CLIENT TO SIGNED BY CLIENT [MINUTES]
  measure: time_amendment_sent_to_client_to_signed_by_client_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_median {
    type: median
    label: "p50 (median)"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_client_to_signed_by_client_AVG {
    type: average
    label: "AVG"
    group_label: "2) Time from amendment sent to client to signed by client [minutes]"
    sql: case when datediff(millisecond, ${sent_to_client_time}, ${client_signed_time}) > 0 then
                   datediff(minute, ${sent_to_client_time}, ${client_signed_time})
              end;;
  }

# 3) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY CLIENT TO SENT TO EMPLOYEE [MINUTES]
  measure: time_amendment_signed_by_client_to_sent_to_employee_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

  measure: time_amendment_signed_by_client_to_sent_to_employee_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

  measure: time_amendment_signed_by_client_to_sent_to_employee_median {
    type: median
    label: "p50 (median)"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

  measure: time_amendment_signed_by_client_to_sent_to_employee_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

  measure: time_amendment_signed_by_client_to_sent_to_employee_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

  measure: time_amendment_signed_by_client_to_sent_to_employee_AVG {
    type: average
    label: "AVG"
    group_label: "3) Time from amendment signed by client to sent to employee [minutes]"
    sql: case when datediff(millisecond, ${client_signed_time}, ${sent_to_employee_time}) > 0 then
                   datediff(minute, ${client_signed_time}, ${sent_to_employee_time})
              end;;
  }

# 4) EOR EX DASHBOARD: TIME FROM AMENDMENT SENT TO EMPLOYEE TO SIGNED BY EMPLOYEE [MINUTES]
  measure: time_amendment_sent_to_employee_to_signed_by_employee_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_employee_to_signed_by_employee_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_employee_to_signed_by_employee_median {
    type: median
    label: "p50 (median)"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_employee_to_signed_by_employee_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_employee_to_signed_by_employee_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_sent_to_employee_to_signed_by_employee_AVG {
    type: average
    label: "AVG"
    group_label: "4) Time from amendment sent to employee to signed by employee [minutes]"
    sql: case when datediff(millisecond, ${sent_to_employee_time}, ${employee_signed_time}) > 0 then
                   datediff(minute, ${sent_to_employee_time}, ${employee_signed_time})
              end;;
  }

# 5) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EMPLOYEE TO SIGNED BY EOR CLIENT [MINUTES]
  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_median {
    type: median
    label: "p50 (median)"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_employee_to_signed_by_eor_client_AVG {
    type: average
    label: "AVG"
    group_label: "5) Time from amendment signed by employee to signed by EOR client [minutes]"
    sql: case when datediff(millisecond, ${employee_signed_time}, ${eor_client_signed_time}) > 0 then
                   datediff(minute, ${employee_signed_time}, ${eor_client_signed_time})
              end;;
  }

# 6) EOR EX DASHBOARD: TIME FROM AMENDMENT SIGNED BY EOR CLIENT TO SIGNED BY EOR EMPLOYEE [MINUTES]
  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_median {
    type: median
    label: "p50 (median)"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

  measure: time_amendment_signed_by_eor_client_to_signed_by_eor_employee_AVG {
    type: average
    label: "AVG"
    group_label: "6) Time from amendment signed by EOR client to signed by EOR employee [minutes]"
    sql: case when datediff(millisecond, ${eor_client_signed_time}, ${eor_employee_signed_time}) > 0 then
                   datediff(minute, ${eor_client_signed_time}, ${eor_employee_signed_time})
              end;;
  }

# KPI) EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO SIGNED BY ALL PARTIES [HOURS]
  measure: time_amendment_requested_to_signed_by_all_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_requested_to_signed_by_all_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_requested_to_signed_by_all_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: time_amendment_requested_to_signed_by_all_parties_AVG {
    type: average
    label: "AVG"
    group_label: "KPI) Time from amendment requested to signed by all parties [hours]"
    sql: case when datediff(millisecond, ${created_time}, ${employee_signed_time}) > 0 then
                   datediff(hour, ${created_time}, ${employee_signed_time})
              end;;
  }

  measure: avg_days_since_last_sow_update {
    type: average
    label: "Avg days since the last SOW update"
    value_format: "0.00"
    sql: ${days_since_last_sow_update} ;;
    drill_fields: [detail*]
  }

}
