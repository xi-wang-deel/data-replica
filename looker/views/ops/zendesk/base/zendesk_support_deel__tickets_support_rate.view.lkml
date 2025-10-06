view: zendesk_support_deel__tickets_support_rate {
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__tickets_support_rate
    -- if prod -- analytics.zendesk.zendesk_support_deel__tickets_support_rate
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
    sql: ${TABLE}.ticket_id ;;
  }


  dimension: total_active_clients {
    type: number
    hidden: yes
    sql: ${TABLE}.total_active_clients ;;
  }

  dimension: total_active_contractors {
    type: number
    hidden: yes
    sql: ${TABLE}.total_active_contractors ;;
  }

  dimension: ticket_counts {
    type: number
    hidden: yes
    sql: ${TABLE}.ticket_counts ;;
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
    sql: ${TABLE}.month ;;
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
    sql: ${TABLE}.created_at ;;
  }

  dimension: custom_domain {
    type: string
    hidden: yes
    sql: ${TABLE}.custom_domain ;;
  }

  dimension: domain_product_team_mapping {
    type: string
    hidden: yes
    sql: ${TABLE}.domain_product_team_mapping ;;
  }

  dimension: product_vertical {
    type: string
    sql: ${TABLE}.product_vertical ;;
  }

  dimension: count_total_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}.count_total_contracts_active ;;
  }

  dimension: count_contractor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}.count_contractor_contracts_active ;;
  }

  dimension: count_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}.count_eor_contracts_active ;;
  }

  dimension: count_gp_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}.count_gp_contracts_active ;;
  }

  dimension: count_active_contracts_with_benefits {
    type: number
    hidden: yes
    sql: ${TABLE}.count_active_contracts_with_benefits ;;
  }

  dimension: count_total_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}.count_total_terminations ;;
  }

  dimension: count_regular_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}.count_regular_terminations ;;
  }

  dimension: count_resignation_terminations{
    type: number
    hidden: yes
    sql: ${TABLE}.count_resignations ;;
  }

  dimension: count_total_contracts_active_w_work_visa {
    type: number
    hidden: yes
    sql: ${TABLE}.count_total_contracts_active_w_work_visa ;;
  }

  dimension: count_eor_contracts_active_w_work_visa {
    type: number
    hidden: yes
    sql: ${TABLE}.count_eor_contracts_active_w_work_visa ;;
  }

  dimension: count_shielded_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}.count_shielded_contracts_active ;;
  }

  dimension: payments_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payments_oshd_tickets ;;
  }

  dimension: payments_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payments_oshd_tier2_tickets ;;
  }

  dimension: payin_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payin_oshd_tickets ;;
  }

  dimension: payin_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payin_oshd_tier2_tickets ;;
  }

  dimension: payout_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payout_oshd_tickets ;;
  }

  dimension: payouts_contractors_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payouts_contractors_oshd_tier2_tickets ;;
  }

  dimension: payouts_eor_gp_payouts_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.payouts_eor_gp_payouts_oshd_tier2_tickets ;;
  }

  dimension: deel_card_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_card_oshd_tickets ;;
  }

  dimension: deel_card_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_card_oshd_tier2_tickets ;;
  }

  dimension: deel_advance_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_advance_oshd_tickets ;;
  }

  dimension: deel_advance_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_advance_oshd_tier2_tickets ;;
  }

  dimension: deel_undefined_card_and_advance_oshd_tier_3_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_undefined_card_and_advance_oshd_tier_3_tickets ;;
  }

  dimension: eor_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.eor_oshd_tickets ;;
  }

  dimension: eor_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.eor_oshd_tier2_tickets ;;
  }

  dimension: contracts_core_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.contracts_core_oshd_tickets ;;
  }

  dimension: contracts_core_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.contracts_core_oshd_tier2_tickets ;;
  }

  dimension: platform_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.platform_oshd_tickets ;;
  }

  dimension: platform_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.platform_oshd_tier2_tickets ;;
  }

  dimension: hris_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.hris_oshd_tickets ;;
  }

  dimension: extra_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.extra_oshd_tickets ;;
  }

  dimension: extra_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.extra_oshd_tier2_tickets ;;
  }

  dimension: shield_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.shield_oshd_tickets ;;
  }

  dimension: shield_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.shield_oshd_tier2_tickets ;;
  }

  dimension: onboarding_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.onboarding_oshd_tickets ;;
  }

  dimension: onboarding_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.onboarding_oshd_tier2_tickets ;;
  }

  dimension: documents_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.documents_oshd_tickets ;;
  }

  dimension: documents_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.documents_oshd_tier2_tickets ;;
  }

  dimension: verification_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.verification_oshd_tickets ;;
  }

  dimension: verification_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.verification_oshd_tier2_tickets ;;
  }

  dimension: ex_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.ex_oshd_tickets ;;
  }

  dimension: core_ops_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.core_ops_oshd_tickets ;;
  }

  dimension: eor_tech_ops_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.eor_tech_ops_oshd_tickets ;;
  }

  dimension: integrations_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.integrations_oshd_tickets ;;
  }

  dimension: integrations_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.integrations_oshd_tier2_tickets ;;
  }

  dimension: api_oshd_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.api_oshd_tickets ;;
  }

  dimension: api_oshd_tier2_tickets {
    type: number
    hidden: yes
    sql: ${TABLE}.api_oshd_tier2_tickets ;;
  }

  dimension: total_distinct_card_users {
    type: number
    hidden: yes
    sql: ${TABLE}.total_distinct_card_users ;;
  }

  dimension: zd_distinct_cards_tickets_escalated {
    type: number
    hidden: yes
    sql: ${TABLE}.zd_cards_escalated ;;
  }

  dimension: zd_cards_tickets_escalated_to_techops {
    type: number
    hidden: yes
    sql: ${TABLE}.zd_cards_escalated_to_techops ;;
  }

  dimension: zd_cards_escalated_to_fintech {
    type: number
    hidden: yes
    sql: ${TABLE}.zd_cards_escalated_to_fintech ;;
  }

  dimension: zd_cards_escalated_to_payments_eng {
    type: number
    hidden: yes
    sql: ${TABLE}.zd_cards_escalated_to_payments_eng ;;
  }

  dimension: adjustment_count {
    type: number
    hidden: yes
    sql: ${TABLE}.adjustment_count ;;
  }

  dimension: expense_count {
    type: number
    hidden: yes
    sql: ${TABLE}.expense_count ;;
  }

#}

}
