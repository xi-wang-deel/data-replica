view: salesforce_prospects {
  view_label: "Prospects"
  sql_table_name: "DBT_MARKETING"."SALESFORCE_PROSPECTS"
    ;;

  dimension: company {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY" ;;
  }

  dimension: company_size {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_SIZE" ;;
  }

  dimension: contact_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: organization_id {
    group_label: "IDs"
    description: "DEEL_COMPANY_ID_C on Account in Salesforce"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: account_id {
    group_label: "IDs"
    description: "Based on the opportunity connected to each prospect if one exists, null otherwise"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}."PROSPECT_COUNTRY_NAME" ;;
  }

  # dimension: email {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."EMAIL" ;;
  # }

  dimension: hubspot_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}."HUBSPOT_ID" ;;
  }

  dimension: inbound_product_interest {
    type: string
    sql: ${TABLE}."INBOUND_PRODUCT_INTEREST" ;;
  }

  dimension: industry {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: is_no_show {
    group_label: "Status"
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
  }

  dimension: lead_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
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

  dimension: lead_source_type {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_TYPE" ;;
  }

  # dimension: name {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."NAME" ;;
  # }

  dimension: owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: partner_lead_source {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."PARTNER_LEAD_SOURCE" ;;
  }

  # dimension: phone {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."PHONE" ;;
  # }

  dimension: prospect_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_ID" ;;
  }

  dimension: status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: status_details {
    group_label: "Status"
    type: string
    sql: ${TABLE}."STATUS_DETAILS" ;;
  }

  dimension: sub_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."SUB_STATUS" ;;
  }

  dimension: title {
    hidden: yes
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: website {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: opportunity_type {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: is_won {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: lost_reason {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: lost_sub_reason {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_owner_name {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_title {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TITLE" ;;
  }

  dimension: opportunity_owner_country {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_owner_segment {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_team {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TEAM" ;;
  }

  dimension: opportunity_owner_sales_lead {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_sdr_owner_id {
    group_label: "SDR Owner Details"
    label: "SDR Owner ID"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner_name {
    group_label: "SDR Owner Details"
    label: "SDR Owner Name"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner_title {
    group_label: "SDR Owner Details"
    label: "SDR Owner Title"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TITLE" ;;
  }

  # dimension: opportunity_sdr_owner_manager {
  #   group_label: "SDR Owner Details"
  #   label: "SDR Owner Manager"
  #   type: string
  #   sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_MANAGER" ;;
  # }

  dimension: opportunity_sdr_owner_country {
    group_label: "SDR Owner Details"
    label: "SDR Owner Country"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_sdr_owner_segment {
    group_label: "SDR Owner Details"
    label: "SDR Owner Segment"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_sdr_owner_team {
    group_label: "SDR Owner Details"
    label: "SDR Owner Team"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TEAM" ;;
  }

  dimension: opportunity_sdr_owner_sales_lead {
    group_label: "SDR Owner Details"
    label: "SDR Owner Sales Lead"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SALES_LEAD" ;;
  }

  dimension: has_completed_demo {
    type: yesno
    sql: ${TABLE}."NUM_COMPLETED_DEMOS" > 0 ;;
  }

  dimension: has_scheduled_demo {
    type: yesno
    sql: ${TABLE}."NUM_SCHEDULED_DEMOS" > 0 ;;
  }

  dimension: num_expected_ic {
    group_label: "Opportunity Expected Values"
    label: "Total # Expected IC"
    description: "The total number of expected ICs, given for each opportunity at creation time"
    type: number
    sql: ${TABLE}."NUM_EXPECTED_IC" ;;
  }

  dimension: num_expected_EOR {
    group_label: "Opportunity Expected Values"
    label: "Total # Expected EOR"
    description: "The total number of expected EORs, given for each opportunity at creation time"
    type: number
    sql: ${TABLE}."NUM_EXPECTED_EOR" ;;
  }

  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: prospect_created {
    view_label: "Milestones"
    type: time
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
    sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
  }

  dimension_group: lead_created {
    hidden: yes
    view_label: "Milestones"
    type: time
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
    sql: CAST(${TABLE}."LEAD_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: contact_created {
    hidden: yes
    type: time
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
    sql: CAST(${TABLE}."CONTACT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: marketing_engaged {
    view_label: "Milestones"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MARKETING_ENGAGED_DATE" ;;
  }

  dimension_group: marketing_qualified {
    view_label: "Milestones"
    type: time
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
    sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_working {
    view_label: "Milestones"
    type: time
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
    sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_demo {
    view_label: "Milestones"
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

  dimension_group: nurtured {
    view_label: "Milestones"
    type: time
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
    sql: CAST(${TABLE}."NURTURED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opportunity_created {
    view_label: "Milestones"
    description: "The time the prospect's furthest advanced opportunity was created"
    type: time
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
    sql: CAST(${TABLE}."OPPORTUNITY_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_qualified {
    view_label: "Milestones"
    description: "The time the prospect's furthest advanced opportunity reached Sales Qualified status, if it did"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: close {
    view_label: "Milestones"
    description: "The date when the prospect's furthest advanced opportunity was closed"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: closed_won {
    view_label: "Milestones"
    description: "The first time an opportunity of the prospect was Closed Won"
    type: time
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

  dimension: mtd_swl_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) )  ;;
  }

  ##########################
  #---DYNAMIC DIMENSIONS---#
  ##########################

  dimension: d_propect_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Day' then  to_char(${prospect_created_date})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${prospect_created_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${prospect_created_quarter})
      end ;;
  }

  dimension: d_mql_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Day' then  to_char(${marketing_qualified_date})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${marketing_qualified_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${marketing_qualified_quarter})
      end ;;
  }

  dimension: d_swl_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_prospects.period_component %} = 'Day' then  to_char(${sales_working_date})
        when {% parameter salesforce_prospects.period_component %} = 'Month' then to_char(${sales_working_month})
        when {% parameter salesforce_prospects.period_component %} = 'Quarter' then to_char(${sales_working_quarter})
      end ;;
  }



  ################
  #---MEASURES---#
  ################

  measure: num_prospects {
    type: count
    label: "# Prospects"
    description: "Number of prospects"
    drill_fields: [drill_set*]
  }

  measure: num_prospects_mtd {
    type: count
    label: "# Prospects MTD"
    description: "Number of prospects month to date"
    filters: [mtd_prospect_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_engaged {
    type: count
    label: "# Marketing Engaged"
    description: "Number of prospects that have at some point become marketing engaged"
    filters: [
      marketing_engaged_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified {
    type: count
    label: "# Marketing Qualified"
    description: "Number of prospects that have at some point become marketing qualified"
    filters: [
      marketing_qualified_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified_mtd {
    type: count
    label: "# Marketing Qualified MTD"
    description: "Number of prospects that have at some point become marketing qualified, month to date"
    filters: [
      marketing_qualified_date: "-NULL",
      mtd_mql_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working {
    type: count
    label: "# Sales Working"
    description: "Number of prospects that have at some point had status Sales Working"
    filters: [
      sales_working_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working_mtd {
    type: count
    label: "# Sales Working MTD"
    description: "Number of prospects that have at some point had status Sales Working, month to date"
    filters: [
      sales_working_date: "-NULL",
      mtd_swl_flag: "yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_booked {
    type: count
    label: "# Demo Booked"
    description: "Number of prospects that have had a demo booked"
    filters: [
      first_demo_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_completed {
    type: count
    label: "# Demo Completed"
    description: "Number of prospects that have completed a demo"
    filters: [
      first_demo_date: "before today",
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

  # measure: num_completed_demos {
  #   description: "The total number of demos completed"
  #   label: "Total # Demos Completed"
  #   group_label: "Demos"
  #   type: sum
  #   sql: ${TABLE}."NUM_COMPLETED_DEMOS" ;;
  # }

  # measure: num_scheduled_demos {
  #   description: "The total number of demos completed"
  #   label: "Total # Demos Scheduled"
  #   group_label: "Demos"
  #   type: sum
  #   sql: ${TABLE}."NUM_SCHEDULED_DEMOS" ;;
  # }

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
    label: "# Sales Qualified"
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

  set: drill_set {
    fields: [
      lead_id,
      contact_id,
      hubspot_id,
      company,
      prospect_created_time,
      marketing_engaged_date,
      marketing_qualified_time,
      sales_working_time,
      first_demo_date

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
    allowed_value: {label: "Day" value: "Day"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }



}
