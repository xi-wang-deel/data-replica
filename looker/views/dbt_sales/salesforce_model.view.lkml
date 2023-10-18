view: salesforce_model {
  sql_table_name: "DBT_SALES"."SALESFORCE_MODEL"
    ;;

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: CONCAT(${TABLE}."OPPORTUNITY_ID", ${TABLE}."LEAD_ID") ;;
  }

  dimension: lead_id {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension_group: lead_created {
    group_label: "Leads"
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
    sql: ${TABLE}."LEAD_CREATED_DATE" ;;
  }

  dimension_group: lead_last_activity {
    group_label: "Leads"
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
    sql: ${TABLE}."LEAD_LAST_ACTIVITY_DATE" ;;
  }

  dimension: lead_owner_id {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_OWNER_ID" ;;
  }

  dimension: lead_sdr_owner {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_SDR_OWNER" ;;
  }

  dimension: lead_email {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_EMAIL" ;;
  }

  dimension: lead_name {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
  }

  dimension: lead_industry {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_INDUSTRY" ;;
  }

  dimension: job_title {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: lead_country_code {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_COUNTRY_CODE" ;;
  }

  dimension: no_of_contractors {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
  }

  dimension: status {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: unqualified_reason {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON" ;;
  }

  dimension: is_no_show {
    group_label: "Leads"
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
  }

  dimension: is_converted {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."IS_CONVERTED" ;;
  }

  dimension: converted_date {
    group_label: "Leads"
    type: date
    sql: ${TABLE}."CONVERTED_DATE" ;;
  }

  dimension: h_demo_form_submitted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
  }

  dimension: h_demo_booked {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_BOOKED" ;;
  }

  dimension: h_demo_completed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_COMPLETED" ;;
  }

  dimension: h_demo_converted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_CONVERTED" ;;
  }

  dimension: h_demo_closed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_CLOSED" ;;
  }

  dimension: dim_amount  {
    type: number
    hidden:  yes
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: dim_initial_mrr  {
    type: number
    hidden:  yes
    sql: ${TABLE}."INITIAL_MRR" ;;
  }

  dimension: sf_mrr_expected  {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_SF_MRR_EXPECTED" ;;
  }

  dimension: opportunity_initial_MRR  {
    type: number
    hidden:  yes
    sql: ${TABLE}."OPPORTUNITY_INITIAL_MRR" ;;
  }

  dimension: has_ever_hr_product  {
    type: string
    group_label: "Opportunities"
    sql: ${TABLE}."HAS_EVER_HR_PRODUCT" ;;
  }

  dimension: has_mobility_product  {
    type: string
    group_label: "Opportunities"
    sql: ${TABLE}."HAS_MOBILITY_PRODUCT" ;;
  }

  dimension: partner_account_name  {
    type: string
    group_label: "Opportunities"
    sql: ${TABLE}."PARTNER_ACCOUNT_NAME" ;;
  }

  dimension: lead_source {
    group_label: "Leads"
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: opp_lead_source {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPP_LEAD_SOURCE" ;;
  }

  dimension: opp_owner_region {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opp_source_cleaned {
    group_label: "Opportunities"
    type: string
    sql: case
      when (${opp_lead_source} ilike '%inbound%' or ${opp_lead_source} ilike '%referral%') then 'inbound'
      when ${opp_lead_source} ilike '%outbound%' then 'outbound'
      else 'empty'
      end
    ;;
  }

  dimension_group: sales_cycle{
    type: duration
    intervals: [hour, day]
    sql_start: ${TABLE}."OPP_CREATED_OR_DEMO_DATE" ;;
    sql_end: ${TABLE}."CLOSE_DATE";;
  }

  dimension_group: shared_first_demo_date {
    group_label: "Global"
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
    sql: ${TABLE}."SHARED_FIRST_DEMO_DATE" ;;
  }

  dimension: shared_source {
    group_label: "Global"
    type: string
    sql: ${TABLE}."SHARED_SOURCE" ;;
  }

  dimension: shared_source_group {
    group_label: "Global"
    type: string
    sql: ${TABLE}."SHARED_SOURCE_GROUP" ;;
  }

  dimension: is_converted_or_sales_qualified {
    group_label: "Global"
    type: yesno
    sql: ${TABLE}."IS_CONVERTED_OR_SALES_QUALIFIED" ;;
  }

  dimension: partner_ref_code {
    group_label: "Global"
    type: string
    sql: ${TABLE}."SHARED_PARTNER_REF_CODE" ;;
  }

  dimension: partner_channel {
    group_label: "Global"
    type: string
    sql: ${TABLE}."PARTNER_CHANNEL" ;;
  }

  dimension: shared_owner_id {
    group_label: "Global"
    type: string
    sql: ${TABLE}."SHARED_OWNER_ID" ;;
  }

  dimension_group: opp_created_or_demo_date {
    group_label: "Global"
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
    sql: ${TABLE}."OPP_CREATED_OR_DEMO_DATE" ;;
  }

  dimension: opportunity_id {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension_group: opportunity_created {
    group_label: "Opportunities"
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
    sql: ${TABLE}."OPPORTUNITY_CREATED_DATE" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_created_by {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OP_CREATED_BY_USER_NAME" ;;
  }

  dimension: opportunity_owner_name {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER" ;;
  }

  dimension: opportunity_name {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_partner_manager {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OPPORTUNITY_PARTNERSHIP_MANAGER" ;;
  }

  dimension: stage_name {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: stage_name_aggregated {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."STAGE_NAME_AGGREGATED" ;;
  }

  dimension: probability {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."PROBABILITY" ;;
  }

  dimension: is_sales_qualified {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."IS_SALES_QUALIFIED" ;;
  }

  dimension_group: sales_qualified_at {
    group_label: "Opportunities"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension: is_closed {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."IS_CLOSED" ;;
  }

  dimension_group: close_date {
    group_label: "Opportunities"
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
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: is_won {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: type {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: fiscal {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."FISCAL" ;;
  }

  dimension: loss_reason {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."LOSS_REASON" ;;
  }

  dimension: sub_loss_reason {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."SUB_LOSS_REASON";;
  }

  dimension: offered_platform {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."OFFERED_PLATFORM" ;;
  }

  dimension: closed_won_competitor_list {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."CLOSED_WON_COMPETITOR_LIST" ;;
  }

  dimension: closed_lost_competitor_list {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."CLOSED_LOST_COMPETITOR_LIST" ;;
  }

  dimension: eor_pricing {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."EOR_PRICING" ;;
  }

  dimension: potential_to_close {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."POTENTIAL_TO_CLOSE" ;;
  }

  dimension: partner_stack_lead_key {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."PARTNER_STACK_LEAD_KEY" ;;
  }

  dimension: eor_partner {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."EOR_PARTNER" ;;
  }

  dimension: expected_ftes {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."EXPECTED_FTES" ;;
  }

  dimension: contractor_pricing {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."CONTRACTOR_PRICING" ;;
  }

  dimension: expected_contractors {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."EXPECTED_CONTRACTORS" ;;
  }

  dimension: expected_shield {
    group_label: "Opportunities"
    type: number
    sql: ${TABLE}."EXPECTED_SHIELD" ;;
  }


  dimension: ready_for_onboarding {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."READY_FOR_ONBOARDING" ;;
  }

  dimension: onboarding_start_date {
    group_label: "Opportunities"
    type: date
    sql: ${TABLE}."ONBOARDING_START_DATE" ;;
  }

  dimension: onboarding_completed_date {
    group_label: "Opportunities"
    type: date
    sql: ${TABLE}."ONBOARDING_COMPLETED_DATE" ;;
  }

  dimension_group: opportunity_last_activity {
    group_label: "Opportunities"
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
    sql: ${TABLE}."OPPORTUNITY_LAST_ACTIVITY_DATE" ;;
  }

  dimension: client_first_payment_date {
    group_label: "Opportunities"
    type: date
    sql: ${TABLE}."CLIENT_FIRST_PAYMENT_DATE" ;;
  }

  dimension: account_id {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: deel_organization_id {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."DEEL_ORGANIZATION_ID" ;;
  }

  dimension: account_name {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: website {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: partner_subchannel {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."PARTNER_SUBCHANNEL" ;;
  }

  dimension: strategic_partner {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."STRATEGIC_PARTNER" ;;
  }

  dimension: partner_priority {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."PARTNER_PRIORITY" ;;
  }

  dimension: true_partner_manager {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."TRUE_PARTNER_MANAGER" ;;
  }

  dimension: account_record_type {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_RECORD_TYPE" ;;
  }

  dimension_group: account_created_date {
    group_label: "Accounts"
    type: time
    sql: ${TABLE}."ACCOUNT_CREATED_DATE" ;;
  }

  dimension: account_owner_id {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }

  dimension: account_sdr_owner {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_SDR_OWNER" ;;
  }

  dimension: account_bdr_owner {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."BDR_ACCOUNT_OWNER" ;;
  }

  dimension: account_partner_manager {
    group_label: "Opportunities"
    type: string
    sql: ${TABLE}."ACCOUNT_PARTNERSHIP_MANAGER" ;;
  }

  dimension: alliance_manager {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ALLIANCE_MANAGER" ;;
  }

  dimension: alliance_account_name {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ALLIANCE_ACCOUNT_NAME" ;;
  }

  dimension: csm_id {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: cs_customer_tier {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: experience_owner {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."EXPERIENCE_OWNER" ;;
  }

  dimension_group: account_last_activity {
    group_label: "Accounts"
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
    sql: ${TABLE}."ACCOUNT_LAST_ACTIVITY_DATE" ;;
  }

  dimension: account_type {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: source {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_SOURCE" ;;
  }

  dimension: company_size_segment {
    group_label: "Accounts"
    type: string
    sql: ifnull(${TABLE}."COMPANY_SIZE_SEGMENT",'N/A') ;;
  }

  dimension: company_segment {
    group_label: "Accounts"
    type: string
    sql: ifnull(${TABLE}."COMPANY_SEGMENT",'N/A') ;;
  }

  dimension: billing_country_code {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: account_industry {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."ACCOUNT_INDUSTRY" ;;
  }

  dimension: specialities {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."SPECIALITIES" ;;
  }


  dimension: is_reseller {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."IS_RESELLER" ;;
  }


  dimension: partner_type {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."PARTNER_TYPE" ;;
  }


  dimension: record_type_id {
    group_label: "Accounts"
    type: string
    sql: ${TABLE}."RECORD_TYPE_ID" ;;
  }

############
# MEASURES #
############
  measure: count {
    group_label: "Global"
    type: count
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: avg_sales_cycle_days {
    group_label: "Global"
    type: average
    precision: 2
    sql: ${days_sales_cycle} ;;
    drill_fields: []
  }

  measure: avg_sales_cycle_days_mtd {
    group_label: "Global"
    type: average
    precision: 2
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${close_date_date})
            then ${days_sales_cycle} end ;;
    drill_fields: []
  }

  measure: avg_sales_cycle_hours {
    group_label: "Global"
    type: average
    precision: 2
    sql: ${hours_sales_cycle} ;;
    drill_fields: []
  }

  measure: avg_sales_cycle_hours_mtd {
    group_label: "Global"
    type: average
    precision: 2
    sql:
    case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${close_date_date})
     then ${hours_sales_cycle} end ;;
    drill_fields: []
  }
  measure: opp_created {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${opportunity_id} is not null
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_demo_booked {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${opportunity_id} is not null
            and ${shared_first_demo_date_date} is not null
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_converted {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_converted_or_sales_qualified} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }


  measure: opp_closed {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_closed_won {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            and ${is_won} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_created_MTD {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${opportunity_id} is not null
              and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
              then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_demo_booked_MTD {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${opportunity_id} is not null
            and ${shared_first_demo_date_date} is not null
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_converted_MTD {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_converted_or_sales_qualified} = true
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }


  measure: opp_closed_MTD {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: opp_closed_won_MTD {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            and ${is_won} = true
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: amount  {
    group_label: "Opportunities"
    type: sum
    sql: ${dim_amount} ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_hr_mrr_expected  {
    group_label: "Opportunities"
    type: sum
    sql: ${TABLE}."TOTAL_HR_MRR_EXPECTED" ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

   measure: total_mobility_mrr_expected  {
    group_label: "Opportunities"
    type: sum
    sql: ${TABLE}."total_mobility_mrr_expected" ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: initial_MRR  {
    group_label: "Accounts"
    type: sum
    sql: ${dim_initial_mrr} ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_SF_MRR_expected  {
    group_label: "Opportunities"
    type: sum
    sql: ${sf_mrr_expected} ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_opportunity_initial_MRR  {
    group_label: "Opportunities"
    type: sum
    sql: ${opportunity_initial_MRR} ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: outbound_closed_won_rate {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/nullif(${opp_converted},0) ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: lead_demos_booked  {
    group_label: "Leads"
    type: sum
    sql: ${h_demo_booked} ;;
    drill_fields: []
  }

  measure: lead_demos_closed  {
    group_label: "Leads"
    type: sum
    sql: ${h_demo_closed} ;;
    drill_fields: []
  }

  measure: lead_demos_completed  {
    group_label: "Leads"
    type: sum
    sql: ${h_demo_completed} ;;
    drill_fields: []
  }

  measure: lead_demos_converted  {
    group_label: "Leads"
    type: sum
    sql: ${h_demo_converted} ;;
    drill_fields: []
  }

  measure: lead_demo_forms_submitted  {
    group_label: "Leads"
    type: sum
    sql: ${h_demo_form_submitted} ;;
    drill_fields: []
  }

  measure: lead_demos_booked_MTD  {
    group_label: "Leads"
    type: sum
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
            then ${h_demo_booked} end ;;
    drill_fields: []
  }

  measure: lead_demos_closed_MTD  {
    group_label: "Leads"
    type: sum
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
            then ${h_demo_closed} end ;;
    drill_fields: []
  }

  measure: lead_demos_completed_MTD  {
    group_label: "Leads"
    type: sum
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
            then ${h_demo_completed} end ;;
    drill_fields: []
  }

  measure: lead_demos_converted_MTD  {
    group_label: "Leads"
    type: sum
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
            then ${h_demo_converted} end ;;
    drill_fields: []
  }

  measure: lead_demo_forms_submitted_MTD  {
    group_label: "Leads"
    type: sum
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
            then ${h_demo_form_submitted} end ;;
    drill_fields: []
  }

  measure: ratio_form_to_demo_booked {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${lead_demos_booked}/NULLIF(${lead_demo_forms_submitted},0) ;;
  }

  measure: ratio_demo_booked_to_demo_converted {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${lead_demos_converted}/NULLIF(${lead_demos_booked},0) ;;
  }

  measure: inbound_closed_won_rate {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${lead_demos_converted},0) ;;
  }

  measure: ratio_demo_booked_to_closed {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${lead_demos_booked},0) ;;
  }

}
