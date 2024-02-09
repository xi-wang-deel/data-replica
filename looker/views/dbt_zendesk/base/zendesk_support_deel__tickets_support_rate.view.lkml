view: zendesk_support_deel__tickets_support_rate {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZENDESK_SUPPORT_DEEL__TICKETS_SUPPORT_RATE"
    ;;

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: ticket_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."TICKET_ID" ;;
  }


  dimension: total_active_clients {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_ACTIVE_CLIENTS" ;;
  }

  dimension: total_active_contractors {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_ACTIVE_CONTRACTORS" ;;
  }

  dimension: ticket_counts {
    type: number
    hidden: yes
    sql: ${TABLE}."TICKET_COUNTS" ;;
  }

  dimension_group: month {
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
    sql: ${TABLE}."MONTH" ;;
  }

    dimension_group: created {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${created_date}
        when {% parameter timeframe_picker %} = 'Week' then ${created_week}
        when {% parameter timeframe_picker %} = 'Month' then ${created_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${created_quarter}
      end ;;
  }

  dimension: ticket_link {
    hidden: no
    type: string
    sql: ${TABLE}.ticket_id ;;
    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

 #dimension: last_chat_load_root_cause {
 #  type: string
 #  sql: ${TABLE}."LAST_CHAT_LOAD_ROOT_CAUSE" ;;
 #}

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

 #dimension: organization_id {
 #  type: number
 #  sql: ${TABLE}."ORGANIZATION_ID" ;;
 #}

 #dimension: group_name {
 #  type: string
 #  sql: ${TABLE}."GROUP_NAME" ;;
 #}

 #  dimension: group_category {
 #  type: string
 #  sql: ${TABLE}."GROUP_CATEGORY" ;;
 #}

 #dimension: via_channel {
 #  type: string
 #  sql: ${TABLE}."CHANNEL" ;;
 #}

 #dimension: domain {
 #  type: string
 #  sql: ${TABLE}."CUSTOM_DOMAIN" ;;
 #}

 #dimension: domain_product_team {
 #  type: string
 #  sql: ${TABLE}."DOMAIN_PRODUCT_TEAM_MAPPING" ;;
 #}

 #dimension: program_mapping {
 #  type: string
 #  sql: ${TABLE}."PROGRAM_MAPPING" ;;
 #}

  dimension: count_total_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
  }

  dimension: count_contractor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_CONTRACTOR_CONTRACTS_ACTIVE" ;;
  }

  dimension: count_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
  }

  dimension: count_gp_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_GP_CONTRACTS_ACTIVE" ;;
  }

  dimension: count_active_contracts_with_benefits {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_ACTIVE_CONTRACTS_WITH_BENEFITS" ;;
  }

  dimension: count_total_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_TOTAL_TERMINATIONS" ;;
  }

  dimension: count_regular_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_REGULAR_TERMINATIONS" ;;
  }

  dimension: count_resignation_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_RESIGNATIONS" ;;
  }

  dimension: count_total_contracts_active_w_work_visa {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
  }

  dimension: count_eor_contracts_active_w_work_visa {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
  }

  dimension: count_shielded_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_SHIELDED_CONTRACTS_ACTIVE" ;;
  }

  dimension: payments_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYMENTS_OSHD_TICKETS" ;;
  }

  dimension: payments_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYMENTS_OSHD_TIER2_TICKETS" ;;
  }

  dimension: payin_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYIN_OSHD_TICKETS" ;;
  }

  dimension: payin_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYIN_OSHD_TIER2_TICKETS" ;;
  }

  dimension: payout_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYOUT_OSHD_TICKETS" ;;
  }

  dimension: payouts_contractors_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYOUTS_CONTRACTORS_OSHD_TIER2_TICKETS" ;;
  }

  dimension: payouts_eor_gp_payouts_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PAYOUTS_EOR_GP_PAYOUTS_OSHD_TIER2_TICKETS" ;;
  }

  dimension: deel_card_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_CARD_OSHD_TICKETS" ;;
  }

  dimension: deel_card_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_CARD_OSHD_TIER2_TICKETS" ;;
  }

  dimension: deel_advance_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_ADVANCE_OSHD_TICKETS" ;;
  }

  dimension: deel_advance_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_ADVANCE_OSHD_TIER2_TICKETS" ;;
  }

  dimension: deel_undefined_card_and_advance_oshd_tier_3_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_UNDEFINED_CARD_AND_ADVANCE_OSHD_TIER_3_TICKETS" ;;
  }

  dimension: eor_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_OSHD_TICKETS" ;;
  }

  dimension: eor_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_OSHD_TIER2_TICKETS" ;;
  }

  dimension: contracts_core_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."CONTRACTS_CORE_OSHD_TICKETS" ;;
  }

  dimension: contracts_core_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."CONTRACTS_CORE_OSHD_TIER2_TICKETS" ;;
  }

  dimension: platform_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PLATFORM_OSHD_TICKETS" ;;
  }

  dimension: platform_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."PLATFORM_OSHD_TIER2_TICKETS" ;;
  }

  dimension: hris_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."HRIS_OSHD_TICKETS" ;;
  }

  dimension: extra_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EXTRA_OSHD_TICKETS" ;;
  }

  dimension: extra_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EXTRA_OSHD_TIER2_TICKETS" ;;
  }

  dimension: shield_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."SHIELD_OSHD_TICKETS" ;;
  }

  dimension: shield_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."SHIELD_OSHD_TIER2_TICKETS" ;;
  }

  dimension: onboarding_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."ONBOARDING_OSHD_TICKETS" ;;
  }

  dimension: onboarding_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."ONBOARDING_OSHD_TIER2_TICKETS" ;;
  }

  dimension: documents_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DOCUMENTS_OSHD_TICKETS" ;;
  }

  dimension: documents_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."DOCUMENTS_OSHD_TIER2_TICKETS" ;;
  }

  dimension: verification_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."VERIFICATION_OSHD_TICKETS" ;;
  }

  dimension: verification_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."VERIFICATION_OSHD_TIER2_TICKETS" ;;
  }

  dimension: ex_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EX_OSHD_TICKETS" ;;
  }

  dimension: core_ops_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."CORE_OPS_OSHD_TICKETS" ;;
  }

  dimension: eor_tech_ops_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_TECH_OPS_OSHD_TICKETS" ;;
  }

  dimension: integrations_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."INTEGRATIONS_OSHD_TICKETS" ;;
  }

  dimension: integrations_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."INTEGRATIONS_OSHD_TIER2_TICKETS" ;;
  }

  dimension: api_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."API_OSHD_TICKETS" ;;
  }

  dimension: api_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}."API_OSHD_TIER2_TICKETS" ;;
  }


  dimension: total_distinct_card_users {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_DISTINCT_CARD_USERS" ;;
  }

  dimension: zd_distinct_cards_tickets_escalated {
    type: number
    hidden: yes
    sql: ${TABLE}."ZD_CARDS_ESCALATED" ;;
  }

  dimension: zd_cards_tickets_escalated_to_techops {
    type: number
    hidden: yes
    sql: ${TABLE}."ZD_CARDS_ESCALATED_TO_TECHOPS" ;;
  }

  dimension: zd_cards_escalated_to_fintech {
    type: number
    hidden: yes
    sql: ${TABLE}."ZD_CARDS_ESCALATED_TO_FINTECH" ;;
  }

  dimension: zd_cards_escalated_to_payments_eng {
    type: number
    hidden: yes
    sql: ${TABLE}."ZD_CARDS_ESCALATED_TO_PAYMENTS_ENG" ;;
  }

  dimension: adjustment_count {
    type: number
    hidden: yes
    sql: ${TABLE}."ADJUSTMENT_COUNT" ;;
  }

    dimension: expense_count {
    type: number
    hidden: yes
    sql: ${TABLE}."EXPENSE_COUNT" ;;
  }

  ################# MEASURES ##################

  measure: overall_payments_oshd_tickets {
    type: average
    sql: ${payments_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payments_oshd_tier2_tickets {
    type: average
    sql: ${payments_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payin_oshd_tickets {
    type: average
    sql: ${payin_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payin_oshd_tier2_tickets {
    type: average
    sql: ${payin_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payout_oshd_tickets {
    type: average
    sql: ${payout_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payouts_contractors_oshd_tier2_tickets {
    type: average
    sql: ${payouts_contractors_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_payouts_eor_gp_payouts_oshd_tier2_tickets {
    type: average
    sql: ${payouts_eor_gp_payouts_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_deel_card_oshd_tickets {
    type: average
    sql: ${deel_card_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_deel_card_oshd_tier2_tickets {
    type: average
    sql: ${deel_card_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_deel_advance_oshd_tickets {
    type: average
    sql: ${deel_advance_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_deel_advance_oshd_tier2_tickets {
    type: average
    sql: ${deel_advance_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_deel_undefined_card_and_advance_oshd_tier_3_tickets {
    type: average
    sql: ${deel_undefined_card_and_advance_oshd_tier_3_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_contracts_core_oshd_tickets {
    type: average
    sql: ${contracts_core_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_shield_oshd_tickets {
    type: average
    sql: ${shield_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_shield_oshd_tier2_tickets {
    type: average
    sql: ${shield_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_contracts_core_oshd_tier2_tickets {
    type: average
    sql: ${contracts_core_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_hris_oshd_tickets {
    type: average
    sql: ${hris_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_extra_oshd_tickets {
    type: average
    sql: ${extra_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_extra_oshd_tier2_tickets {
    type: average
    sql: ${extra_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_eor_oshd_tickets {
    type: average
    sql: ${eor_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_eor_oshd_tier2_tickets {
    type: average
    sql: ${eor_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_platform_oshd_tickets {
    type: average
    sql: ${platform_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_platform_oshd_tier2_tickets {
    type: average
    sql: ${platform_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_onboarding_oshd_tickets {
    type: average
    sql: ${onboarding_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_onboarding_oshd_tier2_tickets {
    type: average
    sql: ${onboarding_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_documents_oshd_tickets {
    type: average
    sql: ${documents_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_documents_oshd_tier2_tickets {
    type: average
    sql: ${documents_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_verification_oshd_tickets {
    type: average
    sql: ${verification_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_verification_oshd_tier2_tickets {
    type: average
    sql: ${verification_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_ex_oshd_tickets {
    type: average
    sql: ${ex_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_core_ops_oshd_tickets {
    type: average
    sql: ${core_ops_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_eor_tech_ops_oshd_tickets {
    type: average
    sql: ${eor_tech_ops_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_integrations_oshd_tickets {
    type: average
    sql: ${integrations_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_integrations_tier2_tickets {
    type: average
    sql: ${integrations_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_integrations_api_tickets {
    type: average
    sql: ${api_oshd_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_api_tier2_tickets {
    type: average
    sql: ${api_oshd_tier2_tickets};;
    drill_fields: [issue_details*]
  }

  measure: overall_ticket_counts {
    type: sum
    sql: ${ticket_counts};;
    drill_fields: [issue_details*]
  }

  measure: overall_eor_contracts {
    type: average
    sql: ${count_eor_contracts_active};;
  }

  measure: overall_gp_contracts {
    type: average
    sql: ${count_gp_contracts_active};;
  }

  measure: overall_eor_contracts_w_work_visa {
    type: average
    sql: ${count_eor_contracts_active_w_work_visa};;
  }

  measure: overall_shielded_contracts {
    type: average
    sql: ${count_shielded_contracts_active};;
  }

  measure: overall_contractors_contracts {
    type: average
    sql: ${count_contractor_contracts_active};;
  }

measure: overall_contractors_active {
    type: average
    sql: ${total_active_contractors};;
  }

  measure: overall_clients_active {
    type: average
    sql: ${total_active_clients};;
  }

  measure: overall_contracts_active {
    type: average
    sql: ${count_total_contracts_active};;
  }

  measure: overall_contracts_active_w_work_visa {
    type: average
    sql: ${count_total_contracts_active_w_work_visa};;
  }

  measure: overall_active_contracts_with_benefits {
    type: average
    sql: ${count_active_contracts_with_benefits};;
  }

  measure: overall_total_distinct_card_users {
    type: average
    sql: ${total_distinct_card_users} ;;
  }

  measure: overall_cards_tickets_escalated_to_jira {
    type: average
    sql: (${zd_distinct_cards_tickets_escalated})  ;;
    drill_fields: [issue_details*]
  }

  measure: overall_cards_tickets_escalated_to_techops {
    type: average
    sql: ${zd_cards_tickets_escalated_to_techops} ;;
    drill_fields: [issue_details*]
  }

  measure: overall_cards_tickets_escalated_to_fintechops {
    type: average
    sql: ${zd_cards_escalated_to_fintech} ;;
    drill_fields: [issue_details*]
  }

  measure: overall_cards_escalated_to_payments_eng {
    type: average
    sql: ${zd_cards_escalated_to_payments_eng} ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_pct_old {
    type: sum
    value_format: "0.0%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Payments' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${ticket_counts}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts' THEN ${ticket_counts}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${ticket_counts}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Onboarding' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Platform' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Other' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Growth' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
        END ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_pct {
    type: sum
    value_format: "0.0%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" in ('Pay-in','Pay-out','Deel Card','Payments') THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${ticket_counts}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts Core' THEN ${ticket_counts}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${ticket_counts}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Onboarding' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Platform' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Other' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Growth' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'HRIS' THEN ${ticket_counts}/NULLIF(${total_active_clients}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Extra' THEN ${ticket_counts}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Mobility' THEN ${ticket_counts}/NULLIF(${count_eor_contracts_active_w_work_visa}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Documents' THEN ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Verification' THEN ${ticket_counts}/NULLIF(${total_active_contractors}, 0)
        END ;;
    drill_fields: [issue_details*]
  }

  measure: oshd_pct {
    type: average
    value_format: "0.00%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Pay-in' THEN ${payin_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Pay-out' THEN ${payout_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Deel Card' THEN ${deel_card_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Deel Advance' THEN ${deel_advance_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts Core' THEN ${contracts_core_oshd_tickets}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${eor_oshd_tickets}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Platform' THEN ${platform_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'HRIS' THEN ${hris_oshd_tickets}/NULLIF(${total_active_clients}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Onboarding' THEN ${onboarding_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Extra' THEN ${extra_oshd_tickets}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${integrations_oshd_tickets}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Documents' THEN ${documents_oshd_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Verification' THEN ${verification_oshd_tickets}/NULLIF(${total_active_contractors}, 0)
        END ;;
    drill_fields: [month_month, payments_oshd_tickets, contracts_core_oshd_tickets, eor_oshd_tickets, platform_oshd_tickets, hris_oshd_tickets, onboarding_oshd_tickets, extra_oshd_tickets, integrations_oshd_tickets, documents_oshd_tickets, verification_oshd_tickets]
  }

  measure: oshd_tier2_pct {
    type: average
    value_format: "0.00%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Pay-in' THEN ${payin_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Deel Card' THEN ${deel_card_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Deel Advance' THEN ${deel_advance_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Onboarding' THEN ${onboarding_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Platform' THEN ${platform_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts Core' THEN ${contracts_core_oshd_tier2_tickets}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Extra' THEN ${extra_oshd_tier2_tickets}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${integrations_oshd_tier2_tickets}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${eor_oshd_tier2_tickets}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Documents' THEN ${documents_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Verification' THEN ${verification_oshd_tier2_tickets}/NULLIF(${total_active_contractors}, 0)
        END ;;
    drill_fields: [month_month, payments_oshd_tickets, contracts_core_oshd_tickets, eor_oshd_tickets, platform_oshd_tickets, hris_oshd_tickets, onboarding_oshd_tickets, extra_oshd_tickets, integrations_oshd_tickets, documents_oshd_tickets, verification_oshd_tickets]
  }

  measure: payouts_contractors_oshd_tier2_pct {
    type: average
    value_format: "0.00%"
    sql: ${payouts_contractors_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0);;
    drill_fields: [month_month, payments_oshd_tickets, contracts_core_oshd_tickets, eor_oshd_tickets, platform_oshd_tickets, hris_oshd_tickets, onboarding_oshd_tickets, extra_oshd_tickets, integrations_oshd_tickets, documents_oshd_tickets, verification_oshd_tickets]
  }

  measure: payouts_eor_gp_payouts_oshd_tier2_pct {
    type: average
    value_format: "0.00%"
    sql: ${payouts_eor_gp_payouts_oshd_tier2_tickets}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0);;
    drill_fields: [month_month, payments_oshd_tickets, contracts_core_oshd_tickets, eor_oshd_tickets, platform_oshd_tickets, hris_oshd_tickets, onboarding_oshd_tickets, extra_oshd_tickets, integrations_oshd_tickets, documents_oshd_tickets, verification_oshd_tickets]
  }

  measure: chatload_per_all_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_total_contracts_active}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_eor_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_eor_contracts_active}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_eor_contract_end {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_total_terminations}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_eor_resignation{
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_resignation_terminations}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_eor_terminations {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_regular_terminations}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_adjustments {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${adjustment_count}, 0) ;;
    drill_fields: [issue_details*]
  }

    measure: chatload_per_expenses {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${expense_count}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_eor_active_contracts_w_work_visa {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_eor_contracts_active_w_work_visa}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_active_contracts_w_benefits {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_active_contracts_with_benefits}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_contractor_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${count_contractor_contracts_active}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_all_active_users {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${total_active_clients} + ${total_active_contractors}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_all_active_card_users {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${total_distinct_card_users}, 0) ;;
    drill_fields: [issue_details*]
  }

  measure: chatload_per_all_active_contractors {
    type: sum
    value_format: "0.00%"
    sql: ${ticket_counts}/NULLIF(${total_active_contractors}, 0) ;;
    drill_fields: [issue_details*]
  }

  set: issue_details {
    fields: [month_month, ticket_link, team_name, tickets.custom_root_cause_support, tickets.subject, tickets.description, ticket_counts]
  }
}
