  view: derived_prm_wfm {
    derived_table: {
      sql:
      with base as (
        select
          ea.assigned_email,
          ea.assigned_user_id,
          ea.assigned_full_name,
          ea.assigned_role,
          ea.entity_assignment_type,
          pp.payroll_event_id,
          pp.payroll_legal_entity_id,
          pp.contract_oid,
          pp.cycle_start_date,
          pp.cycle_end_date
        from analytics.payroll.fact_payroll_processing pp
        inner join transformation.ops.int_entity_assignments_activity ea
          on pp.payroll_legal_entity_id = ea.legal_entity_id
         and pp.cycle_end_date = ea.calendar_activity_date
        left join analytics.payroll.fact_payroll_cycles pc
          on pp.payroll_event_id = pc.payroll_event_id
        where pc.payroll_event_type = 'REGULAR'
          and pc.cycle_action_state = 'COMPLETE'
          and pc.cycle_start_date >= '2024-10-01'
          and pc.first_payslip_published_at is not null
          and ea.assigned_role in ('PRM', 'GP PRM', 'EOR PRM')

      ),
      agg as (
        select
          date_trunc(month, cycle_start_date) as month_of,
          payroll_legal_entity_id,
          count(distinct assigned_user_id) as count_prm,
          count(distinct contract_oid) as count_contracts,
          count(distinct contract_oid) / nullif(count(distinct assigned_user_id), 0) as contracts_per_prm
        from base
        group by 1, 2
      ),
      prms as (
        select distinct
          date_trunc(month, cycle_start_date) as month_of,
          payroll_legal_entity_id,
          assigned_user_id,
          assigned_email,
          assigned_full_name,
          assigned_role
        from base
      )
      select
        p.month_of,
        p.payroll_legal_entity_id,
        p.assigned_user_id,
        p.assigned_email,
        p.assigned_full_name,
        p.assigned_role,
        a.count_prm,
        a.count_contracts,
        a.contracts_per_prm
      from prms p
      join agg a
        on a.month_of = p.month_of
       and a.payroll_legal_entity_id = p.payroll_legal_entity_id ;;
    }

dimension: prm_entity_month_key {
  primary_key: yes
  hidden: yes
  sql: concat(${month_of}, '-', ${payroll_legal_entity_id}, '-', ${assigned_user_id}) ;;
    }

  dimension: month_of {
    type: date
    sql: ${TABLE}."MONTH_OF" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: count_prm {
    type: number
    sql: ${TABLE}."COUNT_PRM" ;;
  }

  dimension: count_contracts {
    type: number
    sql: ${TABLE}."COUNT_CONTRACTS" ;;
  }

  dimension: contracts_per_prm {
    type: number
    sql: ${TABLE}."CONTRACTS_PER_PRM" ;;
    value_format: "0.00"
  }

  dimension: assigned_email {
    type: string
    sql: ${TABLE}."ASSIGNED_EMAIL" ;;
  }

  dimension: assigned_user_id {
    type: number
    sql: ${TABLE}."ASSIGNED_USER_ID" ;;
  }

  dimension: assigned_full_name {
    type: string
    sql: ${TABLE}."ASSIGNED_FULL_NAME" ;;
  }

  dimension: assigned_role {
      type: string
      sql: ${TABLE}."ASSIGNED_ROLE" ;;
  }
##################
#----MEASURES----#
##################

  measure: total_ees_per_prm {
      type: sum
      sql: ${contracts_per_prm} ;;
    sql_distinct_key: CONCAT(${month_of}, '-', ${payroll_legal_entity_id}, '-', ${assigned_user_id}) ;;
    drill_fields: [detail*]
    value_format: "0.00"
  }

  set: detail {
    fields: [
      month_of,
      payroll_legal_entity_id,
      count_prm,
      count_contracts,
      contracts_per_prm,
      assigned_email,
      assigned_full_name
    ]
  }
}
