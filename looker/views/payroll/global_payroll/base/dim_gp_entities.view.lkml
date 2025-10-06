view: dim_gp_entities {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_gp_entities
    -- if prod -- analytics.payroll.dim_gp_entities
    ;;

##################
#---PARAMETERS---#
##################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "This allows you to set a dynamic timeframe that is choosable in a filter on Dashboard"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  set: details {
    fields: [
      payroll_legal_entity_id,
      legal_entity_name,
      organization_id,
      country_code,
      created_date,
      gp_enabled_at_date,
      first_parallel_payroll_submitted_at_date,
      first_parallel_payroll_approved_at_date,
      first_regular_payroll_submitted_at_date,
      first_regular_payroll_cycle_end_at_date,
      time_to_onboard_entity_days,
      dim_gp_employments.count_contracts
    ]
  }


##################
#---DIMENSIONS---#
##################

  dimension: payroll_legal_entity_id {
    group_label: "ID"
    description: "Table PK. It is the ID of the entity"
    primary_key: yes
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: icp_id {
    group_label: "ID"
    description: "FK for ICP models"
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: organization_id {
    group_label: "ID"
    description: "FK for dim organization models. It is the organization ID which could contains multiples entities ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: country_code {
    group_label: "Entity Information"
    description: "Country code for where entity is based"
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }


  dimension: cycle_type {
    group_label: "Entity Information"
    description: "It is the payroll cycle configured for the entity. It can be MONTHLY, BIMONTHLY and BIWEEKLY"
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }

  dimension: is_payroll_entity_active {
    group_label: "Entity Information"
    description: "Boolean flag from employment table to identify if entity is active"
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_ACTIVE" ;;
  }

  dimension: has_pricing_set {
    group_label: "Entity Information"
    description: "Boolean flag to identify if entity has set up pricing"
    type: yesno
    sql: ${TABLE}."HAS_PRICING_SET" ;;
  }

  dimension: is_payroll_entity_setting_active {
    group_label: "Entity Information"
    description: "Boolean flag from payroll settings to identify if payroll entity is active"
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension: is_soft_gp_enabled {
    group_label: "Entity Information"
    description: "Boolean flag to identify if the entity enabled Deel Payroll Connect that allows to use of an external payroll provider to manage payroll"
    type: yesno
    sql: ${TABLE}."IS_SOFT_GP_ENABLED" ;;
  }

  dimension: has_embedded_payroll_enabled {
    group_label: "Entity Information"
    description: "Boolean flag to identify if the embedded payroll is enabled. Embedded payroll replaces manual operations processes in GP product with self-service and automated payroll products"
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
  }

  dimension: legal_entity_name {
    group_label: "Entity Information"
    description: "The name of entity"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: payment_method {
    group_label: "Entity Information"
    description: "Defines whether payroll is paid through Deel or not"
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: icp_name {
    group_label: "Entity Information"
    description: "ICP Name of the entity"
    type: string
    sql: ${TABLE}."ICP_NAME" ;;
  }

  dimension: is_first_onboarded_entity {
    group_label: "Entity Information"
    description: "Indicates if this was the first entity onboarded for the organization"
    type: yesno
    sql: ${TABLE}."IS_FIRST_ONBOARDED_ENTITY" ;;
  }

  dimension: was_onboarded_with_existing_payroll_provider {
    group_label: "Entity Information"
    description: "Indicates if this entity was onboarded with an existing payroll provider"
    type: yesno
    sql: ${TABLE}."WAS_ONBOARDED_WITH_EXISTING_PAYROLL_PROVIDER" ;;
  }

  dimension: is_gp_customer_deliverables_enabled {
    group_label: "Entity Information"
    description: "Indicates if this entity enabled GP Customer Deliverables"
    type: yesno
    sql: ${TABLE}."IS_GP_CUSTOMER_DELIVERABLES_ENABLED" ;;
  }

  dimension: has_allowed_gp_employee_app_access {
    group_label: "Entity Information"
    description: "Indicates if this entity enabled GP employees access to Deel App"
    type: yesno
    sql: ${TABLE}."HAS_ALLOWED_GP_EMPLOYEE_APP_ACCESS" ;;
  }

  dimension: has_active_payroll_events {
    group_label: "Entity Information"
    description: "Indicates if this GP entity has a LOCK or OPEN payroll cycle"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_PAYROLL_EVENTS" ;;
  }

  dimension: has_customer_deliverable_document {
    group_label: "GP Features"
    description: "YES if the entity has at least one document uploaded through the feature payroll customer deliverables"
    type: yesno
    sql: ${TABLE}."HAS_CUSTOMER_DELIVERABLE_DOCUMENT" ;;
  }

  dimension: has_funding_request_g2n_enabled {
    group_label: "GP Features"
    description: "Yes if entity has enabled new way of calculation liabilities"
    type: yesno
    sql: ${TABLE}."HAS_FUNDING_REQUEST_G2N_ENABLED" ;;
  }

  dimension: number_chart_account {
    hidden: no
    label: "Chart of Account"
    group_label: "Entity Information"
    description: "Number of chart accounts"
    type: number
    sql: ${TABLE}."NUMBER_CHART_ACCOUNT" ;;
  }

  dimension: time_to_onboard_entity_days {
    group_label: "Entity Information"
    description: "Indicates Entity onboarding time in days. Defined as time from Entity payroll setting record creation to first employee payroll cycle."
    type: number
    sql: ${TABLE}."TIME_TO_ONBOARD_ENTITY_DAYS" ;;
  }

  dimension: time_since_first_payroll_cycle_days {
    group_label: "Entity Information"
    description: "Indicates time since entity's first payroll cycle generated till current date in days"
    type: number
    sql: DATEDIFF(day, ${TABLE}."FIRST_PAYROLL_CYCLE_GENERATED_AT", CURRENT_DATE()) ;;
  }

  dimension: time_since_first_payroll_cycle_months {
    group_label: "Entity Information"
    description: "Indicates time since entity's first payroll cycle generated till current date in months"
    type: number
    sql: ${time_since_first_payroll_cycle_days}/30 ;;
  }

  dimension: gp_employees_in_last_approved_regular_cycle {
    group_label: "Entity Information"
    description: "Number of G2N emplyees in the last approved regular cycle"
    type: number
    sql: ${TABLE}."COUNT_GP_EMPLOYEES_IN_LAST_APPROVED_CYCLE" ;;
  }

  dimension: entity_prm {
    label: "List Entity PRM"
    group_label: "Assigned roles"
    description: "Profile email list of assigned PRMs at entity level. Assigned roles considered: PRM"
    type: string
    sql: ${TABLE}.entity_prm ;;
  }

  dimension: entity_pim {
    label: "List Entity PIM"
    group_label: "Assigned roles"
    description: "Profile email list of assigned PIMs at entity level. Assigned roles considered: PIM"
    type: string
    sql: ${TABLE}.entity_pim ;;
  }

  dimension: country_cfm {
    label: "List Entity CFM"
    group_label: "Assigned roles"
    description: "List of CFMs assigned to the entity's country. Assigned roles considered: CFM, CFM Backup, CFM Regional Controller, CFM Team Lead"
    type: string
    sql: ${TABLE}.country_cfm ;;
  }

  dimension_group: created {
    group_label: "Date Fields"
    description: "Creation date of the entity"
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

  dimension_group: updated {
    group_label: "Date Fields"
    description: "Date when the entity information was last updated"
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

  dimension_group: deactivated {
    group_label: "Date Fields"
    description: "Deactivated timestamp of the entity"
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
    sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension_group: first_regular_payroll_cycle_generated {
    group_label: "Date Fields"
    description: "Timestamp for when first Regular payroll cycle was generated for the entity"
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
    sql: CAST(${TABLE}."FIRST_REGULAR_PAYROLL_CYCLE_GENERATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_employee_app_access_allowed {
    group_label: "Feature Date Fields"
    description: "Time when legal entity allowed GP employee app access"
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
    sql: CAST(${TABLE}."GP_EMPLOYEE_APP_ACCESS_ALLOWED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_customer_deliverables_enabled_at {
    group_label: "Feature Date Fields"
    description: "Time when legal entity enabled GP customer deliverables"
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
    sql: CAST(${TABLE}."GP_CUSTOMER_DELIVERABLES_ENABLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: funding_request_g2n_feature_enabled_at {
    group_label: "Feature Date Fields"
    description: "Time when legal entity enabled new way of calculation liabilities"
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
    sql: CAST(${TABLE}."FUNDING_REQUEST_G2N_FEATURE_ENABLED_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension_group: first_parallel_payroll_cycle_generated {
    group_label: "Date Fields"
    description: "Timestamp for when first PARALLEL payroll cycle was generated for the entity"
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
    sql: CAST(${TABLE}."FIRST_PARALLEL_PAYROLL_CYCLE_GENERATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_enabled_at {
    group_label: "Date Fields"
    description: "Date when entity payroll settings record was created"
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
    sql: CAST(${TABLE}."GP_ENABLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_payroll_cycle_generated {
    group_label: "Date Fields"
    description: "Date when an entity's first payroll cycle was created"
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
    sql: CAST(${TABLE}."FIRST_PAYROLL_CYCLE_GENERATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_parallel_payroll_submitted_at {
    group_label: "Date Fields"
    description: "Date when an entity's first payroll cycle was submitted"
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
    sql: CAST(${TABLE}."FIRST_PARALLEL_PAYROLL_SUBMITTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_parallel_payroll_approved_at {
    group_label: "Date Fields"
    description: "Date when an entity's first parallel payroll cycle was approved"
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
    sql: CAST(${TABLE}."FIRST_PARALLEL_PAYROLL_APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_regular_payroll_submitted_at {
    group_label: "Date Fields"
    description: "Date when an entity's first regular payroll cycle was submitted"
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
    sql: CAST(${TABLE}."FIRST_REGULAR_PAYROLL_SUBMITTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_regular_payroll_approved_at {
    group_label: "Date Fields"
    description: "Date when an entity's first regular payroll cycle was approved"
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
    sql: CAST(${TABLE}."FIRST_REGULAR_PAYROLL_APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_regular_payroll_paid_at {
    group_label: "Date Fields"
    description: "The payment timestamp of the first regular payroll cycle.
For payroll cycles paid by DEEL, the timestamp is the first payout package type in the cycle, so it can be either the liability payment or the salary payment.
For payroll cycles paid by SELF (client), it is the timestamp when the client mark the cycle as paid"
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
    sql: ${TABLE}.first_regular_payroll_paid_at ;;
  }

  dimension_group: first_regular_payroll_mark_completed_at {
    group_label: "Date Fields"
    description: "Date when an entity's first regular payroll cycle was marked as completed"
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
    sql: ${TABLE}.first_regular_payroll_mark_completed_at ;;
  }


  dimension_group: first_regular_payroll_cycle_end_at {
    group_label: "Date Fields"
    description: "Date when an entity's first regular payroll cycle ended."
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
    sql: CAST(${TABLE}."FIRST_REGULAR_PAYROLL_CYCLE_COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_gp_soft_churn {
    group_label: "Entity Information"
    description: "Entity that ran at least 1 approved regular payroll cycle with Deel, which has not ran any approved payroll for 1 month since their last approved cycle month"
    type: yesno
    sql: ${TABLE}."IS_GP_SOFT_CHURN" ;;
  }

  dimension: is_gp_hard_churn {
    group_label: "Entity Information"
    description: "Entity that ran at least 1 approved regular payroll cycle with Deel, which has not ran any approved payroll for for at least 2 consecutive months since their last approved cycle month"
    type: yesno
    sql: ${TABLE}."IS_GP_HARD_CHURN" ;;
  }

  dimension_group: gp_soft_churn_date {
    group_label: "Date Fields"
    description: "Date when a soft churn gp entity's last approved payroll cycle ended"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."GP_SOFT_CHURN_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_hard_churn_date {
    group_label: "Date Fields"
    description: "Date when a hard churn gp entity's last approved payroll cycle ended"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."GP_HARD_CHURN_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_payroll_setting_created {
    group_label: "Activation Date Fields"
    description: "The first time a payroll setting has been created for the gp entity. This is the gp activation date for the entity"
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter
    ]
    sql: ${TABLE}.first_payroll_setting_created_at ;;
  }

  dimension_group: last_payroll_setting_created {
    group_label: "Activation Date Fields"
    description: "Last time a payroll setting was created for the gp entity. Can be considered the final and most recent activation of gp for the entity"
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter
    ]
    sql: ${TABLE}.last_payroll_setting_created_at ;;
  }

  dimension_group: most_recent_approved_cycle_start_date {
    group_label: "Date Fields"
    description: "Date when the most recent approved payroll cycle started (regular or other)"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."MOST_RECENT_APPROVED_CYCLE_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: alivere_screening_submitted_at {
    group_label: "Date Fields"
    description: "The timestamp of when the alivere screening is submitted for a US Payroll (USP) entity"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.alivere_screening_submitted_at ;;
  }

  dimension_group: first_regular_active_pg_cycle_start {
    label: "First Regular and Active PG Cycle Start"
    group_label: "Date Fields"
    description: "The first regular cycle start date considering only active payroll groups. It is the 'first payroll cycle' in admin in 'Payroll groups details' section"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.first_regular_active_pg_cycle_start_date;;
  }

  dimension_group: first_regular_approved_cycle_start_date {
    group_label: "Date Fields"
    description: "The cycle start date of the first REGULAR payroll approved for each entity "
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.first_regular_approved_cycle_start_date;;
  }

  dimension: alivere_screening_status {
    group_label: "Entity Information"
    description: "The status of US Payroll entity's alivere screening"
    type: string
    sql: ${TABLE}.alivere_screening_status ;;
  }

  dimension: payroll_implementation_tracker_board_id {
    group_label: "ID"
    description: "Board Id at monday.com used for implementation tracker"
    type: string
    sql: ${TABLE}.payroll_implementation_tracker_board_id ;;
  }

  dimension: implementation_tracker_type {
    group_label: "Entity Information"
    description: "Indicates whether the PIT is associated with Monday.com (if a board is created) or is a basic PIT."
    type: string
    sql:
      CASE
        WHEN ${TABLE}.payroll_implementation_tracker_board_id IS NULL
        THEN 'basic'
        ELSE 'monday.com'
      END ;;
  }

  dimension: first_regular_cycle_action_state {
    group_label: "Entity Information"
    description: "Action state of the first regular payroll cycle"
    type: string
    sql: ${TABLE}.first_regular_cycle_action_state;;
  }

  dimension: first_regular_payroll_payment_method {
    group_label: "Entity Information"
    description: "Payment method of the first regular payroll cycle"
    type: string
    sql: ${TABLE}.first_regular_payroll_payment_method;;
  }

  dimension: pam_entity_ownership {
    label: "PAM Entity Ownership"
    group_label: "Entity Information"
    description: "The entity ownership for GP and USP entities follows the following rule since June 10th 2025:
      - PRM: owns all the entity cycles after the entity's first COMPLETED REGULAR cycle
      - PIM: owns the entity until the first COMPLETED REGULAR cycle
      Admin link with Ownership data point following the same logic:
        https://admin.deel.network/ticket-assignment-manager/gp-entities?includeDeelEntities=false"
    type: string
    sql: ${TABLE}.pam_entity_ownership;;
  }

  dimension: days_since_last_submission {
    group_label: "Entity Information"
    description: "Indicates time since entity's last payroll cycle submission till current date in days"
    type: number
    sql: ${TABLE}.days_since_last_submission ;;
  }

  dimension_group: last_payroll_submitted {
    group_label: "Date Fields"
    description: "The last time the client/entity submitted their payroll cycle"
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter
    ]
    sql: ${TABLE}.last_payroll_submitted_at ;;
  }

  dimension: is_gl_configured_with_cost_centers {
    type: yesno
    sql: ${TABLE}.is_gl_configured_with_cost_centers ;;
    description: "TRUE if the entity has global ledger configured, count chart accounts > 0 and count cost centers > 0."
  }

  dimension: is_gl_configured {
    type: yesno
    sql: ${TABLE}.is_gl_configured ;;
    description: "TRUE if the entity has global ledger configured and count chart accounts > 0."
  }

  dimension_group: last_gl_report_created {
    group_label: "Date Fields"
    description: "The most recent global ledger report created timestamp of the entity"
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_gl_report_created_at ;;
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: dynamic_timeframe_created {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${created_date}
        when {% parameter timeframe_picker %} = 'Week' then ${created_week}
        when {% parameter timeframe_picker %} = 'Month' then ${created_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${created_quarter}
      end ;;
  }

  dimension: handover_comment {
    type: string
    sql: ${TABLE}.handover_comment ;;
    description: "Comments on the handover"
  }

  dimension: handover_rating {
    type: number
    value_format_name: "decimal_0"
    sql: ${TABLE}.handover_rating ;;
    description: "Handover rating"
  }

  dimension: implementation_rating {
    type: number
    value_format_name: "decimal_0"
    sql: ${TABLE}.implementation_rating ;;
    description: "Implementation rating"
  }

  dimension: pim_email {
    type: string
    sql: ${TABLE}.pim_email ;;
    description: "PIM email"
  }

  dimension: prm_email {
    type: string
    sql: ${TABLE}.prm_email ;;
    description: "PRM email"
  }

##################
#--- MEASURES ---#
##################

  dimension_group: switched_to_deel_payment {
    group_label: "Date Fields"
    description: "Date field to identify when the entity switched their payroll to Deel"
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
    sql: ${TABLE}."SWITCHED_TO_DEEL_PAYMENT_AT" ;;
  }


  measure: count {
    label: "Count Entities"
    group_label: "Count metrics"
    description: "Count of total entities"
    type: count
    drill_fields: [details*]
  }
}
