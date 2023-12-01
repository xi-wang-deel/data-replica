
view: gp_zendesk_tickets_per_gp_contract_in_onboarding {
  derived_table: {
    sql: with dates as (
          select date_trunc(month, date) as month
          from analytics.dbt.dim_date
          where date <= current_date
          group by 1
      ),

      employments as (
          select
              employment_id,
              date_trunc(month, contract_created_at)::date as month_created,
              coalesce(date_trunc(month, onboarding_completed_at), current_date)::date as month_onboarded
          from analytics.dbt_payroll.dim_gp_employments
      ),

      zd_tickets as (
          select
              date_trunc(month, created_at) as month,
              count(distinct ticket_id) as count_tickets
          from analytics.dbt_zendesk_support.zendesk_support_deel__tickets
          where last_chat_load_root_cause ilike '%global_payroll%'
          group by 1
      )
      select
          d.month,
          count(e.employment_id) as contracts_in_onboarding,
          max(z.count_tickets) as zendesk_tickets,
          round(zendesk_tickets / contracts_in_onboarding, 2) as tickets_per_contract_in_onboarding
      from dates as d
          left join employments as e
              on d.month between e.month_created and e.month_onboarded
          left join zd_tickets as z
              on d.month = z.month
      group by 1 ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: month {
    type: date
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: contracts_in_onboarding {
    type: number
    sql: ${TABLE}."CONTRACTS_IN_ONBOARDING" ;;
  }

  dimension: zendesk_tickets {
    type: number
    sql: ${TABLE}."ZENDESK_TICKETS" ;;
  }

  dimension: tickets_per_contract_in_onboarding {
    type: number
    sql: ${TABLE}."TICKETS_PER_CONTRACT_IN_ONBOARDING" ;;
  }

  set: detail {
    fields: [
        month,
  contracts_in_onboarding,
  zendesk_tickets,
  tickets_per_contract_in_onboarding
    ]
  }
}
