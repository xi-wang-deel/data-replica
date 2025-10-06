view: salesforce_prospects {
  view_label: "Prospects"
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_prospects
    -- if prod -- analytics.salesforce.salesforce_prospects
    ;;

  dimension: prospect_company {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY" ;;
  }

  dimension: prospect_company_size {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_SIZE" ;;
  }

  dimension: prospect_frontier_score {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_FRONTIER_SCORE" ;;
  }

  dimension: prospect_sdr_owner_id {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_SDR_OWNER_ID" ;;
  }

  dimension: prospect_company_size_segment {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: lead_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
    link: {
      label: "View Lead in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Lead/{{ value }}/view"
    }
  }

  dimension: contact_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
    link: {
      label: "View Contact in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Contact/{{ value }}/view"
    }
  }

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: prospect_email_id {
    group_label: "IDs"
    hidden: yes
    type: string
    sql: ${TABLE}."PROSPECT_EMAIL_ID" ;;
  }

  dimension: hashed_email_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.hashed_email_id ;;
  }

  dimension: prospect_qualifying_sdr_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.prospect_qualifying_sdr_id ;;
  }

  dimension: prospect_country_name {
    map_layer_name: countries
    type: string
    sql: ${TABLE}."PROSPECT_COUNTRY_NAME" ;;
  }

  dimension: prospect_region_tier {
    type: string
    hidden: yes
    sql: ${dim_country.region_tier} ;;
  }

  dimension: prospect_subregion {
    type: string
    hidden: yes
    sql: ${dim_country.subregion} ;;
  }

  dimension: prospect_deel_region {
    type: string
    hidden: yes
    sql: ${dim_country.deel_region} ;;
  }

  dimension: hubspot_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}."HUBSPOT_ID" ;;
  }

  dimension: products_of_interest {
    type: string
    sql: ${TABLE}."PRODUCTS_OF_INTEREST" ;;
  }

  dimension: prospect_company_industry {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_INDUSTRY" ;;
  }

  dimension: is_no_show {
    group_label: "Status"
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
  }

  dimension: is_email_valid {
    group_label: "Prospect Email Details"
    type: yesno
    sql: ${TABLE}."IS_EMAIL_VALID" ;;
  }

  dimension: email_validation_detail {
    group_label: "Prospect Email Details"
    type: string
    sql: ${TABLE}."EMAIL_VALIDATION_DETAIL" ;;
  }

  dimension: prospect_email {
    type: string
    group_label: "Prospect Email Details"
    sql: ${TABLE}.prospect_email ;;
    description: "Prospect email address"
    required_access_grants: [can_access_pii_data]
  }


  dimension: lead_source {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: lead_source_assets {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_ASSETS" ;;
  }

  dimension: lead_source_category {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_CATEGORY" ;;
  }

  dimension: prospect_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_OWNER_ID" ;;
  }

  dimension: partner_lead_source {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."PARTNER_LEAD_SOURCE" ;;
  }

  dimension: prospect_id {
    group_label: "IDs"
    primary_key: yes
    type: string
    sql: ${TABLE}."PROSPECT_ID" ;;
  }

  dimension: prospect_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."PROSPECT_STATUS" ;;
  }

  dimension: prospect_status_details {
    group_label: "Status"
    type: string
    sql: ${TABLE}."PROSPECT_STATUS_DETAILS" ;;
  }

  dimension: prospect_sub_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."PROSPECT_SUB_STATUS" ;;
  }

  dimension: prospect_title {
    hidden: yes
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."PROSPECT_TITLE" ;;
  }

  dimension: prospect_company_website {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_WEBSITE" ;;
  }

  dimension: opportunity_type {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: opportunity_id {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: is_won {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: has_completed_demo {
    type: yesno
    sql: ${TABLE}."NUM_COMPLETED_DEMOS" > 0 ;;
  }

  dimension: has_scheduled_demo {
    type: yesno
    sql: ${TABLE}."NUM_SCHEDULED_DEMOS" > 0 ;;
  }

  dimension: prospect_email_domain {
    type: string
    group_label: "Prospect Email Details"
    sql: SPLIT_PART(${TABLE}."PROSPECT_EMAIL", '@', 2) ;;
  }

  dimension: mql_reason {
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."MQL_REASON" ;;
  }

  dimension: mql_reason_details {
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."MQL_REASON_DETAILS" ;;
  }

  dimension: is_demandbase_lifecycle_abm_account {
    group_label: "Acccount Details"
    description: "Boolean (Yes / No) to identify Salesforce Account IDs, which are being targeted by lifecycle marketing using Demandbase."
    type: yesno
    sql:  ${TABLE}."IS_DEMANDBASE_LIFECYCLE_ABM_ACCOUNT";;
  }

  dimension: is_lifecycle_abm_senior_contact {
    group_label: "Prospect Details"
    description: "Boolean (Yes / No) to identify whether or not a contact is considered 'senior' from a lifecycle marketing abm perspective"
    type: yesno
    sql: LOWER(${TABLE}."PROSPECT_TITLE") REGEXP '.*(ceo|cfo|director|vp|manager|chief|coo|chairman|founder|cto|lead|head).*' ;;
  }

  dimension: bda_account_status {
    type: string
    description: "BDA Status defining if the account is qualified or disqualified "
    sql: ${TABLE}."BDA_ACCOUNT_STATUS" ;;
  }

  dimension: meeting_type_booked {
    type: string
    description: "Meeting type that prospect booked on our website - it is stamped by Chilipiper/Cal.com widgets"
    sql: ${TABLE}."MEETING_TYPE_BOOKED" ;;
  }

  dimension: demo_booking_status {
    type: string
    description: "Status of demo booked on our website - it is stamped by Cal.com widgets"
    sql: ${TABLE}."DEMO_BOOKING_STATUS" ;;
  }

  dimension: marketing_program {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "The program the marketing campaign belongs to."
    sql: ${TABLE}.marketing_program ;;
  }

  dimension: marketing_team {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "The team owning the budget for the campaign, e.g. Paid"
    sql: ${TABLE}.marketing_team ;;
  }

  dimension: utm_source {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Source of a contact in Salesforce"
    sql: ${TABLE}.utm_source ;;
  }

  dimension: utm_medium {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Medium of a contact in Salesforce"
    sql: ${TABLE}.utm_medium ;;
  }

  dimension: utm_campaign {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Campaign of a contact in Salesforce"
    sql: ${TABLE}.utm_campaign ;;
  }

  dimension: utm_content {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Content of a contact in Salesforce"
    sql: ${TABLE}.utm_content ;;
  }

  dimension: utm_term {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Term of a contact in Salesforce"
    sql: ${TABLE}.utm_term ;;
  }

  dimension: utm_place {
    type: string
    group_label: "Traffic Source - DO NOT USE FOR ANALYSIS"
    description: "UTM Place of a contact in Salesforce"
    sql: ${TABLE}.utm_place ;;
  }

  dimension: prospect_lifecycle_type {
    type: string
    group_label: "Prospect Details"
    description: "Indicates whether the prospect is classified as `new` or `existing`. A prospect is considered `existing` if their account generated revenue within the 6 months preceding the prospect's creation; otherwise, they are classified as `new`."
    sql: ${TABLE}.prospect_lifecycle_status ;;
  }


  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: prospect_created {
    type: time
    timeframes: [raw, time, hour_of_day, date, day_of_week, day_of_month, week, month, quarter, year]
    sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
  }

  dimension_group: lead_created {
    hidden: yes
    type: time
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."LEAD_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: contact_created {
    hidden: yes
    type: time
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."CONTACT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: marketing_qualified {
    type: time
    hidden: yes
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_ready {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SALES_READY_DATE" ;;
  }

  dimension_group: sales_working {
    type: time
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_demo_occurred {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_DEMO_OCCURRED_DATE" ;;
  }

  dimension_group: last_activity {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_ACTIVITY_DATE" ;;
  }

  dimension_group: nurtured {
    type: time
    hidden: yes
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."NURTURED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opportunity_created {
    description: "The time the prospect's furthest advanced opportunity was created"
    type: time
    timeframes: [raw, time, date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."OPPORTUNITY_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_qualified {
    description: "The time the prospect's furthest advanced opportunity reached Sales Qualified status, if it did"
    hidden: yes
    type: time
    timeframes: [date, day_of_month, week, month, quarter, year]
    sql: CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: close {
    description: "The date when the prospect's furthest advanced opportunity was closed"
    hidden: yes
    type: time
    timeframes: [date,day_of_month,week,month,quarter,year]
    sql: CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: closed_won {
    description: "The first time an opportunity of the prospect was Closed Won"
    hidden: yes
    type: time
    timeframes: [raw,time,date,day_of_month,week,month,quarter,year]
    sql: CAST(${TABLE}."CLOSED_WON_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: mtd_prospect_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."PROSPECT_CREATED_AT" )  ;;
  }

  dimension: mtd_mql_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) )  ;;
  }

  dimension: mtd_srl_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."SALES_READY_DATE" AS TIMESTAMP_NTZ) )  ;;
  }

  dimension: mtd_swl_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) )  ;;
  }

  dimension: mtd_demo_occurred_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."FIRST_DEMO_OCCURRED_DATE" AS TIMESTAMP_NTZ) )  ;;
  }

  ################
  #--Date Dimensions--#
  ################

  dimension: mtd_flag_prospect_created_date  {
    group_label: "Date Flags"
    label: "Flag: Is MTD (Prospect Created Date)"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.prospect_created_at)  ;;
  }

  dimension: mtd_flag_sales_ready_date  {
    group_label: "Date Flags"
    label: "Flag: Is MTD (Sales Ready Date)"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.sales_ready_date)  ;;
  }

  dimension: mtd_flag_demo_occurred_date  {
    group_label: "Date Flags"
    label: "Flag: Is MTD (Demo Date)"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.first_demo_occurred_date)  ;;
  }

  dimension: weekday_flag_prospect_created_date  {
    group_label: "Date Flags"
    label: "Flag: Is Weekday (Prospect Created Date)"
    type: yesno
    sql: ${prospect_created_day_of_week} not in ('Saturday','Sunday');;
  }

  ##########################
  #---DYNAMIC DIMENSIONS---#
  ##########################

  dimension: d_prospect_created_date {
    group_label: "Dynamic Dimension"
    type: date
    sql:
       case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}.prospect_created_at)
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}.prospect_created_at)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.prospect_created_at)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.prospect_created_at)
      end ;;
  }

  dimension: d_mql_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Date' then  to_char(${marketing_qualified_date})
        when {% parameter salesforce_prospects.period_component %} = 'Week' then  to_char(${marketing_qualified_week})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${marketing_qualified_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${marketing_qualified_quarter})
      end ;;
  }

  dimension: d_swl_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Date' then  to_char(${sales_working_date})
        when {% parameter salesforce_prospects.period_component %} = 'Week' then  to_char(${sales_working_week})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${sales_working_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${sales_working_quarter})
      end ;;
  }

  dimension: d_srl_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Date' then  to_char(${sales_ready_date})
        when {% parameter salesforce_prospects.period_component %} = 'Week' then  to_char(${sales_ready_week})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${sales_ready_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${sales_ready_quarter})
      end ;;
  }

  dimension: d_first_demo_occurred_date {
    group_label: "Dynamic Dimension"
    type: date
    sql:
        case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}.first_demo_occurred_date)
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}.first_demo_occurred_date)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.first_demo_occurred_date)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.first_demo_occurred_date)
      end ;;
  }

  dimension: dynamic_geo_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic Geo grouping. It will be updated with Geo Component parameter (Deel Region / Sub Region / Region Tier / Country)."
    sql:
      case
        when {% parameter geo_component %} = 'deel_region' then ${prospect_deel_region}
        when {% parameter geo_component %} = 'sub_region' then ${prospect_subregion}
        when {% parameter geo_component %} = 'region_tier' then ${prospect_region_tier}
        when {% parameter geo_component %} = 'country' then ${prospect_country_name}
      end ;;
  }

  dimension: dynamic_utm_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter (Marketing Program / Traffic Source)."
    sql:
      case
        when {% parameter utm_component %} = 'marketing_program' then ${marketing_program}
        when {% parameter utm_component %} = 'traffic_source' then ${utm_source}
      end ;;
  }


  ################
  #---MEASURES---#
  ################

  measure: num_prospects {
    type: count
    label: "# Prospect"
    description: "Count of Prospect created"
    drill_fields: [drill_set*]
  }

  measure: num_prospects_mtd {
    type: count
    label: "# Prospect MtD"
    description: "Number of prospects month to date"
    filters: [mtd_prospect_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified {
    type: count
    label: "# MQL"
    description: "Number of prospects that have at some point become marketing qualified"
    filters: [
      marketing_qualified_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified_mtd {
    type: count
    label: "# MQL MtD"
    description: "Number of prospects that have at some point become marketing qualified, month to date"
    filters: [
      marketing_qualified_date: "-NULL",
      mtd_mql_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_ready {
    type: count
    label: "# SRL"
    description: "Number of prospects that are qualified to be sales ready, based on lead scoring"
    filters: [
      sales_ready_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_ready_mtd {
    type: count
    label: "# SRL MtD"
    description: "Number of prospects that are qualified to be sales ready, based on lead scoring, month to date"
    filters: [
      sales_ready_date: "-NULL",
      mtd_srl_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working {
    type: count
    label: "# SWL"
    description: "Number of prospects that have at some point had status Sales Working"
    filters: [
      sales_working_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working_mtd {
    type: count
    label: "# SWL MtD"
    description: "Number of prospects that have at some point had status Sales Working, month to date"
    filters: [
      sales_working_date: "-NULL",
      mtd_swl_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_occurred {
    type: count
    label: "# Demo Occurred"
    description: "Number of prospects that have had a demo occurred"
    filters: [
      first_demo_occurred_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_occurred_mtd {
    type: count
    label: "# Demo Occurred MtD"
    description: "Number of prospects that have had a demo occurred, month to date"
    filters: [
      first_demo_occurred_date: "-NULL",
      mtd_demo_occurred_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_completed {
    type: count
    label: "# Demo Completed"
    description: "Number of prospects that have completed a demo"
    filters: [
      first_demo_occurred_date: "before today",
      is_no_show: "No"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_nurtured {
    type: count
    label: "# Nurtured"
    description: "Number of prospects that have entered Nurtured status"
    filters: [
      nurtured_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_converted_to_opp {
    label: "# Converted to Opp"
    description: "Number of prospects that have an opportunity associated in Salesforce"
    type: count
    filters: [
      opportunity_created_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified {
    label: "# SQO"
    description: "Number of prospects that have been sales qualified"
    type: count
    filters: [
      sales_qualified_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_closed_won {
    label: "# Closed Won"
    description: "Number of prospects that have an opportunity with stage name = 'Closed Won' in Salesforce"
    type: count
    filters: [
      closed_won_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  # Ratios

  measure: created_to_mql {
    label: "% Prospects Created to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_marketing_qualified} / nullif(${num_prospects}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: mql_to_sales_working {
    label: "% MQL to Sales Working"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_working} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: sales_working_to_demo_completed {
    label: "% Sales Working to Demo Completed"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_demo_completed} / nullif(${num_sales_working}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: created_to_demo_completed {
    label: "% Prospects Created to Demo Completed"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_demo_completed} / nullif(${num_prospects}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: demo_completed_to_sqo {
    label: "% Demo Completed to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_qualified} / nullif(${num_demo_completed}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: sqo_to_closed_won {
    label: "% SQO to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won} / nullif(${num_sales_qualified}, 0) ;;
    value_format_name: percent_2
    drill_fields: [drill_set*]
  }

  measure: avg_hours_mql_to_swl {
    description: "Average time in hours between a prospect being Marketing Qualified until they get status Sales Working"
    group_label: "Timing"
    type: average
    sql: datediff('hours', ${marketing_qualified_raw}, ${sales_working_raw}) ;;
    value_format_name: decimal_1
  }

  set: drill_set {
    fields: [
      lead_id,
      contact_id,
      hubspot_id,
      prospect_company,
      prospect_created_time,
      marketing_qualified_time,
      first_demo_occurred_date,
      sales_working_time,
      first_demo_occurred_date,
      marketing_team,
      marketing_program,
      utm_medium,
      utm_source,
      tmp_marketing_campaigns.campaign_name,
      tmp_marketing_campaigns.paid_pl_grouping
    ]
  }


  ########################
  #---DYNAMIC MEASURES---#
  ########################

  measure: d_prospects_count {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_mql_count {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_swl_count {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_demo_occurred_count {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_occurred_mtd}
      {% else %}
        ${num_demo_occurred}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: metric_aggregation_level {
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

  parameter: geo_component {
    group_label: "Parameters"
    description: "Selection of geo breakdown"
    type: string
    allowed_value: {label: "Deel Region" value: "deel_region"}
    allowed_value: {label: "Sub Region" value: "sub_region"}
    allowed_value: {label: "Region Tier" value: "region_tier"}
    allowed_value: {label: "Country" value: "country"}
    default_value: "Deel Region"
  }

  parameter: utm_component {
    group_label: "Parameters"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Marketing Program" value: "marketing_program"}
    allowed_value: {label: "Traffic Source" value: "traffic_source"}
    default_value: "Marketing Program"
  }


  ############################
  #--FUNNEL STEPS DATE DIFF--#
  ############################

  measure: mql_to_swl_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "MQL to SWL day diff"
    description: "Average number of days between Marketing Qualified Date and Sales Working Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${marketing_qualified_date}, ${sales_working_date}) ;;
  }

  measure: swl_to_sqo_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "SWL to SQO day diff"
    description: "Average number of days between Sales Working Date and Sales Qualified Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_working_date}, ${sales_qualified_date}) ;;
  }

  measure: sqo_to_closed_won_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "SQO to Closed Won day diff"
    description: "Average number of days between Sales Qualified Date and Close Won Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${closed_won_date}) ;;
  }

  set: prospect_dims {
    fields: [
      sales_ready_date,
      sales_ready_month,
      sales_ready_week,
      sales_ready_quarter,
      sales_ready_year,
      first_demo_occurred_date,
      first_demo_occurred_month,
      first_demo_occurred_week,
      first_demo_occurred_quarter,
      first_demo_occurred_year,
      marketing_qualified_date,
      marketing_qualified_month,
      marketing_qualified_week,
      marketing_qualified_quarter,
      marketing_qualified_year,
      sales_working_date,
      sales_working_month,
      sales_working_week,
      sales_working_quarter,
      sales_working_year,
      mql_reason,
      prospect_company,
      prospect_company_industry,
      prospect_company_size,
      prospect_company_size_segment,
      lead_id,
      contact_id,
      account_id,
      lead_source_category,
      lead_source,
      lead_source_assets,
      lead_source_details,
      partner_lead_source,
      prospect_company_website,
      prospect_country_name,
      prospect_status,
      prospect_status_details,
      prospect_sdr_owner_id,
      is_won
    ]
  }
}
