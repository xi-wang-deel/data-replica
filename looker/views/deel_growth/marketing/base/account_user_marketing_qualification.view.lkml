view: account_user_marketing_qualification {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.account_user_conversions
   -- if prod -- analytics.marketing.account_user_conversions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:04/14/25;;
## Updated date:04/14/25;;
## Description:'';;

#}

  ##################
  #---DIMENSIONS---#
  ##################

  #{

  parameter: dim_component {
    group_label: "Parameters"
    description: "Selection of dimension breakdown"
    type: string
    allowed_value: {label: "Lifecycle Status" value: "lifecycle_status"}
    allowed_value: {label: "Products of Interest" value: "products_of_interest"}
    allowed_value: {label: "MQL Reason" value: "marketing_qualified_reason"}
    allowed_value: {label: "Qualifying Event Category" value: "qualifying_event_category"}
    allowed_value: {label: "Qualifying Event Label" value: "qualifying_event_label"}
    allowed_value: {label: "Qualifying Event Engagement Level" value: "qualifying_event_engagement_level"}
    default_value: ""
  }

  dimension: dynamic_dim_component {
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter dim_component %} = 'lifecycle_status' then ${lifecycle_status}
          when {% parameter dim_component %} = 'products_of_interest' then ${products_of_interest}
          when {% parameter dim_component %} = 'marketing_qualified_reason' then ${marketing_qualified_reason}
          when {% parameter dim_component %} = 'qualifying_event_category' then ${qualifying_event_category}
          when {% parameter dim_component %} = 'qualifying_event_label' then ${qualifying_event_label}
          when {% parameter dim_component %} = 'qualifying_event_engagement_level' then ${qualifying_event_engagement_level}
          else null
        end ;;
  }

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key based on account_user_id | property_assigned_at | property"
  }

  dimension: account_user_id {
    type: string
    sql: ${TABLE}.account_user_id ;;
    description: "Surrogate key generated from lead_id if one exists, otherwise contact_id"
  }

  dimension: owner_id {
    type: string
    hidden: yes
    sql: ${TABLE}.owner_id ;;
    description: "Surrogate key generated from lead_id if one exists, otherwise contact_id"
  }

  dimension: first_activity_owner_id {
    type: string
    sql: ${TABLE}.first_activity_owner_id ;;
    description: "Owner of the user's first activity after MQL"
  }

  dimension: lifecycle_status {
    type: string
    sql: ${TABLE}.lifecycle_status ;;
    description: "new/existing prospecting funnel based on whether the user's account had revenue in the last 6 months"
  }

  dimension: products_of_interest{
    type: string
    sql: ${TABLE}.products_of_interest ;;
    description: "The product that qualified the user based on Product of Interest in Amplitude/Hubspot"
  }

  dimension: marketing_qualified_reason {
    label: "MQL Reason"
    type: string
    sql: ${TABLE}.marketing_qualified_reason ;;
    description: "The property assignment of the account user e.g., marketing_qualified reason"
  }

  dimension: marketing_qualified_reason_group {
    label: "MQL Reason Group"
    type: string
    sql: ${TABLE}.marketing_qualified_reason_group ;;
    description: "Grouping of marketing qualified reason: Marketing Direct, Marketing Influenced, Partner, Product or SDR"
  }

  dimension: qualifying_event_category {
    type: string
    sql: ${TABLE}.qualifying_event_category ;;
    description: "The category of the event that qualified the prospect"
  }

  dimension: qualifying_event_label {
    type: string
    sql: ${TABLE}.qualifying_event_label ;;
    description: "The label of the event that qualified the prospect"
  }

  dimension: qualifying_event_engagement_level {
    type: string
    sql: ${TABLE}.qualifying_event_engagement_level ;;
    description: "Describes the engagement level associated with the event, providing contextual information about user interaction e.g., demo, hot lead. This data is available exclusively for a defined subset of user actions."
  }

  dimension: account_user_email_domain {
    type: string
    sql: ${TABLE}.account_user_email_domain ;;
    description: "Email domain of account user"
  }

  dimension: is_unrouted {
    label: "Is Unrouted"
    group_label: "Routing"
    type: yesno
    sql: ${TABLE}.is_unrouted ;;
    description: "True if the SDR owner for the account user is a system user or null."
  }

  dimension: has_correct_routing_product {
    label: "Has Correct Routing Info - Product"
    group_label: "Routing"
    type: yesno
    sql: ${TABLE}.has_correct_routing_product ;;
    description: "True if the MQL product of interest matches the assigned user's products"
  }

  dimension: has_correct_routing_role {
    label: "Has Correct Routing Info - Role"
    group_label: "Routing"
    type: yesno
    sql: ${TABLE}.has_correct_routing_role ;;
    description: "True if the MQL reason matches the assigned user's role"
  }

  dimension: has_correct_routing {
    label: "Has Correct Routing Info"
    group_label: "Routing"
    type: yesno
    sql: ${TABLE}.has_correct_routing ;;
    description: "True if the MQL reason + product of interest matches the assigned user's role"
  }

  dimension_group: marketing_qualified {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      raw,
      time,
      date,
      day_of_week,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.marketing_qualified_at ;;
    label: "Marketing Qualified"
    description: "The timestamp of when the account user stamped with the property assigned."
  }

  dimension_group: event_list_uploaded {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      raw,
      time,
      date,
      day_of_week,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.event_list_uploaded_at ;;
    label: "Event List Uploaded"
    description: "For events: the timestamp when the event attendee list was uploaded to Hubspot"
  }

  dimension_group: first_sales_activity {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.first_sales_activity_at ;;
    description: "The first date where the prospect had an activity owned by an SDR (only activities within 90 days of MQL date being considered)"
  }

  dimension_group: first_demo_booked {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.first_demo_booked_at ;;
    description: "The first date where the prospect had a demo with our sales team (only activities within 90 days of MQL date being considered)"
  }

  dimension_group: first_demo_occurred {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.first_demo_occurred_at ;;
    description: "The first date where the prospect had a demo with our sales team (only activities within 90 days of MQL date being considered)"
  }

  dimension_group: sales_qualified {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sales_qualified_date ;;
    description: "The first date when an opportunity connected to the prospect was sales qualified (only SQOs within 90 days of MQL date being considered)"
  }

  dimension_group: sales_qualified_marketing_direct {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sales_qualified_marketing_direct_date ;;
    description: "The first date when an opportunity connected to the prospect was sales qualified (only SQOs within 90 days of MQL date being considered)"
  }

  dimension_group: sales_qualified_marketing_influenced {
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sales_qualified_marketing_influenced_date ;;
    description: "The first date when an opportunity connected to the prospect was sales qualified (only SQOs within 90 days of MQL date being considered)"
  }



  dimension_group: opportunity_won {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.opportunity_won_date ;;
    description: "The first date when an opportunity connected to the prospect was won (only opportunities SQO'd within 90 days of MQL date being considered)"
  }

  dimension_group: unqualified {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.unqualified_at ;;
    description: "The first date when a prospect's status was set to Unqualified in Salesforce"
  }

  dimension_group: nurtured {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.nurtured_at ;;
    description: "The first date when a prospect's status was set to Nurtured in Salesforce"
  }

  dimension_group: rejected {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.rejected_at ;;
    description: "The first date when a prospect's status was set to Nurtured in Salesforce"
  }

  dimension_group: opportunity_cross_sell_sales_qualified {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.opportunity_cross_sell_sales_qualified_date ;;
    description: "The first date when a cross-sell opportunity was sales qualified (only opportunities SQO'd within 90 days of MQL date being considered)"
  }

  dimension: is_pre_unqualified_nurtured {
    type: yesno
    hidden: yes
    sql: (${unqualified_date} is not null or ${nurtured_date} is not null) and ${first_sales_activity_date} is null  ;;
  }


  set: drill_set {
    fields: [account_user_id, dim_account_user_enriched.contact_id, dim_account_user_enriched.lead_id, lifecycle_status, marketing_qualified_reason, qualifying_event_category, qualifying_event_label, qualifying_event_engagement_level, account_user_email_domain, marketing_qualified_date, num_marketing_qualified, num_sales_accepted, num_demos_booked, num_demos_occurred, num_sales_qualified]
  }

  measure: num_account_users {
    group_label: "User Counts"
    type: count_distinct
    label: "# Account Users"
    sql: ${account_user_id} ;;
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified {
    group_label: "User Counts"
    type: count_distinct
    label: "# MQL"
    sql: ${account_user_id} ;;
    filters: [marketing_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_sales_accepted {
    group_label: "User Counts"
    type: count_distinct
    label: "# SAL"
    sql: ${account_user_id} ;;
    filters: [first_sales_activity_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_demos_booked {
    group_label: "User Counts"
    type: count_distinct
    label: "# Demos Booked"
    sql: ${account_user_id} ;;
    filters: [first_demo_booked_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_demos_occurred {
    group_label: "User Counts"
    type: count_distinct
    label: "# Demos Occurred"
    sql: ${account_user_id} ;;
    filters: [first_demo_occurred_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified {
    group_label: "User Counts"
    type: count_distinct
    label: "# SQO"
    sql: ${account_user_id} ;;
    filters: [sales_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_cross_sell_sales_qualified {
    group_label: "User Counts"
    type: count_distinct
    label: "# SQO - Cross-Sell"
    sql: ${account_user_id} ;;
    filters: [opportunity_cross_sell_sales_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }


  measure: num_sales_qualified_marketing_direct {
    group_label: "User Counts"
    type: count_distinct
    label: "# SQO - Marketing Direct"
    sql: ${account_user_id} ;;
    filters: [sales_qualified_marketing_direct_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified_marketing_influenced {
    group_label: "User Counts"
    type: count_distinct
    label: "# SQO - Marketing Influenced"
    sql: ${account_user_id} ;;
    filters: [sales_qualified_marketing_influenced_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_won {
    group_label: "User Counts"
    type: count_distinct
    label: "# Won"
    sql: ${account_user_id} ;;
    filters: [opportunity_won_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_unqualified {
    group_label: "User Counts"
    type: count_distinct
    label: "# Unqualified"
    sql: ${account_user_id} ;;
    filters: [unqualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_nurtured {
    group_label: "User Counts"
    type: count_distinct
    label: "# Nurtured"
    sql: ${account_user_id} ;;
    filters: [nurtured_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_rejected {
    group_label: "User Counts"
    type: count_distinct
    label: "# Rejected"
    sql: ${account_user_id} ;;
    filters: [rejected_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_pending {
    group_label: "User Counts"
    type: number
    label: "# Pending"
    sql: ${num_marketing_qualified} - ${num_sales_accepted} - ${num_rejected} ;;
    drill_fields: [drill_set*]
    description: "Number of Marketing qualified users neither accepted nor rejected"
  }

  measure: num_unrouted {
    group_label: "Routing"
    type: count_distinct
    label: "# Unrouted"
    sql: ${account_user_id} ;;
    filters: [is_unrouted: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_correct_routing {
    group_label: "Routing"
    type: count_distinct
    label: "# Correct Routing"
    sql: ${account_user_id} ;;
    filters: [has_correct_routing: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_correct_routing_product {
    group_label: "Routing"
    type: count_distinct
    label: "# Correct Routing - Product"
    sql: ${account_user_id} ;;
    filters: [has_correct_routing_product: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_correct_routing_role {
    group_label: "Routing"
    type: count_distinct
    label: "# Correct Routing - Role"
    sql: ${account_user_id} ;;
    filters: [has_correct_routing_role: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_activities {
    group_label: "Activities"
    type: sum
    label: "# Activities"
    sql: ${TABLE}.activities ;;
  }

  measure: perc_sales_accepted {
    group_label: "User Ratios"
    type: number
    label: "% MQL > SAL"
    sql: ${num_sales_accepted} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_demo_booked {
    group_label: "User Ratios"
    type: number
    label: "% Demo Booked"
    sql: ${num_demos_booked} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_demo_occurred {
    group_label: "User Ratios"
    type: number
    label: "% Demo Occurred"
    sql: ${num_demos_occurred} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_sales_qualified {
    group_label: "User Ratios"
    type: number
    label: "% MQL > SQO"
    sql: ${num_sales_qualified} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_sales_qualified_marketing_direct {
    group_label: "User Ratios"
    type: number
    label: "% Sales Qualified - Marketing Direct"
    sql: ${num_sales_qualified_marketing_direct} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_sales_qualified_marketing_influenced {
    group_label: "User Ratios"
    type: number
    label: "% Sales Qualified - Marketing Influenced"
    sql: ${num_sales_qualified_marketing_influenced} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_won {
    group_label: "User Ratios"
    type: number
    label: "% Opp Won"
    sql: ${num_won} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_unqualified {
    group_label: "User Ratios"
    type: number
    label: "% Unqualified"
    sql: ${num_unqualified} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_nurtured {
    group_label: "User Ratios"
    type: number
    label: "% Nurtured"
    sql: ${num_nurtured} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_rejected {
    group_label: "User Ratios"
    type: number
    label: "% Rejected"
    sql: ${num_rejected} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_unrouted {
    group_label: "Routing"
    type: number
    label: "% Unrouted"
    sql: ${num_unrouted} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_pending {
    group_label: "User Ratios"
    type: number
    label: "% Pending"
    sql: ${num_pending} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_correct_routing {
    group_label: "Routing"
    type: number
    label: "% Correct Routing"
    sql: ${num_correct_routing} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_correct_routing_product {
    group_label: "Routing"
    type: number
    label: "% Correct Routing - Product"
    sql: ${num_correct_routing_product} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_correct_routing_role {
    group_label: "Routing"
    type: number
    label: "% Correct Routing - Role"
    sql: ${num_correct_routing_role} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_cross_sell_sales_qualified {
    group_label: "User Ratios"
    type: number
    label: "% Sales Qualified - Cross-Sell"
    sql: ${num_cross_sell_sales_qualified} / nullif(${num_account_users}, 0) ;;
    value_format_name: percent_1
  }

# Account level measures

  measure: num_accounts {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts"
    sql: ${dim_account_user_enriched.account_id} ;;
    drill_fields: [drill_set*]
  }

  measure: num_accounts_marketing_qualified {
    group_label: "Account Counts"
    type: count_distinct
    label: "# MQA"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [marketing_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_sales_accepted {
    group_label: "Account Counts"
    type: count_distinct
    label: "# SAA"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [first_sales_activity_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_demo_booked {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accouts - Demos Booked"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [first_demo_booked_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_demo_occurred {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts - Demos Occurred"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [first_demo_occurred_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_sales_qualified {
    group_label: "Account Counts"
    type: count_distinct
    label: "# SQA"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [sales_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_cross_sell_sales_qualified {
    group_label: "Account Counts"
    type: count_distinct
    label: "# SQA - Cross-Sell"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [opportunity_cross_sell_sales_qualified_date: "-null"]
    drill_fields: [drill_set*]
  }


  measure: num_accounts_sales_qualified_marketing_direct {
    group_label: "Account Counts"
    type: count_distinct
    label: "# SQO - Marketing Direct"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [sales_qualified_marketing_direct_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_sales_qualified_marketing_influenced {
    group_label: "Account Counts"
    type: count_distinct
    label: "# SQA - Marketing Influenced"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [sales_qualified_marketing_influenced_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_won {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts - Won"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [opportunity_won_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_unqualified {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts Unqualified"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [unqualified_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_nurtured {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts Nurtured"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [nurtured_date: "-null"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_unqualified_nurtured {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts Unqualified / Nurtured"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [is_pre_unqualified_nurtured: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_accounts_unrouted {
    group_label: "Account Counts"
    type: count_distinct
    label: "# Accounts Unrouted"
    sql: ${dim_account_user_enriched.account_id} ;;
    filters: [is_unrouted: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: perc_accounts_sales_accepted {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Sales Accepted"
    sql: ${num_accounts_sales_accepted} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_demo_booked {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts - Demo Booked"
    sql: ${num_accounts_demo_booked} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_demo_occurred {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts - Demo Occurred"
    sql: ${num_accounts_demo_occurred} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_sales_qualified {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Sales Qualified"
    sql: ${num_accounts_sales_qualified} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_sales_qualified_marketing_direct {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Sales Qualified - Marketing Direct"
    sql: ${num_accounts_sales_qualified_marketing_direct} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_sales_qualified_marketing_influenced {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Sales Qualified - Marketing Influenced"
    sql: ${num_accounts_sales_qualified_marketing_influenced} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_won {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Won"
    sql: ${num_accounts_won} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_unqualified {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Unqualified"
    sql: ${num_accounts_unqualified} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_nurtured {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Nurtured"
    sql: ${num_accounts_nurtured} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_unqualified_nurtured {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Unqualified / Nurtured"
    sql: ${num_accounts_unqualified_nurtured} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }
  measure: perc_accounts_unrouted {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Unrouted"
    sql: ${num_accounts_unrouted} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_accounts_cross_sell_sales_qualified {
    group_label: "Account Ratios"
    type: number
    label: "% Accounts Sales Qualified - Cross-Sell"
    sql: ${num_cross_sell_sales_qualified} / nullif(${num_accounts}, 0) ;;
    value_format_name: percent_1
  }

  measure: avg_activities {
    group_label: "Activities"
    type: number
    label: "Avg # Activities / MQL"
    sql: ${num_activities} / nullif(${num_account_users}, 0) ;;
    value_format_name: decimal_1
  }

  # Duration

  dimension: hours_marketing_qualified_first_activity {
    type: number
    hidden: yes
    sql: datediff(hours, coalesce(${event_list_uploaded_raw}, ${marketing_qualified_raw}), ${first_sales_activity_raw}) ;;
  }

  dimension: hours_marketing_qualified_processed {
    type: number
    hidden: yes
    sql: datediff(hours, coalesce(${event_list_uploaded_raw}, ${marketing_qualified_raw}), coalesce(${first_sales_activity_raw}, ${rejected_raw})) ;;
  }

  dimension: hours_to_accepted_tiers {
    type: string
    label: "Hours MQL > Accepted (Tiers)"
    sql: case when ${hours_marketing_qualified_first_activity} <= 24 then '0-24h'
      when ${hours_marketing_qualified_first_activity} <= 72 then '24-72h'
      when ${hours_marketing_qualified_first_activity} is not null then '72h+'
      else 'Not Accepted' end ;;
  }

  measure: avg_hours_marketing_qualified_first_activity {
    group_label: "Durations"
    type: average
    label: "Avg # Hours MQL > SAL"
    sql: ${hours_marketing_qualified_first_activity} ;;
    value_format_name: decimal_0
  }

  measure: avg_hours_marketing_qualified_demo_booked {
    group_label: "Durations"
    type: average
    label: "Avg # Hours MQL > Demo Booked"
    sql: datediff(hours, coalesce(${event_list_uploaded_raw}, ${marketing_qualified_raw}), ${first_demo_booked_raw}) ;;
    value_format_name: decimal_0
  }
  measure: avg_days_marketing_qualified_sqo {
    group_label: "Durations"
    type: average
    label: "Avg # Days MQL > SQO"
    sql: datediff(days, coalesce(${event_list_uploaded_raw}, ${marketing_qualified_raw}), ${sales_qualified_date}) ;;
    value_format_name: decimal_1
  }

  measure: num_accepted_24h {
    group_label: "Durations"
    label: "# SAL < 24h"
    type: count_distinct
    filters: [
      marketing_qualified_date: "-NULL",
      hours_marketing_qualified_first_activity: "<24"
    ]
    sql: ${account_user_id} ;;
  }

  measure: num_processed_24h {
    group_label: "Durations"
    label: "# Processed < 24h"
    type: count_distinct
    filters: [
      marketing_qualified_date: "-NULL",
      hours_marketing_qualified_processed: "<24"
    ]
    sql: ${account_user_id} ;;
  }

  measure: perc_accepted_24h {
    group_label: "Durations"
    label: "% Accepted < 24h"
    type: number
    sql: ${num_accepted_24h} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_processed_24h {
    group_label: "Durations"
    label: "% Processed < 24h"
    type: number
    sql: ${num_processed_24h} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_1
  }

  #}

}
