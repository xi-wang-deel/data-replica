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

  dimension: is_won {
    hidden: yes
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: has_syncing_quote {
    view_label: "Quotes/Order Forms"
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

  dimension: has_quote {
    view_label: "Quotes/Order Forms"
    type: yesno
    sql: ${TABLE}.has_quote ;;
    description: "True if the opportunity is connected to a quote"
  }

  dimension: has_approved_quote {
    view_label: "Quotes/Order Forms"
    type: yesno
    sql: ${TABLE}.has_approved_quote ;;
    description: "True if the opportunity is connected to a quote with final approval status = APPROVED in Dealhub"
  }

  dimension: has_auto_approved_quote {
    view_label: "Quotes/Order Forms"
    type: yesno
    sql: ${TABLE}.has_auto_approved_quote ;;
    description: "True if the opportunity is connected to a quote with final approval status = APPROVED in Dealhub where comment contains 'automatically approved'"
  }

  dimension_group: opportunity_close {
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
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension_group: qualified_meeting {
    view_label: "Pipeline Timing"
    description: "Qualified meeting date, it is filled with sqo date if opp is sqo but missing qualified meeting date"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: COALESCE(${TABLE}."QUALIFIED_MEETING_DATE", ${TABLE}."SALES_QUALIFIED_DATE") ;;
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

  dimension_group: opportunity_signed {
    label: "Opportunity Signed"
    type: time
    description: "The date when the opportunity was signed: first onboarding date, if blank, opportunity close date"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: COALESCE(${TABLE}."ONBOARDING_DATE" , ${TABLE}."OPPORTUNITY_CLOSE_DATE" ) ;;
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

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
    }
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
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
    type: string
    description: "The stage in the customer's lifecycle the opportunity falls under:
      - New Business: Opportunity Type is New Business
      - Expansion: All the opportunities' products have been present in an earlier Closed Won opp for the same account
      - Cross-Sell: The customer is adding on at least one product that was not part of any of their earlier Closed Won opportunities"
    sql: ${TABLE}.lifecycle_opportunity_type ;;
  }

  dimension: quote_number {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_NUMBER" ;;
  }

  dimension: quote_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."QUOTE_ID" ;;
  }

  dimension: quote_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."QUOTE_OWNER_ID" ;;
  }

  dimension: missing_product_features {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MISSING_PRODUCT_FEATURES" ;;
  }

  dimension: missing_product_features_detail {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MISSING_PRODUCT_FEATURES_DETAIL" ;;
  }

  dimension: quote_status {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_STATUS" ;;
  }

  dimension: final_quote_approval_status {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."FINAL_QUOTE_APPROVAL_STATUS" ;;
  }

  dimension: first_quote_approver {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."FIRST_QUOTE_APPROVER" ;;
  }

  dimension: last_quote_approver {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."LAST_QUOTE_APPROVER" ;;
  }

  dimension: first_quote_approval_reason {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."FIRST_QUOTE_APPROVAL_REASON" ;;
  }

  dimension: last_quote_approval_reason {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."LAST_QUOTE_APPROVAL_REASON" ;;
  }

  dimension: auto_approver {
    view_label: "Quotes/Order Forms"
    description: "Quote comment contains: This quote was automatically approved by a senior manager. Quote was approved by X"
    type: string
    sql: ${TABLE}."AUTO_APPROVER" ;;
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

  dimension: discount_rationale {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."DISCOUNT_RATIONALE" ;;
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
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
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}."QUOTE_PAYMENT_TERM" ;;
  }

  dimension: loss_stage {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOSS_STAGE" ;;
    description: "The stage in which an opportunity was in before Closed Lost"
  }

  dimension: num_days_since_last_stage_change {
    group_label: "Pipeline Timing"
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

  dimension: qualifying_horseman {
    group_label: "Source / Category"
    description: "Horseman (Marketing, AE, SDR or Partner) that qualifies opportunity, based on qualifying_source_category"
    type: string
    sql: ${TABLE}.qualifying_horseman ;;
  }

  dimension: qualifying_horsemen {
    hidden: yes
    group_label: "Source / Category"
    description: "Horsemen (marketing, ae, sdr or partner) that qualifies opportunity, based on qualifying_source_category"
    type: string
    sql: case when ${qualifying_source_category} in ('Inbound Marketing', 'Inbound Marketing Direct', 'Inbound Product', 'Inbound-Marketing Direct', 'Inbound-Product', 'Marketing Direct') then 'Marketing'
             when ${qualifying_source_category} in ('Outbound AE', 'Outbound-AE') then 'Outbound AE'
             when ${qualifying_source_category} in ('Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo with Evidence', 'Inbound Partner Influenced', 'Inbound-Marketing Influenced', 'Inbound Marketing Influenced Demo', 'Inbound-Marketing Influenced Demo with Evidence', 'Outbound SDR', 'Outbound-SDR') then 'Outbound SDR'
             when ${qualifying_source_category} in ('Inbound Partner', 'Inbound-Partner') then 'Partner'
        else 'Other' end;;
  }

  dimension: qualifying_source_category {
    group_label: "Source / Category"
    description: "This value is set by Rev Ops team. It uses qualifying_source_category_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."QUALIFYING_SOURCE_CATEGORY" ;;
  }

  dimension: qualifying_source_category_cleaned {
    group_label: "Source / Category"
    description: "This value is set by Rev Ops team. It uses qualifying_source_category_c field on opportunity object of salesforce"
    type: string
    sql: case when ${qualifying_source_category} in ('Inbound Marketing', 'Inbound Marketing Direct', 'Inbound-Marketing Direct', 'Marketing Direct') then 'Inbound Marketing Direct'
             when ${qualifying_source_category} in ('Inbound Product', 'Inbound-Product') then 'Inbound Product'
             when ${qualifying_source_category} in ('Outbound AE', 'Outbound-AE') then 'Outbound AE'
             when ${qualifying_source_category} in ('Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo with Evidence', 'Inbound-Marketing Influenced', 'Inbound-Marketing Influenced Demo with Evidence') then 'Inbound Marketing Influenced'
             when ${qualifying_source_category} in ('Inbound Marketing Influenced Demo') then 'Inbound Marketing Influenced Demo'
             when ${qualifying_source_category} in ('Inbound Partner Influenced') then 'Inbound Partner Influenced'
             when ${qualifying_source_category} in ('Outbound SDR', 'Outbound-SDR') then 'Outbound SDR'
             when ${qualifying_source_category} in ('Inbound Partner', 'Inbound-Partner') then 'Inbound Partner'
             when ${qualifying_source_category} in ('Outbound GWC') then 'Outbound GWC'
             when ${qualifying_source_category} in ('Existing Business') then 'Existing Business'
        else 'Other' end ;;
  }

  dimension: partner_lead_source {
    group_label: "Source / Category"
    description: "This value is set by Partnerships team and it's also known as Partner Ref Code. It uses partner_lead_source_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."PARTNER_LEAD_SOURCE" ;;
  }

  dimension: deal_room_status {
    type: string
    sql: ${TABLE}."DEAL_ROOM_STATUS" ;;
  }

  dimension: ai_notes_closed_lost_reason_category {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_CLOSED_LOST_REASON_CATEGORY" ;;
  }

  dimension: ai_notes_closed_lost_summary {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_CLOSED_LOST_SUMMARY" ;;
  }

  dimension: ai_notes_competitor {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_COMPETITOR" ;;
  }

  dimension: ai_notes_pricing_specifics {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_PRICING_SPECIFICS" ;;
  }

  dimension: ai_notes_prospects_pain_points {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_PROSPECTS_PAIN_POINTS" ;;
  }

  dimension: ai_notes_existing_systems {
    group_label: "Loss Reason/Details"
    description: "AI notes about loss reason"
    type: string
    sql: ${TABLE}."AI_NOTES_EXISTING_SYSTEMS" ;;
  }

  dimension: payspace_sale_type {
    group_label: "Source / Category"
    type: string
    sql: ${TABLE}."PAYSPACE_SALE_TYPE" ;;
  }

  dimension: lost_reason {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: closed_won_reason {
    description: "The reason why the opportunity could won"
    type: string
    sql: ${TABLE}."CLOSED_WON_REASON" ;;
  }

  dimension: closed_won_details {
    description: "The details of why we could won the opportunity"
    type: string
    sql: ${TABLE}."CLOSED_WON_DETAILS" ;;
  }

  dimension: is_created_from_prospect {
    group_label: "Boolean Filters"
    type: yesno
    sql: ${TABLE}."IS_CREATED_FROM_PROSPECT" ;;
  }

  dimension: lost_sub_reason {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: loss_detail {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOSS_DETAIL" ;;
  }

  dimension: main_challenge {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MAIN_CHALLENGE" ;;
  }

  dimension: main_value {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MAIN_VALUE" ;;
  }

  dimension: competitor {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."COMPETITOR" ;;
  }

  dimension: competitor_detail {
    group_label: "Loss Reason/Details"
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

  dimension: num_products {
    group_label: "Opportunity Products"
    description: "Number of primary products in total on all the opportunity's line items, excluding DHR"
    case_sensitive: no
    type: number
    sql: ${TABLE}."NUM_PRODUCTS" ;;
  }

  dimension: is_multiple_product {
    group_label: "Opportunity Products"
    description: "True if the opportunity's line items have more than one primary product, excluding DHR"
    type: yesno
    sql: ${TABLE}."IS_MULTI_PRODUCT";;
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

  dimension: shd_quantity {
    group_label: "Opportunity Products"
    label: "# SHD Contracts"
    description: "Count of SHD products related to opportunity"
    type: number
    sql: ${TABLE}."SHD_QUANTITY" ;;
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
    group_label: "MRR / ARR / Forecasts"
    description: "Total Expected MRR for the opportunity"
    type: number
    sql:${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd
  }

  dimension: deal_size_tier {
    type: string
    group_label: "MRR / ARR / Forecasts"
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

  dimension_group: sales_cycle{
    type: duration
    hidden: yes
    intervals: [day]
    sql_start: to_date(${TABLE}."OPPORTUNITY_CREATED_AT")  ;;
    sql_end: ${TABLE}."OPPORTUNITY_CLOSE_DATE";;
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

  dimension: mtd_qualified_meeting_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', COALESCE(${TABLE}."SALES_QUALIFIED_DATE", ${TABLE}."QUALIFIED_MEETING_DATE") )  ;;
  }

  dimension: discovery_sheet {
    description: "Link to the Pre-Sale: Global Payroll Discovery Sheet"
    type: string
    sql: ${TABLE}."DISCOVERY_SHEET" ;;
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

  dimension: competitor_list_closed_won {
    group_label: "MEDDICC"
    description: "Name of the competitor we won the opportunity"
    type: string
    sql: ${TABLE}."COMPETITOR_LIST_CLOSED_WON" ;;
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

  dimension: next_step_details {
    group_label: "MEDDICC"
    description: "Details about the next step required in the opportunity"
    type: string
    sql: ${TABLE}."NEXT_STEP" ;;
  }

  dimension_group: medicc_last_updated {
    group_label: "MEDDICC Dates"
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
    group_label: "MEDDICC Dates"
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


  ##########################
  #---DYNAMIC DIMENSIONS---#
  ##########################


  dimension: d_opportunity_created_date {
    hidden: yes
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
    hidden: yes
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${sales_qualified_date})
        when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${sales_qualified_week})
        when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${sales_qualified_month})
        when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${sales_qualified_quarter})
      end ;;
  }

  dimension: d_opportunity_close_date {
    hidden: yes
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${opportunity_close_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${opportunity_close_week})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_close_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_close_quarter})
        end ;;
  }

  dimension: d_qualified_meeting_date {
    group_label: "Dynamic Dimensions"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Date' then  to_char(${qualified_meeting_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Week' then  to_char(${qualified_meeting_week})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${qualified_meeting_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${qualified_meeting_quarter})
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
    label: "# Closed Opportunity"
    description: "Count of Opportunities closed"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Close%"]
  }

  measure: num_closed_won_opportunities {
    type: count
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
    label: "# Closed Lost Opportunity"
    description: "Count of Opportunities closed as Lost"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Closed Lost"]
  }

  measure: num_opportunities_mtd {
    type: count
    label: "# Opportunity MtD"
    description: "Count of Opportunities created, month to date"
    group_label: "Counts"
    filters: [mtd_created_flag: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities_mtd {
    type: count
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
    label: "# SQO MtD"
    description: "Count of sales qualified Opportunities, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      sales_qualified_date: "-NULL",
      mtd_sales_qualified_flag: "Yes"
    ]
  }

  measure: num_qualified_meeting_opportunities {
    type: count
    label: "# QM"
    description: "Count of qualified meeting opportunities"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      qualified_meeting_date: "-NULL"
    ]
  }

  measure: num_qualified_meeting_opportunities_mtd {
    type: count
    label: "# QM MtD"
    description: "Count of qualified meeting opportunities, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      qualified_meeting_date: "-NULL",
      mtd_qualified_meeting_flag: "Yes"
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

  measure: num_shd_contracts {
    group_label: "Counts"
    label: "# SHD Contracts"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."SHD_QUANTITY" ;;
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

  measure: sum_ic_product_mtd {
    hidden: yes
    group_label: "Counts"
    label: "Sum of IC Products MtD"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )
      then ${TABLE}."IC_QUANTITY" end ;;
    drill_fields: [drill_set*]
  }

  measure: sum_eor_product {
    group_label: "Counts"
    hidden: yes
    type: sum
    label: "# EOR Products"
    #description: "The total number of expected EORs, given for each opportunity at creation time"
    sql: ${TABLE}."EOR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: sum_ic_product {
    group_label: "Counts"
    hidden: yes
    type: sum
    label: "# IC Products"
    #description: "The total number of expected EORs, given for each opportunity at creation time"
    sql: ${TABLE}."EOR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: sum_eor_product_mtd {
    hidden: yes
    group_label: "Counts"
    label: "Sum of EOR Products MtD"
    type: sum
    #description: "The total number of expected EORs, given for each opportunity at creation time"
    sql: case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )
      then ${TABLE}."EOR_QUANTITY" end ;;
    drill_fields: [drill_set*]
  }

  measure: avg_sales_cycle_days {
    group_label: "Averages"
    description: "Average Number of days between Opp Created Date and Opp Closed Date "
    type: average
    #precision: 2
    value_format: "#.##"
    sql: ${days_sales_cycle} ;;
    drill_fields: [drill_set*]
  }

  measure: avg_sales_cycle_days_mtd {
    group_label: "Averages"
    description: "Average Number of days between Opp Created Date and Opp Closed Date Month to Date"
    type: average
    #precision: 2
    value_format: "#.##"
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" )
            then ${days_sales_cycle} end ;;
    drill_fields: [drill_set*]
  }

  measure: num_opportunities_created_from_prospects {
    label: "# Opps Created From Prospect"
    group_label: "Counts"
    type: count
    filters: [is_created_from_prospect: "Yes"]
  }

  measure: num_opportunities_created_from_scratch {
    label: "# Opps Created From Scratch"
    group_label: "Counts"
    type: count
    filters: [is_created_from_prospect: "No"]
  }

  measure: perc_created_from_prospects {
    label: "% Opps Created From Prospect"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_created_from_prospects} / nullif(${num_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_created_from_scratch {
    label: "% Opps Created From Scratch"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_created_from_scratch} / nullif(${num_opportunities}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: win_ratio {
    label: "Win Ratio %"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won_opportunities} / nullif(${num_closed_opportunities}, 0) ;;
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
  }

  measure: expected_arr {
    label: "Expected ARR $"
    description: "'Expected MRR $' * 12"
    group_label: "MRR / ARR / Forecasts"
    type: number
    sql: ${expected_mrr}*12;;
    value_format_name: usd_0
  }

  measure: mrr_per_sqo {
    label: "MRR per SQO"
    group_label: "MRR per SQO"
    type: number
    sql:${expected_mrr} / nullif(${num_sales_qualified_opportunities}, 0)   ;;
    value_format_name: usd_0
  }


  measure: quote_discount {
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."QUOTE_DISCOUNT" ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr_generated {
    label: "Pipeline ARR Generated $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_GENERATED" ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr_open{
    label: "Pipeline ARR $ Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_OPEN" ;;
    value_format_name: usd_0
  }

  measure: closed_won_arr_forecast{
    label: "Closed Won ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: closed_lost_arr_forecast{
    label: "Closed Lost ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Lost opportunities"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_LOST_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: realized_revenue {
    label: "Realized Revenue $"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."REALIZED_REVENUE" ;;
    value_format_name: usd_0
  }

  measure: estimated_sqo_arr_forecast {
    label: "Estimated ARR Forecast $"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    group_label: "MRR / ARR / Forecasts"
    type: sum
    sql: ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
    value_format_name: usd_0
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
    fields: [opportunity_name, opportunity_created_date, first_demo_date, qualified_meeting_date, sales_qualified_date, opportunity_close_date, stage_name, expected_mrr, opportunity_owner_id, opportunity_sdr_owner_id]
  }


  ########################
  #---DYNAMIC MEASURES---#
  ########################


  measure: d_avg_sales_cycle_days {
    hidden: yes
    type: average
    group_label: "Dynamic Measures"
    value_format: "#.##"
    sql:
     {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE") then ${days_sales_cycle}
        end
      {% else %}
        ${days_sales_cycle}
      {% endif %};;
    drill_fields: [opportunity_name, opportunity_created_date, opportunity_close_date, days_sales_cycle, stage_name, opportunity_owner_id]
  }

  measure: d_closed {
    hidden: yes
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_opportunities_mtd}
      {% else %}
        ${num_closed_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_sqo {
    hidden: yes
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_opportunities_mtd}
      {% else %}
        ${num_sales_qualified_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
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

  measure: d_avg_IC_product {
    hidden: yes
    type: average
    group_label: "Dynamic Measures"
    value_format_name: decimal_1
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" ) then ${TABLE}."IC_QUANTITY"
        end
      {% else %}
        ${TABLE}."IC_QUANTITY"
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_avg_EOR_product {
    hidden: yes
    type: average
    group_label: "Dynamic Measures"
    value_format_name: decimal_1
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" ) then ${TABLE}."EOR_QUANTITY"
        end
      {% else %}
        ${TABLE}."EOR_QUANTITY"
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
    group_label: "Funnel Steps Date Diffs"
    label: "Opp Creation to SQO day diff"
    description: "Average number of days between Opportunity Creation and Sales Qualified Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${opportunity_created_date}, ${sales_qualified_date}) ;;
  }

  measure: sqo_to_closed_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "SQO to Opp Closed day diff"
    description: "Average number of days between Sales Qualified and Opportunity Close Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
  }

  measure: avg_first_quote_approval_time_hours {
    view_label: "Quotes/Order Forms"
    label: "Avg First Approval Time - Hours"
    value_format_name: decimal_1
    type: average
    sql: datediff('hours', ${quote_created_raw}, ${first_quote_approval_raw}) ;;
  }

  measure: avg_final_quote_approval_time_hours {
    view_label: "Quotes/Order Forms"
    label: "Avg Final Approval Time - Hours"
    value_format_name: decimal_1
    type: average
    sql: datediff('hours', ${quote_created_raw}, ${last_quote_approval_raw}) ;;
  }

  measure: num_quotes {
    view_label: "Quotes/Order Forms"
    label: "# Quotes"
    type: count
    filters: [
      quote_id: "-NULL"
    ]
  }

  measure: num_approved_quotes {
    view_label: "Quotes/Order Forms"
    label: "# Approved Quotes"
    type: count
    filters: [
      final_quote_approval_status: "APPROVED"
    ]
  }

  measure: num_rejected_quotes {
    view_label: "Quotes/Order Forms"
    label: "# Rejected Quotes"
    type: count
    filters: [
      final_quote_approval_status: "REJECTED"
    ]
  }

  measure: num_waiting_quotes {
    view_label: "Quotes/Order Forms"
    label: "# Waiting Quotes"
    type: count
    filters: [
      final_quote_approval_status: "WAITING"
    ]
  }

  measure: quote_approval_rate {
    view_label: "Quotes/Order Forms"
    label: "% Quote Approval Rate"
    type: number
    value_format_name: percent_1
    sql: 1.0 * ${num_approved_quotes} / nullif(coalesce(${num_approved_quotes}, 0) + coalesce(${num_rejected_quotes}, 0), 0) ;;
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
      qualified_meeting_date,
      qualified_meeting_week,
      qualified_meeting_month,
      qualified_meeting_quarter,
      qualified_meeting_year,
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
      opportunity_signed_date,
      opportunity_signed_week,
      opportunity_signed_month,
      opportunity_signed_quarter,
      opportunity_signed_year,
      forecasting_category,
      opportunity_id,
      opportunity_name,
      opportunity_type,
      loss_stage,
      num_days_since_last_stage_change,
      opportunity_lead_source_category,
      opportunity_lead_source,
      qualifying_source_type,
      qualifying_horsemen,
      qualifying_source_category,
      qualifying_source_category_cleaned,
      partner_lead_source,
      qualifying_horsemen,
      deal_room_status,
      lost_reason,
      is_created_from_prospect,
      lost_sub_reason,
      loss_detail,
      main_challenge,
      main_value,
      competitor,
      competitor_detail,
      product_code_list,
      num_products,
      is_multiple_product,
      eor_quantity,
      ic_quantity,
      it_quantity,
      gp_quantity,
      shd_quantity,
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
      quote_number,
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
      discovery_sheet,
      metrics,
      economic_buyer,
      decision_process,
      decision_criteria,
      identify_pain,
      competitor_list_closed_won,
      champion,
      champion_details,
      next_step_details,
      medicc_last_updated_date,
      next_step_date,
      closed_won_reason,
      closed_won_details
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
      qualifying_horsemen,
      qualifying_source_category,
      qualifying_source_category_cleaned,
      partner_lead_source,
      qualifying_horsemen,
      deal_room_status,
      lost_reason,
      is_created_from_prospect,
      lost_sub_reason,
      loss_detail,
      main_challenge,
      main_value,
      competitor,
      competitor_detail,
      product_code_list,
      num_products,
      is_multiple_product,
      eor_quantity,
      ic_quantity,
      it_quantity,
      gp_quantity,
      shd_quantity,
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
      quote_number,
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
      discovery_sheet,
      metrics,
      economic_buyer,
      decision_process,
      decision_criteria,
      identify_pain,
      competitor_list_closed_won,
      champion,
      champion_details,
      next_step_details,
      medicc_last_updated_date,
      next_step_date,
      closed_won_reason,
      closed_won_details
      ]
  }

}
