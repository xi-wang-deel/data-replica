view: legalpad_salesforce_model {
  sql_table_name:
    -- if dev -- dev_analytics.mobility.legalpad_salesforce_model
    -- if prod -- analytics.mobility.legalpad_salesforce_model
    ;;

  dimension: sf_model_surrogate_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."SF_MODEL_SURROGATE_KEY" ;;
  }

  dimension: account_executive_c {
    type: string
    sql: ${TABLE}."ACCOUNT_EXECUTIVE_C" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: beneficiary_c {
    type: string
    sql: ${TABLE}."BENEFICIARY_C" ;;
  }

  dimension: billing_city {
    type: string
    sql: ${TABLE}."BILLING_CITY" ;;
  }

  dimension: billing_contact_name {
    type: string
    sql: ${TABLE}."BILLING_CONTACT_NAME" ;;
  }

  dimension: billing_country {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY" ;;
  }

  dimension: billing_state {
    type: string
    sql: ${TABLE}."BILLING_STATE" ;;
  }

  dimension: booking_status_cp {
    type: string
    sql: ${TABLE}."BOOKING_STATUS_CP" ;;
  }

  dimension: chilipiper_queue {
    type: string
    sql: ${TABLE}."CHILIPIPER_QUEUE" ;;
  }

  dimension: chilipiper_router {
    type: string
    sql: ${TABLE}."CHILIPIPER_ROUTER" ;;
  }

  dimension: citizenship_nationality {
    type: string
    sql: ${TABLE}."CITIZENSHIP_NATIONALITY" ;;
  }

  dimension_group: close {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: closed_lost_reason {
    type: string
    sql: ${TABLE}."CLOSED_LOST_REASON" ;;
  }

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
  }

  dimension_group: converted {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONVERTED_DATE" ;;
  }

  dimension: converted_contact_id {
    type: string
    sql: ${TABLE}."CONVERTED_CONTACT_ID" ;;
  }

  dimension: deel_salesforce_account_id {
    type: string
    sql: ${TABLE}.deel_salesforce_account_id ;;
  }

  dimension: deel_salesforce_opportunity_id {
    type: string
    sql: ${TABLE}.deel_salesforce_opportunity_id ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension_group: created_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension_group: create_date {
    type:  time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: coalesce(${TABLE}."CREATED_DATE", ${TABLE}."OPP_CREATED_DATE") ;;
  }

  dimension_group: last_stage_change {
    type:  time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: coalesce(${TABLE}."LAST_STAGE_CHANGE_DATE", ${TABLE}."CREATED_DATE") ;;
    description: "Date for the last time the opportunity stage was changed, if null, the day the opportunity was created"
  }

  dimension: is_opportunity_stale {
    type: yesno
    sql: ${TABLE}."IS_OPPORTUNITY_STALE" ;;
    description: "Boolean flag to indicate if the opportunity has not change stage in the past 60 days"
  }

  dimension: days_from_qualified_to_booked {
    type: number
    sql: ${TABLE}."DAYS_FROM_QUALIFIED_TO_BOOKED" ;;
  }

  dimension: distro_assigned_cp {
    type: yesno
    sql: ${TABLE}."DISTRO_ASSIGNED_CP" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: deel_opportunity_type {
    type: string
    sql: ${TABLE}."DEEL_OPPORTUNITY_TYPE" ;;
  }

  dimension: fiscal {
    type: string
    sql: ${TABLE}."FISCAL" ;;
  }

  dimension: fiscal_quarter {
    type: number
    sql: ${TABLE}."FISCAL_QUARTER" ;;
  }

  dimension: fiscal_year {
    type: number
    sql: ${TABLE}."FISCAL_YEAR" ;;
  }

  dimension: forecast_category {
    type: string
    sql: ${TABLE}."FORECAST_CATEGORY" ;;
  }

  dimension: forecast_category_name {
    type: string
    sql: ${TABLE}."FORECAST_CATEGORY_NAME" ;;
  }

  dimension: has_moved_through_stages {
    type: string
    sql: ${TABLE}."HAS_MOVED_THROUGH_STAGES" ;;
  }

  dimension: how_can_we_help {
    type: string
    sql: ${TABLE}."HOW_CAN_WE_HELP" ;;
  }

  dimension: how_did_you_discover_legalpad {
    type: string
    sql: ${TABLE}."HOW_DID_YOU_DISCOVER_LEGALPAD" ;;
  }

  dimension: immigration_status_history {
    type: string
    sql: ${TABLE}."IMMIGRATION_STATUS_HISTORY" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: is_closed {
    type: yesno
    sql: ${TABLE}."IS_CLOSED" ;;
  }

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}."IS_CONVERTED" ;;
  }

  dimension: is_opted_out_of_email {
    type: yesno
    sql: ${TABLE}."IS_OPTED_OUT_OF_EMAIL" ;;
  }

  dimension: is_won {
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

   dimension: is_upsell_deal {
    type: yesno
    description: "Boolean flag to indicate whether this deal is on an existing account with prior revenue."
    sql: ${TABLE}."IS_UPSELL_DEAL" ;;
  }

  dimension_group: last_distro_route_cp {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_DISTRO_ROUTE_CP" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: lead_id {
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension: lead_score {
    type: number
    sql: ${TABLE}."LEAD_SCORE" ;;
  }

  dimension: lead_score_composite {
    type: number
    sql: ${TABLE}."LEAD_SCORE_COMPOSITE" ;;
  }

  dimension: lead_score_for_eb_2 {
    type: string
    sql: ${TABLE}."LEAD_SCORE_FOR_EB_2" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_stage {
    type: string
    sql: ${TABLE}."LEAD_STAGE" ;;
  }

  dimension_group: meeting_scheduled {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MEETING_SCHEDULED_DATE" ;;
  }

  dimension: meeting_type_cp {
    type: string
    sql: ${TABLE}."MEETING_TYPE_CP" ;;
  }

  dimension_group: mr_entered_stage_date_agreement_sent {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_AGREEMENT_SENT" ;;
  }

  dimension_group: mr_entered_stage_date_booked {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_BOOKED" ;;
  }

  dimension_group: mr_entered_stage_date_closed_won {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_CLOSED_WON" ;;
  }

  dimension_group: mr_entered_stage_date_introduced_to_ae {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_INTRODUCED_TO_AE" ;;
  }

  dimension_group: mr_entered_stage_date_new_opportunity {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_NEW_OPPORTUNITY" ;;
  }

  dimension_group: mr_entered_stage_date_nurturing {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_NURTURING" ;;
  }

  dimension_group: mr_entered_stage_date_qualified {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MR_ENTERED_STAGE_DATE_QUALIFIED" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: no_show_cp {
    type: yesno
    sql: ${TABLE}."NO_SHOW_CP" ;;
  }

  dimension_group: opp_created {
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
    sql: ${TABLE}."OPP_CREATED_DATE" ;;
  }

  dimension: opp_owner_id {
    type: string
    sql: ${TABLE}."OPP_OWNER_ID" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: original_source {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE" ;;
  }

  dimension: original_source_drilldown_1 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_1" ;;
  }

  dimension: original_source_drilldown_2 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_2" ;;
  }

  dimension: original_source_drilldown_3 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_3" ;;
  }

  dimension: original_source_drilldown_4 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_4" ;;
  }

  dimension: other_how_did_you_discover_legalpad {
    type: string
    sql: ${TABLE}."OTHER_HOW_DID_YOU_DISCOVER_LEGALPAD" ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: probability {
    type: number
    sql: ${TABLE}."PROBABILITY" ;;
  }

  dimension: sdr_lead_score {
    type: number
    sql: ${TABLE}."SDR_LEAD_SCORE" ;;
  }

  dimension: sdr_status {
    type: string
    sql: ${TABLE}."SDR_STATUS" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: substage_ae_hold {
    type: string
    sql: ${TABLE}."SUBSTAGE_AE_HOLD" ;;
  }

  dimension: type_of_advertisement {
    type: string
    sql: ${TABLE}."TYPE_OF_ADVERTISEMENT" ;;
  }

  dimension: type_of_visas {
    type: string
    sql: ${TABLE}."TYPE_OF_VISAS" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

  dimension: which_social_media_platform_from {
    type: string
    sql: ${TABLE}."WHICH_SOCIAL_MEDIA_PLATFORM_FROM" ;;
  }

  dimension: is_lead_id_null {
    type: string
    sql: case when ${TABLE}."LEAD_ID" is null then true
        else false end;;
  }

############
# MEASURES #
############

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: opp_created {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${opportunity_id} is not null
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }


  measure: lead_converted {
    group_label: "Lead"
    type: sum
    sql:
      case when ${is_converted} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  measure: lead_count {
    group_label: "Lead"
    type: count
    filters: [is_lead_id_null: "false"]
    drill_fields: [created_date_date, lead_source, account_name, name, opportunity_name, stage_name]
  }

   measure: upsell_deals_count {
    group_label: "Opportunities"
    type: count
    filters: [is_upsell_deal: "true"]
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

  measure: opp_closed {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  measure: opp_closed_won {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_closed} = true
            and ${is_won} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  measure: stale_opps {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_opportunity_stale} = true
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  measure: active_opps {
    group_label: "Opportunities"
    type: sum
    sql:
      case when ${is_opportunity_stale} = false
            and ${is_closed} = false
            then 1 else 0 end ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  measure: sum_amount {
    group_label: "Opportunities"
    type: sum
    sql: ${amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

  measure: sum_amount_won {
    group_label: "Opportunities"
    type: sum
    filters: [stage_name: "Booked, Churned, Closed Won"]
    sql: ${amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

  measure: sum_amount_closed_won {
    group_label: "Opportunities"
    type: sum
    filters: [stage_name: "Closed Won"]
    sql: ${amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

   measure: sum_amount_closed_won_upsell {
    group_label: "Opportunities"
    type: sum
    filters: [stage_name: "Closed Won", is_upsell_deal: "True"]
    sql: ${amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

  measure: sum_amount_churned {
    group_label: "Opportunities"
    type: sum
    filters: [stage_name: "Churned"]
    sql: ${amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, amount]
  }

  measure: closed_won_rate {
    group_label: "Ratios"
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/nullif(${opp_closed},0) ;;
    drill_fields: [account_name, name, opportunity_name, stage_name, close_date, account_executive_c]
    }

  measure: time_to_close {
    group_label: "Opportunities"
    type: number
    sql: ${mr_entered_stage_date_booked_date} - ${mr_entered_stage_date_qualified_date} ;;
    drill_fields: [account_name, name, opportunity_name, stage_name]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      billing_contact_name,
      opportunity_name,
      stage_name,
      last_name,
      name,
      forecast_category_name,
      account_name,
      first_name
    ]
  }
}
