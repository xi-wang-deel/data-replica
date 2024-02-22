view: zendesk_support_deel__tickets_support_rate {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZENDESK_SUPPORT_DEEL__TICKETS_SUPPORT_RATE"
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Ticket Rate Base Model(Chatload);;

#}

##################
#---DIMENSIONS---#
##################

#{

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

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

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

#}

}
