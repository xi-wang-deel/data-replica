view: salesforce_opportunities {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_opportunities
    -- if prod -- analytics.salesforce.salesforce_opportunities
    ;;

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: global_payroll_account_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."GLOBAL_PAYROLL_ACCOUNT_OWNER_ID" ;;
  }

  dimension: opportunity_hr_solutions_consultant_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.opportunity_hr_solutions_consultant_id ;;
  }

  dimension: opportunity_mobility_solutions_consultant_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.opportunity_mobility_solutions_consultant_id ;;
  }

  dimension: related_associated_opportunity_id {
    group_label: "IDs"
    type: string
    description: "Opportunity ID of the original opportunity depending on the situation.
For a renewal opportunity, this would be the main opportunity that is being renewed.
For a superseding opportunity, this would be the opportunity that is being superseded.
For a co-term opportunity, this would be the opportunity that is being co-termed."
    sql: ${TABLE}.related_associated_opportunity_id ;;
  }

  dimension: renewal_opportunity_id {
    group_label: "IDs"
    type: string
    description: "Opportunity ID of the Renewal Opportunity for this Opp."
    sql: ${TABLE}.renewal_opportunity_id ;;
  }

  dimension: method_of_booking {
    description: "The field allows tracking which method was used to book the demo that generated the opportunity, in order to be able to check and measure success across each channel, enabling sequence optimizations.
    Mandatory since October 2024.
    Possible values are Phone Call, Email, Inbound, Linkedin, Whatsapp, Event, Discord, Telegram"
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}.method_of_booking ;;
  }

  dimension: has_dhr {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}.has_dhr ;;
  }

  dimension: is_won {
    hidden: yes
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: has_syncing_quote {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."HAS_SYNCING_QUOTE" ;;
  }

  dimension: is_opportunity_won {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${opportunity_won_date} is not null ;;
    description: "True if Stage Name = Closed Won or is_order_form_won = True"
  }

  dimension: is_order_form_won {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${deal_room_status} = 'WON' ;;
    description: "True if Deal Room Status = 'WON'"
  }

  dimension: is_no_show {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
    description: "True if there's been a no show for a meeting related to the account. Based on the Opportunity tickbox in Salesforce, which is a manual field"
  }

  dimension: is_order_form {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."ORDER_FORM";;
    description: "True if the prospect is willing to make an upfront commitment to pay for for up to 7 years. Based on the Opportunity tickbox in Salesforce, which is a manual field"
  }

  dimension: is_renewal {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}.is_renewal;;
    description: "Opportunity Type is Sales Led Renewal or Auto-Renewal"
  }

  dimension: is_sales_led_renewal {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}.is_sales_led_renewal;;
    description: "Opportunity Type is Sales Led Renewal"
  }

  dimension: has_auto_renewal {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}.has_auto_renewal;;
    description: "True if the order form automatically renews after the end date."
  }

  dimension: has_opted_out_of_auto_renewal {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}.has_opted_out_of_auto_renewal;;
    description: "True if the client has opted out of auto renewing this renewal opportunity"
  }

  dimension: sales_cycle_days {
    hidden: yes
    type: number
    sql: datediff(days, ${opportunity_created_date}, ${opportunity_decided_date}) ;;
  }

  dimension: opportunity_owner_name {
    hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_region {
    hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sub_region {
    hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_segment {
    hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_sub_segment {
    hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_SEGMENT" ;;
  }

  dimension_group: opportunity_close {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE" ;;
  }

  dimension_group: first_invoice {
    view_label: "Pipeline Timing"
    type: time
    description: "Date of the opportunity's first invoice, according to Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_INVOICE_DATE" ;;
  }

  dimension_group: opportunity_created {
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
    sql: ${TABLE}."OPPORTUNITY_CREATED_AT" ;;
  }

  dimension_group: first_demo {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_DEMO_DATE" ;;
  }

  dimension_group: sales_qualified {
    view_label: "Pipeline Timing"
    label: "Sales Qualified"
    type: time
    timeframes: [
      date,
      day_of_month,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension_group: pre_qualification {
    view_label: "Pipeline Timing"
    label: "First Pre Qualification"
    type: time
    description: "The date when the opportunity first entered the Pre Qualification stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PRE_QUALIFICATION_DATE" ;;
  }

  dimension_group: proposal_negotiation {
    view_label: "Pipeline Timing"
    label: "First Proposal/Negotiation"
    type: time
    description: "The date when the opportunity first entered the Proposal/Negotiation stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PROPOSAL_NEGOTIATION_DATE" ;;
  }

  dimension_group: onboarding {
    view_label: "Pipeline Timing"
    label: "First Onboarding"
    type: time
    description: "The date when the opportunity first entered the Onboarding stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ONBOARDING_DATE" ;;
  }

  dimension_group: mutual_agreement {
    view_label: "Pipeline Timing"
    label: "First Mutual Agreement"
    type: time
    description: "The date when the opportunity first entered the Mutual Agreement stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MUTUAL_AGREEMENT_DATE" ;;
  }

  dimension_group: evaluation {
    view_label: "Pipeline Timing"
    label: "First Evaluation"
    type: time
    description: "The date when the opportunity first entered the Evaluation stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EVALUATION_DATE" ;;
  }

  dimension_group: order_form_signed {
    label: "Opportunity Signed"
    view_label: "Quotes/Order Forms"
    type: time
    description: "The date when the opportunity was signed (Deal room status moved to WON)"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_form_signed_date ;;
  }

  dimension_group: order_form_start {
    view_label: "Quotes/Order Forms"
    type: time
    description: "Start Date on the Order Form."
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_form_start_date ;;
  }

  dimension_group: order_form_end {
    view_label: "Quotes/Order Forms"
    type: time
    description: "End Date on the Order Form."
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.order_form_end_date ;;
  }

  dimension_group: previous_auto_renewal_opt_out {
    view_label: "Quotes/Order Forms"
    type: time
    description: "For a renewal opportunity, this is auto renewal opt out date of the original opportunity.
This represents the latest date the client that the client can give Deel notice for not renewing their existing order form."
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.previous_auto_renewal_opt_out_date ;;
  }

  dimension_group: opted_out_of_auto_renewal {
    view_label: "Quotes/Order Forms"
    type: time
    description: "The date that the client gave notice to Deel for not auto-renewing their order form."
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opted_out_of_auto_renewal_date ;;
  }

  dimension_group: opportunity_won {
    label: "Opportunity Won"
    type: time
    description: "For order forms with deal_room_status = WON, the date that the order form was signed; for Closed Won opps without order forms, opportunity_close_date"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opportunity_won_date ;;
  }

  dimension_group: opportunity_decided {
    label: "Opportunity Decided"
    type: time
    description: "The date when the opportunity was decidedly won or lost, for Won opportunities the day the order form was signed, for lost the day the opportunity moved to the Closed Lost stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opportunity_decided_date ;;
  }

  dimension_group: first_quote_approval {
    type: time
    view_label: "Quotes/Order Forms"
    description: "Time when the quote was first approved"
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_QUOTE_APPROVAL_AT" ;;
  }

  dimension_group: last_quote_approval {
    type: time
    view_label: "Quotes/Order Forms"
    description: "Time when the quote was last approved (final approval)"
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_QUOTE_APPROVAL_AT" ;;
  }

  dimension_group: quote_created {
    type: time
    view_label: "Quotes/Order Forms"
    description: "Time when the quote was created"
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."QUOTE_CREATED_AT" ;;
  }

  dimension_group: quote_last_modified {
    type: time
    view_label: "Quotes/Order Forms"
    description: "Time when the quote was last modified"
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."QUOTE_LAST_MODIFIED_AT" ;;
  }

  dimension_group: opportunity_go_live {
    type: time
    label: "Go Live"
    description: "Time when the client is expected to be live on the opportunity's products"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."OPPORTUNITY_GO_LIVE_DATE" ;;
  }

  dimension_group: first_prepaid_billing_client_contract_created {
    view_label: "Quotes/Order Forms"
    type: time
    description: "First created date for a contract on the opportunity"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_prepaid_billing_client_contract_created_date ;;
  }

  dimension_group: first_prepaid_billing_client_contract_payment {
    view_label: "Quotes/Order Forms"
    type: time
    description: "First payment date for a contract on the opportunity"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_prepaid_billing_client_contract_payment_date ;;
  }

  dimension: forecasting_category {
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}."FORECASTING_CATEGORY" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    primary_key: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ value }}/view"
    }
  }

  dimension: superseded_opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.superseded_opportunity_id ;;
    description: "ID of the superseded opportunity, if any"
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
    }
  }

  dimension: opportunity_type {
    #hidden: yes
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
    description: "Opportunity Type in Salesforce."
  }

  dimension: renewal_type {
    type: string
    sql:  case when ${opportunity_type} in ('Sales Led Renewal', 'Auto-Renewal') then ${opportunity_type} end ;;
    description: "Populated when the opportunity type in Salesforce is Sales Led Renewal or Auto-Renewal."
  }

  dimension: opportunity_type_gtm {
    label: "Opportunity Type - GTM"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE_GTM" ;;
    description: "Type of opportunity according to the 2025 sales plan:
    - new_logo: The account associated with the opportunity had never generated revenue at the time the opportunity was created
    - returning_logo: The account has had revenue in the past, but not in the last 180 days prior to the opportunity being created
    - cross_sell: The account has had revenue in the last 180 days, but not on the same primary product as on the line item in question
    - expansion: The account had revenue on the same product in the last 180 days prior to the opportunity being created"
  }


  dimension: lifecycle_opportunity_type {
    hidden: yes
    type: string
    description: "The stage in the customer's lifecycle the opportunity falls under:
      - New Business: Opportunity Type is New Business
      - Expansion: All the opportunities' products have been present in an earlier Closed Won opp for the same account
      - Cross-Sell: The customer is adding on at least one product that was not part of any of their earlier Closed Won opportunities"
    sql: ${TABLE}.lifecycle_opportunity_type ;;
  }

  dimension: missing_product_features {
    hidden: yes
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."MISSING_PRODUCT_FEATURES" ;;
  }

  dimension: missing_product_features_detail {
    hidden: yes
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."MISSING_PRODUCT_FEATURES_DETAIL" ;;
  }

  dimension: quote_status {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_STATUS" ;;
  }

  dimension: quote_agreement_term {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_AGREEMENT_TERM" ;;
  }

  dimension: discount_justification {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."DISCOUNT_JUSTIFICATION" ;;
  }

  dimension: estimated_arr_category {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.estimated_arr_category ;;
  }

  dimension: discount_rationale {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."DISCOUNT_RATIONALE" ;;
  }

  dimension: deal_type {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."DEAL_TYPE" ;;
  }

  dimension: quote_payment_frequency {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_PAYMENT_FREQUENCY" ;;
  }

  dimension: quote_payment_term {
    hidden: yes
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_PAYMENT_TERM" ;;
  }

  dimension: loss_stage {
    hidden: yes
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."LOSS_STAGE" ;;
    description: "The stage in which an opportunity was in before Closed Lost"
  }

  dimension: num_days_since_last_stage_change {
    view_label: "Pipeline Timing"
    type: number
    label: "# Days Since Last Stage Change"
    description: "Number of days the opportunity has been in the current stage"
    sql: ${TABLE}."NUM_DAYS_SINCE_LAST_STAGE_CHANGE" ;;
  }

  dimension: opportunity_lead_source_category {
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}."OPPORTUNITY_LEAD_SOURCE_CATEGORY" ;;
  }

  dimension: opportunity_lead_source {
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}."OPPORTUNITY_LEAD_SOURCE" ;;
  }

  dimension: qualifying_source_type {
    group_label: "Source / Category"
    description: "This value is set by Rev Ops team. It uses qualifying_source_type_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."QUALIFYING_SOURCE_TYPE" ;;
  }

  dimension: has_opportunity_sdr_owner_id_at_sqo {
    group_label: "QSC Parameters"
    type: yesno
    description: "Indicates if the opportunity had an SDR owner assigned at the time of sales qualification."
    sql: ${TABLE}.has_opportunity_sdr_owner_id_at_sqo ;;
  }

  dimension: has_account_csm_manager_at_sqo {
    group_label: "QSC Parameters"
    type: yesno
    description: "Indicates if the account had an assigned CSM at the time of sales qualification."
    sql: ${TABLE}.has_account_csm_manager_at_sqo ;;
  }

  dimension: has_sdr_meaningful_connection {
    group_label: "QSC Parameters"
    type: yesno
    description: "Indicates if the opportunity had a meaningful SDR interaction within 60 days prior to MQL date of main POC."
    sql: ${TABLE}.has_sdr_meaningful_connection ;;
  }

  dimension: opportunity_created_by_role_group {
    group_label: "QSC Parameters"
    description: "Identifies the role group of the user who created the opportunity."
    type: string
    sql: ${TABLE}.opportunity_created_by_role_group ;;
  }

  dimension: marketing_qualified_reason_at_sqo {
    group_label: "QSC Parameters"
    description: "The specific MQL reason of the main POC at the time the opportunity sales qualified."
    type: string
    sql: ${TABLE}.marketing_qualified_reason_at_sqo ;;
  }

  dimension: marketing_qualified_date_at_sqo {
    group_label: "QSC Parameters"
    description: "The most recent date the main POC was marked as MQL at the time the opportunity sales qualified SQO."
    datatype: date
    sql: ${TABLE}.marketing_qualified_date_at_sqo ;;
  }

  dimension: has_mql_to_sqo_within_90d {
    group_label: "QSC Parameters"
    type: yesno
    description: "Indicates if the contact progressed from MQL to SQO status within 90 days."
    sql: ${TABLE}.has_mql_to_sqo_within_90d ;;
  }

  dimension: qualifying_horseman {
    group_label: "Source / Category"
    description: "Horseman (Marketing, AE, SDR, Partner or CS) that qualifies opportunity, based on qualifying_source_category"
    type: string
    sql: ${TABLE}.qualifying_horseman ;;
  }

  dimension: qualifying_source_category {
    group_label: "Source / Category"
    description: "This value is set by Rev Ops team. It uses qualifying_source_category_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."QUALIFYING_SOURCE_CATEGORY" ;;
  }

  dimension: partner_lead_source {
    hidden: yes
    group_label: "Source / Category"
    description: "This value is set by Partnerships team and it's also known as Partner Ref Code. It uses partner_lead_source_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."PARTNER_LEAD_SOURCE" ;;
  }

    dimension: winn_ai_champion {
    hidden: yes
    group_label: "MEDDICC"
    description: "Field enriched by WINN AI with the champion based on a call linked to the opportunity"
    type: string
    sql: ${TABLE}."WINN_AI_CHAMPION" ;;
  }

    dimension: winn_ai_economic_buyer {
    hidden: yes
    group_label: "MEDDICC"
    description: "Field enriched by WINN AI with the economic buyer based on a call linked to the opportunity"
    type: string
    sql: ${TABLE}."WINN_AI_ECONOMIC_BUYER" ;;
  }

    dimension: is_winn_ai {
    group_label: "MEDDICC"
    description: "Boolean Field to determine if the opp is being enriched by WINN.AI"
    type: yesno
    sql: ${TABLE}."IS_WINN_AI_OPP" ;;
  }

  dimension: deal_room_status {
    hidden: yes
    type: string
    sql: ${TABLE}."DEAL_ROOM_STATUS" ;;
  }

  dimension: ai_notes_closed_lost_reason_category {
    group_label: "Closed Won/Loss Reason"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_CLOSED_LOST_REASON_CATEGORY" ;;
  }

  dimension: ai_notes_closed_lost_summary {
    group_label: "Closed Won/Loss Reason"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_CLOSED_LOST_SUMMARY" ;;
  }

  dimension: ai_notes_competitor {
    group_label: "Closed Won/Loss Reason"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_COMPETITOR" ;;
  }

  dimension: ai_notes_prospects_pain_points {
    group_label: "Closed Won/Loss Reason"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_PROSPECTS_PAIN_POINTS" ;;
  }

  dimension: ai_notes_existing_systems {
    hidden: yes
    group_label: "Closed Won/Loss Reason"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_EXISTING_SYSTEMS" ;;
  }

  dimension: payspace_sale_type {
    hidden: yes
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}."PAYSPACE_SALE_TYPE" ;;
  }

  dimension: lost_reason {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: closed_won_reason {
    description: "The reason why the opportunity could won"
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."CLOSED_WON_REASON" ;;
  }

  dimension: closed_won_details {
    description: "The details of why we could won the opportunity"
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."CLOSED_WON_DETAILS" ;;
  }

  dimension: lost_sub_reason {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: loss_detail {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."LOSS_DETAIL" ;;
  }

  dimension: main_challenge {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."MAIN_CHALLENGE" ;;
  }

  dimension: main_value {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."MAIN_VALUE" ;;
  }

  dimension: competitor {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."COMPETITOR" ;;
  }

  dimension: competitor_detail {
    group_label: "Closed Won/Loss Reason"
    type: string
    sql: ${TABLE}."COMPETITOR_DETAIL" ;;
  }

  dimension: product_code_list {
    group_label: "Opportunity Products"
    description: "List of products that are related to opportunity"
    case_sensitive: no
    type: string
    sql: ${TABLE}."PRODUCT_CODE_LIST" ;;
  }

  dimension: is_multiple_product {
    group_label: "Opportunity Products"
    description: "True if the opportunity's line items have more than one primary product, excluding DHR"
    type: yesno
    sql: ${TABLE}."IS_MULTI_PRODUCT";;
  }

  dimension: is_credit_rollover_enabled {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if the order form includes the year-over-year credit rollover term, which allows unused credits to be rolled over into next year"
    type: yesno
    sql: ${TABLE}.is_credit_rollover_enabled;;
  }

  dimension: credit_rollover_percent_allowed {
    view_label: "Quotes/Order Forms"
    label: "% Rollover Allowed"
    type: number
    description: "Specifies the percentage of the yearly order form cost than can be rolled over into the next year"
    sql: ${TABLE}.credit_rollover_percent_allowed;;
    value_format_name: percent_0
  }

  dimension: late_renewal_dd_exception_days {
    view_label: "Quotes/Order Forms"
    label: "Late Renewal DD Exception Days"
    type: number
    description: "Number of days that Deal Desk is allowing an opportunity to be renewed after its deadline."
    sql: ${TABLE}.late_renewal_dd_exception_days;;
    value_format_name: decimal_0
  }

  dimension: auto_renewal_opt_out_days {
    view_label: "Quotes/Order Forms"
    type: number
    description: "Number of days of notice that the client must give to opt out of auto-renewing this contract."
    sql: ${TABLE}.auto_renewal_opt_out_days;;
    value_format_name: decimal_0
  }

 dimension: num_products {
    group_label: "Opportunity Products"
    label: "# Products"
    description: "Count number of products"
    type: number
    sql: ${TABLE}."NUM_PRODUCTS" ;;
  }


  dimension: eor_quantity {
    group_label: "Opportunity Products"
    label: "# EOR Contracts"
    description: "Count of EOR products related to opportunity"
    type: number
    sql: ${TABLE}."EOR_QUANTITY" ;;
  }

  dimension: ic_quantity {
    group_label: "Opportunity Products"
    label: "# IC Contracts"
    description: "Count of IC products related to opportunity"
    type: number
    sql: ${TABLE}."IC_QUANTITY" ;;
  }

  dimension: it_quantity {
    group_label: "Opportunity Products"
    label: "# IT Contracts"
    description: "Count of IT products related to opportunity"
    type: number
    sql: ${TABLE}."IT_QUANTITY" ;;
  }

  dimension: gp_quantity {
    group_label: "Opportunity Products"
    label: "# GP Contracts"
    description: "Count of GP products related to opportunity"
    type: number
    sql: ${TABLE}."GP_QUANTITY" ;;
  }

  dimension: cor_quantity {
    group_label: "Opportunity Products"
    label: "# COR Contracts"
    description: "Count of COR products related to opportunity"
    type: number
    sql: ${TABLE}."COR_QUANTITY" ;;
  }

  dimension: dhr_quantity {
    group_label: "Opportunity Products"
    label: "# DHR Contracts"
    description: "Count of DHR products related to opportunity"
    type: number
    sql: ${TABLE}."DHR_QUANTITY" ;;
  }

  dimension: eng_quantity {
    group_label: "Opportunity Products"
    label: "# Engage Products"
    description: "Count of Engage products related to opportunity"
    type: number
    sql: ${TABLE}."ENG_QUANTITY" ;;
  }

  dimension: peo_quantity {
    group_label: "Opportunity Products"
    label: "# PEO Products"
    description: "Count of PEO products related to opportunity"
    type: number
    sql: ${TABLE}."PEO_QUANTITY" ;;
  }

  dimension: quote_discount_d {
    label: "% Quote Discount"
    view_label: "Quotes/Order Forms"
    type: number
    sql: ${TABLE}."QUOTE_DISCOUNT" ;;
    value_format_name: percent_0
  }

  dimension: usp_quantity {
    group_label: "Opportunity Products"
    label: "# USP Products"
    description: "Count of USP products related to opportunity"
    type: number
    sql: ${TABLE}."USP_QUANTITY" ;;
  }

  dimension: mob_quantity {
    group_label: "Opportunity Products"
    label: "# MOB Products"
    description: "Count of MOB products related to opportunity"
    type: number
    sql: ${TABLE}."MOB_QUANTITY" ;;
  }

  dimension: opportunity_owner_id_opportunity_creation {
    label: "Opportunity Owner ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_owner_id {
    label: "Opportunity Owner ID - Current"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: deal_size {
    description: "Total Expected MRR for the opportunity"
    type: number
    sql:${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd
  }

  dimension: tcv_usd_d {
    label: "$ TCV"
    view_label: "Quotes/Order Forms"
    description: "Total expected revenue for the opportunity"
    type: number
    sql:${TABLE}.tcv_usd ;;
    value_format_name: usd
  }

  dimension: deal_size_tier {
    type: string
    sql: case when ${deal_size} < 500 then '< $500'
          when ${deal_size} < 1000 then '$500 - $1000'
          when ${deal_size} < 2000 then '$1000 - $2000'
          when ${deal_size} < 3000 then '$2000 - $3000'
          when ${deal_size} < 5000 then '$3000 - $5000'
          else '> $5000'
          end;;
  }

  dimension: opportunity_main_contact_id_opportunity_creation {
    label: "Opportunity Main Contact ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_MAIN_CONTACT_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_main_contact_id {
    label: "Opportunity Main Contact ID - Current"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_MAIN_CONTACT_ID" ;;
  }

  dimension: opportunity_sdr_owner_id_opportunity_creation {
    label: "Opportunity SDR Owner ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_sdr_owner_id {
    label: "Opportunity SDR Owner ID - Current"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_peo_solutions_consultant_id {
    label: "PEO Solutions Consultant ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PEO_SOLUTIONS_CONSULTANT_ID" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: mtd_close_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" )  ;;
  }

  dimension: mtd_created_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )  ;;
  }

  dimension: mtd_sales_qualified_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."SALES_QUALIFIED_DATE" )  ;;
  }

  dimension: metrics {
    group_label: "MEDDICC"
    description: "Quantifiable indicators that assess the value proposition of a solution. Metrics can be financial, time efficiency-related, or people-oriented"
    type: string
    sql: ${TABLE}."METRICS" ;;
  }

  dimension: economic_buyer {
    group_label: "MEDDICC"
    description: "Salesforce Contact ID for the individual with decision-making authority and budget control. This role is crucial for aligning sales efforts with the decision - maker’s needs and expectations."
    type: string
    sql: ${TABLE}."ECONOMIC_BUYER" ;;
    link: {
      label: "View Contact in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Contact/{{ value }}/view"
    }
  }

  dimension: decision_process {
    group_label: "MEDDICC"
    description: "Understanding how an organization makes and executes decisions, including the people involved, the timing, and the purpose. This also includes the paperwork process."
    type: string
    sql: ${TABLE}."DECISION_PROCESS" ;;
  }

  dimension: decision_criteria {
    group_label: "MEDDICC"
    description: "Involves evaluating vendors based on technical and business criteria. These criteria are usually linked to the pain points experienced by the client and the objectives they wish to achieve."
    type: string
    sql: ${TABLE}."DECISION_CRITERIA" ;;
  }

  dimension: identify_pain {
    group_label: "MEDDICC"
    description: "Three-step process involving identifying, indicating (quantifying), and implicating the pain. It focuses on understanding the client’s challenges and the impact of these challenges on their business."
    type: string
    sql: ${TABLE}."IDENTIFY_PAIN" ;;
  }

  dimension: champion {
    group_label: "MEDDICC"
    description: "Salesforce Contact ID identifying a stakeholder within the client’s organization who owns the pain and has influence, effectively advocating the solution internally."
    type: string
    sql: ${TABLE}."CHAMPION" ;;
    link: {
      label: "View Contact in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Contact/{{ value }}/view"
    }
  }

  dimension: champion_details {
    group_label: "MEDDICC"
    description: "Details about the opportunitiy champion"
    type: string
    sql: ${TABLE}."CHAMPION_DETAILS" ;;
  }

  dimension: partnership_sub_type {
    type: string
    sql: ${TABLE}.partnership_sub_type ;;
    description: "Sub-type of partnership associated with the opportunity"
  }

  dimension: loyalty_credits {
    hidden: yes
    description: "Loyalty credit on the opportunity's quote"
    view_label: "Quotes/Order Forms"
    type: number
    sql: ${TABLE}.loyalty_credits ;;
    value_format_name: usd
  }

  dimension: partner_credits {
    hidden: yes
    description: "Partner credit on the opportunity's quote"
    view_label: "Quotes/Order Forms"
    type: number
    sql: ${TABLE}.partner_credits ;;
    value_format_name: usd
  }

  dimension: billing_term {
    description: "Defines how the billing is set up: Annual upfront, Monthly upfront, Quarterly upfroint, Semi-Annual upfront or Monthly in Arrears"
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}.billing_term ;;
  }

  dimension: prepaid_billing_client_contract_ids {
    view_label: "Quotes/Order Forms"
    group_label: "IDs"
    label: "Prepaid Billing Client Contract IDs"
    description: "A string list of all contract ids and status on an order form"
    type: string
    sql: ${TABLE}.prepaid_billing_client_contract_ids ;;
  }

  dimension: prepaid_billing_organization_ids {
    view_label: "Quotes/Order Forms"
    group_label: "IDs"
    label: "Prepaid Billing Organization IDs"
    description: "A string list of all organization ids associated with the contract"
    type: string
    sql: ${TABLE}.prepaid_billing_organization_ids ;;
  }

  dimension: original_opportunity_id {
    view_label: "Quotes/Order Forms"
    group_label: "IDs"
    description: "The opportunity id of the superseded order form or renewed opportunity"
    type: string
    sql: ${TABLE}.original_opportunity_id ;;
  }

  dimension: has_valid_prepaid_billing_client_contract {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if there is an active contract on the opportunity"
    type: yesno
    sql: ${TABLE}.has_valid_prepaid_billing_client_contract ;;
  }

  dimension: has_prepaid_billing_client_contract {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if there is a prepaid billing client contract on the opportunity"
    type: yesno
    sql: ${TABLE}.has_prepaid_billing_client_contract ;;
  }

  dimension: is_won_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if the order form is won. Deal Type must be `Commmitted`, and at least one of the following must be true: (a) the deal room status is won or has a prepaid billing client contract created (b) a renewal opportunity referenced this opportunity as its renewed_opportunity_id, and is won or has a prepaid billing client contract created"
    type: yesno
    sql: ${TABLE}.is_won_order_form ;;
  }

  dimension: is_renewed_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if a renewal opportunity was won, and this opportunity is the renewed_opportunity_id."
    type: yesno
    sql: ${TABLE}.is_renewed_order_form ;;
  }

  dimension: is_valid_order_form_today {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "Order form is unsynced (meaning no contract in admin), or is synced with at least 1 valid contract"
    type: yesno
    sql: ${TABLE}.is_valid_order_form_today ;;
  }

  dimension: is_superseded_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if the order form was superseded"
    type: yesno
    sql: ${TABLE}.is_superseded_order_form ;;
  }

  dimension: is_superseding_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "True if this order form supersedes another order form"
    type: yesno
    sql: ${TABLE}.is_superseding_order_form ;;
  }

  dimension: is_active_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "`is_valid_order_form_today` is true, and current_date is between the order form start and end date"
    type: yesno
    sql: ${TABLE}.is_active_order_form ;;
  }

  dimension: is_active_or_signed_order_form {
    view_label: "Quotes/Order Forms"
    group_label: "Boolean Filters"
    description: "`is_valid_order_form_today` is true, and current_date is between the earlier date of signature date or start date and end date"
    type: yesno
    sql: ${TABLE}.is_active_or_signed_order_form ;;
  }

  dimension: renewed_opportunity_id {
    view_label: "Quotes/Order Forms"
    group_label: "IDs"
    description: "If this opportunity is_renewal, then it is the related_associated_opportunity_id."
    type: string
    sql: ${TABLE}.renewed_opportunity_id ;;
  }

   dimension: next_step {
    group_label: "MEDDICC"
    #view_label: "Salesforce Opportunities"
    description: "Next steps to be taken on the opportunity, defined by the sales rep."
    type: string
    sql: ${TABLE}.next_step ;;
  }

  dimension_group: medicc_last_updated {
    group_label: "MEDDICC"
    #view_label: "Salesforce Opportunities"
    label: "MEDDICC Last Update"
    type: time
    description: "The last date any of the MEDDICC fields was updated"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MEDICC_LAST_UPDATED" ;;
  }

  dimension_group: next_step {
    group_label: "MEDDICC"
    #view_label: "Salesforce Opportunities"
    label: "Next Step"
    type: time
    description: "The date of the next step"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."NEXT_STEP_DATE" ;;
  }

  dimension: is_meddic_1 {
    type: yesno
    sql:  ${winn_ai_champion} is not null
       OR ${winn_ai_economic_buyer} is not null
       OR ${identify_pain} is not null
       OR ${decision_criteria} is not null
       OR ${decision_process} is not null
       OR ${metrics} is not null;;
    description: "Check if at least one MEDDIC field is populated"
  }

  dimension: is_meddic_3 {
    type: yesno
    sql: (case when ${winn_ai_champion} is not null then 1 end +
      case when ${winn_ai_economic_buyer} is not null then 1 end +
      case when ${identify_pain} is not null then 1 end +
      case when ${decision_criteria} is not null then 1 end +
      case when ${decision_process} is not null then 1 end +
      case when ${metrics} is not null then 1 end) >= 3;;
    description: "Check if at least three MEDDIC field is populated"
  }

  dimension: in_quarter {
    type: string
    description: "In quarter is an opportunity that is created and closed within the same quarter"
    sql:  case when ${opportunity_created_quarter}=${opportunity_close_quarter}
    then 'In Quarter' else 'Not in Quarter' end ;;
  }

  dimension: aws_billing_id {
    group_label: "AWS Marketplace"
    description: "ID that can be linked to the Billing in AWS Marketplace."
    type: string
    sql: ${TABLE}."AWS_BILLING_ID";;
  }

  dimension: aws_offer_id {
    group_label: "AWS Marketplace"
    description: "ID that can be linked to the Offer in AWS Marketplace."
    type: string
    sql: ${TABLE}."AWS_OFFER_ID";;
  }

  dimension: aws_offer_status {
    group_label: "AWS Marketplace"
    description: "Status of the Offer in AWS Marketplace. Can Active or null"
    type: string
    sql: ${TABLE}."AWS_OFFER_STATUS";;
  }

  dimension: is_aws_marketplace {
    group_label: "AWS Marketplace"
    description: "Boolean to track if an opportunity is in AWS Marketplace"
    type: string
    sql: ${TABLE}."IS_AWS_MARKETPLACE";;
  }

  dimension: is_rfp_required {
    group_label: "RFP"
    description: "Boolean to track if an opportunity requires RFP."
    type: yesno
    sql: ${TABLE}.is_rfp_required;;
 }

  dimension: gp_forecast {
    group_label: "Overlay"
    description: "GP's version of Forecast Category"
    type: string
    sql: ${TABLE}.gp_forecast;;
  }

    dimension: gp_ae_comments {
    group_label: "Overlay"
    description: "GP AE's Comments/Next Steps"
    type: string
    sql: ${TABLE}.gp_ae_comments;;
  }

    dimension: deel_hr_forecast {
    group_label: "Overlay"
    description: "HR's version of Forecast Category"
    type: string
    sql: ${TABLE}.deel_hr_forecast;;
  }

    dimension: hr_ae_next_steps {
    group_label: "Overlay"
    description: "HR AE's Comments/Next Steps"
    type: string
    sql: ${TABLE}.hr_ae_next_steps;;
  }

    dimension: aligned_page {
    group_label: "Overlay"
    description: "Link to Aligned page"
    type: string
    sql: ${TABLE}.aligned_page;;
  }

    dimension: r_r_gp_to_obm_deck {
    group_label: "Overlay"
    description: "Link to GP to OBM Roles & Responsibilities Deck"
    type: string
    sql: ${TABLE}.r_r_gp_to_obm_deck;;
  }

    dimension: map_cp {
    group_label: "Overlay"
    description: "Link to MAP/CP"
    type: string
    sql: ${TABLE}.map_cp;;
  }



  ##########################
  #---DYNAMIC DIMENSIONS---#
  ##########################


  dimension: d_opportunity_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${opportunity_created_date})
        when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${opportunity_created_week})
        when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_created_month})
        when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_created_quarter})
      end ;;
  }

  dimension: d_opportunity_sales_qualified_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${sales_qualified_date})
        when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${sales_qualified_week})
        when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${sales_qualified_month})
        when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${sales_qualified_quarter})
      end ;;
  }

  dimension: d_opportunity_proposal_negotiation_date {
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${proposal_negotiation_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${proposal_negotiation_week})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${proposal_negotiation_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${proposal_negotiation_quarter})
        end ;;
  }

  dimension: d_opportunity_decided_date {
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${opportunity_decided_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${opportunity_decided_week})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_decided_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_decided_quarter})
        end ;;
  }

  dimension: d_opportunity_close_date {
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${opportunity_close_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${opportunity_close_week})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_close_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_close_quarter})
        end ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: num_opportunities {
    type: count
    label: "# Opportunity"
    description: "Count of Opportunities created"
    group_label: "Counts"
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities {
    type: count
    hidden: yes
    label: "# Closed Opportunity"
    description: "Count of Opportunities closed"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Close%"]
  }

  measure: num_decided_opportunities {
    type: count
    label: "# Decided Opportunity"
    description: "Count of Opportunities with a won/lost result"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_decided_date: "-NULL"]
  }

  measure: num_won_opportunities {
    type: count
    label: "# Won Opportunity"
    description: "Count of Opportunities with a Won order form"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_won_date: "-NULL"]
  }

  measure: num_closed_won_opportunities {
    type: count
    hidden: yes
    label: "# Closed Won Opportunity"
    description: "Count of Opportunities closed as Won"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes"]
  }

  measure: num_closed_won_opportunities_90d {
    type: count
    hidden: yes
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes",
      sqo_to_closed_date_diff_d: "<= 90"]
  }

  measure: num_closed_won_opportunities_30d {
    type: count
    hidden: yes
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes",
      sqo_to_closed_date_diff_d: "<= 30"]
  }

  measure: num_closed_lost_opportunities {
    type: count
    label: "# Lost Opportunity"
    description: "Count of Opportunities closed as Lost"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Closed Lost"]
  }

  measure: num_opportunities_mtd {
    type: count
    hidden: yes
    label: "# Opportunity MtD"
    description: "Count of Opportunities created, month to date"
    group_label: "Counts"
    filters: [mtd_created_flag: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities_mtd {
    type: count
    hidden: yes
    label: "# Closed Opportunity MtD"
    description: "Count of Opportunities closed, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      mtd_close_flag: "Yes",
      stage_name: "Close%"]
  }

  measure: num_closed_won_opportunities_mtd {
    type: count
    hidden: yes
    label: "# Closed Won Opportunity MtD"
    description: "Count of Opportunities closed as Won, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes",
      mtd_close_flag: "Yes",
      stage_name: "Closed Won"]
  }

  measure: num_sales_qualified_opportunities {
    type: count
    label: "# SQO"
    description: "Count of sales qualified Opportunities"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      sales_qualified_date: "-NULL"
      ]
  }

  measure: num_sales_qualified_opportunities_mtd {
    type: count
    hidden: yes
    label: "# SQO MtD"
    description: "Count of sales qualified Opportunities, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      sales_qualified_date: "-NULL",
      mtd_sales_qualified_flag: "Yes"
    ]
  }

  measure: num_eor_contracts {
    group_label: "Counts"
    label: "# EOR Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."EOR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_ic_contracts {
    group_label: "Counts"
    label: "# IC Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."IC_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_it_contracts {
    group_label: "Counts"
    label: "# IT Contracts"
    type: sum
    #description: "The total number of expected ITs, given for each opportunity at creation time"
    sql: ${TABLE}."IT_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_gp_contracts {
    group_label: "Counts"
    label: "# GP Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."GP_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_cor_contracts {
    group_label: "Counts"
    label: "# COR Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."COR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_dhr_contracts {
    group_label: "Counts"
    label: "# DHR Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."DHR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_eng_contracts {
    group_label: "Counts"
    label: "# ENG Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."ENG_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_peo_contracts {
    group_label: "Counts"
    label: "# PEO Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."PEO_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_usp_contracts {
    group_label: "Counts"
    label: "# USP Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."USP_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: num_mob_contracts {
    group_label: "Counts"
    label: "# MOB Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."MOB_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: avg_sales_cycle_days {
    view_label: "Pipeline Timing"
    description: "Average Number of days between Opp Created Date and Opp Closed Date "
    type: average
    #precision: 2
    value_format: "#.##"
    sql: ${sales_cycle_days} ;;
    drill_fields: [drill_set*]
  }

  measure: win_ratio {
    label: "Win Ratio %"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_won_opportunities} / nullif(${num_decided_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: sales_qualified_to_closed_won {
    label: "% Sales Qualified > Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won_opportunities} / nullif(${num_sales_qualified_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: sales_qualified_to_closed_won_30d {
    label: "% Sales Qualified > Closed Won - 30d"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won_opportunities_30d} / nullif(${num_sales_qualified_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: sales_qualified_to_closed_won_90d {
    label: "% Sales Qualified > Closed Won - 90d"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won_opportunities_90d} / nullif(${num_sales_qualified_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: expected_mrr {
    label: "Expected MRR $"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql:${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: expected_mrr_new_logo {
    type: sum
    label: "$ Expected MRR - New Logo"
    group_label: "MRR / ARR / Forecasts"
    sql: ${TABLE}."EXPECTED_MRR" ;;
    filters: [
      opportunity_type_gtm: "new_logo"
    ]
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: expected_mrr_cross_sell {
    type: sum
    label: "$ Expected MRR - Cross-Sell"
    group_label: "MRR / ARR / Forecasts"
    sql: ${TABLE}."EXPECTED_MRR" ;;
    filters: [
      opportunity_type_gtm: "cross_sell"
    ]
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: num_sqo_new_logo {
    label: "# SQO - New Logo"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [salesforce_opportunities.sales_qualified_date: "-NULL",
      opportunity_type_gtm: "new_logo"
    ]
    description: "Count of sales qualified new logo opportunities"
    drill_fields: [drill_set*]
  }

  measure: num_sqo_cross_sell {
    label: "# SQO - Cross-Sell"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [salesforce_opportunities.sales_qualified_date: "-NULL",
      opportunity_type_gtm: "cross_sell"
    ]
    description: "Count of sales qualified cross-sell opportunities"
    drill_fields: [drill_set*]
  }

  measure: tcv_usd {
    label: "$ TCV"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql:${TABLE}.tcv_usd ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }


  measure: expected_arr {
    label: "Expected ARR $"
    description: "'Expected MRR $' * 12"
    group_label: "MRR / ARR / Forecasts"
    type: number
    sql: ${expected_mrr}*12;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: mrr_per_sqo {
    label: "MRR per SQO"
    group_label: "MRR / ARR / Forecasts"
    type: number
    sql:${expected_mrr} / nullif(${num_sales_qualified_opportunities}, 0)   ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr_generated {
    label: "Pipeline ARR Generated $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_GENERATED" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: pipeline_arr_open{
    label: "Pipeline ARR $ Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_OPEN" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: closed_won_arr_forecast{
    label: "Closed Won ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: closed_lost_arr_forecast{
    label: "Closed Lost ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Lost opportunities"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_LOST_ARR_FORECAST" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: realized_revenue {
    label: "Realized Revenue $"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."REALIZED_REVENUE" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: estimated_sqo_arr_forecast {
    label: "Estimated ARR Forecast $"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: arr_fulfillment_ratio {
    label: "ARR Fulfillment %"
    group_label: "MRR / ARR / Forecasts"
    type: number
    sql: 1.0 * ${realized_revenue} / nullif(${closed_won_arr_forecast}, 0) ;;
    value_format_name: percent_1
  }

  measure: avg_closed_won_arr_forecast{
    label: "Average ARR Forecast $"
    group_label: "MRR / ARR / Forecasts"
    type: number
    sql: 1.0 * ${closed_won_arr_forecast} / nullif(${num_closed_won_opportunities}, 0) ;;
    value_format_name: usd_0
  }

  set: drill_set {
    fields: [opportunity_name, stage_name, deal_type, quote_status, tcv_usd, expected_mrr,
             opportunity_owner_name, opportunity_owner_region, opportunity_owner_sub_region, opportunity_owner_segment, opportunity_owner_sub_segment,
             opportunity_owner_id, opportunity_sdr_owner_id,
             opportunity_created_date, first_demo_date, sales_qualified_date, opportunity_close_date, opportunity_won_date]
  }

  measure: d_closed_won {
    hidden: yes
    type: number
    group_label: "Dynamic Measures"
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_opportunities_mtd}
      {% else %}
        ${num_closed_won_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }


  measure: d_created_opps {
    hidden: yes
    type: number
    group_label: "Dynamic Measures"
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_opportunities_mtd}
      {% else %}
        ${num_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }



  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: opportunity_rollup {
    group_label: "Parameters"
    hidden: yes
    type: string
    allowed_value: {label: "Sales Leader" value: "SalesLeader"}
    allowed_value: {label: "Region" value: "Region"}
    allowed_value: {label: "Segment" value: "Segment"}
  }

  parameter: sdr_rollup {
    group_label: "Parameters"
    hidden: yes
    type: string
    allowed_value: {label: "Sales Leader" value: "SalesLeader"}
    allowed_value: {label: "Region" value: "Region"}
    allowed_value: {label: "Segment" value: "Segment"}
  }

  parameter: metric_aggregation_level {
    hidden: yes
    group_label: "Parameters"
    type: unquoted
    allowed_value: {label: "Full Month" value: "TotalMonth"}
    allowed_value: {label: "Month to Date" value: "MTD"}
  }

  parameter: period_component {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

  ############################
  #--FUNNEL STEPS DATE DIFF--#
  ############################

  dimension: sqo_to_closed_date_diff_d {
    hidden: yes
    type: number
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
  }

  measure: creation_to_sqo_date_diff {
    view_label: "Pipeline Timing"
    label: "Opp Creation to SQO day diff"
    description: "Average number of days between Opportunity Creation and Sales Qualified Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${opportunity_created_date}, ${sales_qualified_date}) ;;
  }

  measure: sqo_to_closed_date_diff {
    view_label: "Pipeline Timing"
    label: "SQO to Opp Closed day diff"
    description: "Average number of days between Sales Qualified and Opportunity Close Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
  }

  set: opportunities_dimensions {
    fields: [
      account_id,
      is_won,
      is_no_show,
      is_order_form,
      opportunity_close_raw,
      opportunity_close_date,
      opportunity_close_week,
      opportunity_close_month,
      opportunity_close_quarter,
      opportunity_close_year,
      opportunity_decided_date,
      opportunity_decided_week,
      opportunity_decided_month,
      opportunity_decided_quarter,
      opportunity_decided_year,
      first_invoice_date,
      first_invoice_week,
      first_invoice_month,
      first_invoice_quarter,
      first_invoice_year,
      opportunity_created_raw,
      opportunity_created_date,
      opportunity_created_week,
      opportunity_created_month,
      opportunity_created_quarter,
      opportunity_created_year,
      first_demo_date,
      first_demo_week,
      first_demo_month,
      first_demo_quarter,
      first_demo_year,
      sales_qualified_date,
      sales_qualified_week,
      sales_qualified_month,
      sales_qualified_quarter,
      sales_qualified_year,
      pre_qualification_date,
      pre_qualification_week,
      pre_qualification_month,
      pre_qualification_quarter,
      pre_qualification_year,
      proposal_negotiation_date,
      proposal_negotiation_week,
      proposal_negotiation_month,
      proposal_negotiation_quarter,
      proposal_negotiation_year,
      onboarding_date,
      onboarding_week,
      onboarding_month,
      onboarding_quarter,
      onboarding_year,
      mutual_agreement_date,
      mutual_agreement_week,
      mutual_agreement_month,
      mutual_agreement_quarter,
      mutual_agreement_year,
      evaluation_date,
      evaluation_week,
      evaluation_month,
      evaluation_quarter,
      evaluation_year,
      opportunity_won_date,
      opportunity_won_week,
      opportunity_won_month,
      opportunity_won_quarter,
      opportunity_won_year,
      order_form_start_date,
      order_form_start_day_of_month,
      order_form_start_week,
      order_form_start_month,
      order_form_start_quarter,
      order_form_start_year,
      order_form_end_date,
      order_form_end_day_of_month,
      order_form_end_week,
      order_form_end_month,
      order_form_end_quarter,
      order_form_end_year,
      forecasting_category,
      opportunity_id,
      opportunity_name,
      opportunity_type,
      loss_stage,
      num_days_since_last_stage_change,
      opportunity_lead_source_category,
      opportunity_lead_source,
      qualifying_source_type,
      qualifying_horseman,
      qualifying_source_category,
      partner_lead_source,
      qualifying_horseman,
      deal_room_status,
      lost_reason,
      lost_sub_reason,
      loss_detail,
      main_challenge,
      main_value,
      competitor,
      competitor_detail,
      product_code_list,
      is_multiple_product,
      num_products,
      eor_quantity,
      ic_quantity,
      it_quantity,
      gp_quantity,
      cor_quantity,
      dhr_quantity,
      opportunity_owner_id_opportunity_creation,
      opportunity_owner_id,
      deal_size,
      deal_size_tier,
      opportunity_main_contact_id_opportunity_creation,
      opportunity_sdr_owner_id_opportunity_creation,
      opportunity_sdr_owner_id,
      stage_name,
      mtd_close_flag,
      mtd_created_flag,
      mtd_sales_qualified_flag,
      missing_product_features,
      missing_product_features_detail,
      quote_status,
      quote_agreement_term,
      discount_justification,
      discount_rationale,
      deal_type,
      quote_payment_frequency,
      quote_payment_term,
      lifecycle_opportunity_type,
      opportunity_peo_solutions_consultant_id,
      metrics,
      economic_buyer,
      decision_process,
      decision_criteria,
      identify_pain,
      champion,
      champion_details,
      medicc_last_updated_date,
      next_step_date,
      closed_won_reason,
      closed_won_details,
      loyalty_credits,
      partner_credits,
      partnership_sub_type,
      in_quarter,
      is_opportunity_won,
      d_opportunity_sales_qualified_date,
      d_opportunity_proposal_negotiation_date,
      d_opportunity_decided_date,
      d_opportunity_close_date,
      period_component,
      is_aws_marketplace,
      next_step,
      gp_forecast,
      gp_ae_comments,
      deel_hr_forecast,
      hr_ae_next_steps,
      aligned_page,
      r_r_gp_to_obm_deck,
      map_cp
    ]
  }

  set: opportunities_dimensions_attribution {
    fields: [
      account_id,
      is_won,
      is_no_show,
      is_order_form,
      opportunity_close_raw,
      opportunity_close_date,
      opportunity_close_week,
      opportunity_close_month,
      opportunity_close_quarter,
      opportunity_close_year,
      opportunity_decided_date,
      opportunity_decided_week,
      opportunity_decided_month,
      opportunity_decided_quarter,
      opportunity_decided_year,
      opportunity_created_raw,
      opportunity_created_date,
      opportunity_created_week,
      opportunity_created_month,
      opportunity_created_quarter,
      opportunity_created_year,
      forecasting_category,
      opportunity_id,
      opportunity_name,
      opportunity_type,
      loss_stage,
      num_days_since_last_stage_change,
      opportunity_lead_source_category,
      opportunity_lead_source,
      qualifying_source_type,
      qualifying_horseman,
      qualifying_source_category,
      partner_lead_source,
      qualifying_horseman,
      deal_room_status,
      lost_reason,
      lost_sub_reason,
      loss_detail,
      main_challenge,
      main_value,
      competitor,
      competitor_detail,
      product_code_list,
      is_multiple_product,
      num_products,
      eor_quantity,
      ic_quantity,
      it_quantity,
      gp_quantity,
      cor_quantity,
      dhr_quantity,
      opportunity_owner_id_opportunity_creation,
      opportunity_owner_id,
      deal_size,
      deal_size_tier,
      opportunity_main_contact_id_opportunity_creation,
      opportunity_sdr_owner_id_opportunity_creation,
      opportunity_sdr_owner_id,
      stage_name,
      mtd_close_flag,
      mtd_created_flag,
      mtd_sales_qualified_flag,
      missing_product_features,
      missing_product_features_detail,
      quote_status,
      quote_agreement_term,
      discount_justification,
      discount_rationale,
      deal_type,
      quote_payment_frequency,
      quote_payment_term,
      lifecycle_opportunity_type,
      opportunity_peo_solutions_consultant_id,
      opportunity_hr_solutions_consultant_id,
      metrics,
      economic_buyer,
      decision_process,
      decision_criteria,
      identify_pain,
      champion,
      champion_details,
      medicc_last_updated_date,
      next_step_date,
      closed_won_reason,
      closed_won_details,
      is_aws_marketplace,
      next_step,
      gp_forecast,
      gp_ae_comments,
      deel_hr_forecast,
      hr_ae_next_steps,
      aligned_page,
      r_r_gp_to_obm_deck,
      map_cp
      ]
  }

}
