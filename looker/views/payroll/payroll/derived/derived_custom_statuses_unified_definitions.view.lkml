view: derived_custom_statuses_unified_definitions {
  derived_table: {
    sql: with preparation as (
select
    pp.client_organization_id,
    pp.payroll_legal_entity_id,
    pp.contract_oid,
    pp.payroll_settings_id,
    pp.payroll_event_id,
    pp.cycle_start_date,
    pp.cycle_end_date,
    date_trunc('month', pp.cycle_start_date) as cycle_month,

    coalesce(pp.payroll_event_type = 'REGULAR' and row_number() over(partition by pp.payroll_legal_entity_id order by pp.cycle_start_date) = 1, false) as is_first_entity_regular_cycle,
    coalesce(pp.payroll_event_type = 'REGULAR' and row_number() over(partition by pp.client_organization_id order by pp.cycle_start_date) = 1, false) as is_first_organization_regular_cycle,
    coalesce(pp.payroll_event_type = 'REGULAR' and row_number() over(partition by pp.contract_oid order by pp.cycle_start_date) = 1, false) as is_first_contract_regular_cycle,
    coalesce(pp.payroll_event_type = 'REGULAR' and row_number() over(partition by pp.payroll_settings_id order by pp.cycle_start_date) = 1, false) as is_first_payroll_group_regular_cycle,

    case when is_first_organization_regular_cycle = true then 'FIRST REGULAR' else pp.payroll_event_type end as organization_payroll_event_type,
    case when is_first_entity_regular_cycle = true then 'FIRST REGULAR' else pp.payroll_event_type end as entity_payroll_event_type,
    case when is_first_contract_regular_cycle = true then 'FIRST REGULAR' else pp.payroll_event_type end as contract_payroll_event_type,
    case when is_first_payroll_group_regular_cycle = true then 'FIRST REGULAR' else pp.payroll_event_type end as payroll_group_payroll_event_type,
from  analytics.payroll.fact_payroll_processing pp
    left join analytics.payroll.fact_payroll_cycles pc
        on pc.payroll_event_id = pp.payroll_event_id
where pp.payroll_event_type in ('REGULAR', 'OFFCYCLE', 'PARALLEL')
    and pc.first_payroll_approved_at is not null
    and pc.cycle_state = 'CLOSED'
    and pp.experience_type = 'GP'
order by cycle_month)

, final as (
select
    preparation.*,
    listagg(DISTINCT organization_payroll_event_type, ' + ') WITHIN GROUP (ORDER BY organization_payroll_event_type) over (partition by client_organization_id, cycle_month ) AS organization_payroll_event_monthly_state,
    listagg(DISTINCT entity_payroll_event_type, ' + ') WITHIN GROUP (ORDER BY entity_payroll_event_type) over (partition by payroll_legal_entity_id, cycle_month ) AS entity_payroll_event_monthly_state,
    listagg(DISTINCT contract_payroll_event_type, ' + ') WITHIN GROUP (ORDER BY contract_payroll_event_type) over (partition by contract_oid, cycle_month ) AS contract_payroll_event_monthly_state,
    listagg(DISTINCT payroll_group_payroll_event_type, ' + ') WITHIN GROUP (ORDER BY payroll_group_payroll_event_type) over (partition by payroll_settings_id, cycle_month ) AS payroll_group_payroll_event_monthly_state,
from preparation)

select *
from final



      ;;
  }

  dimension:  client_organization_id {
    type: string
    sql: ${TABLE}."CLIENT_ORGANIZATION_ID" ;;
  }

  dimension:  payroll_legal_entity_id {
    type: string
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension:  contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension:  payroll_settings_id {
    type: string
    sql: ${TABLE}."PAYROLL_SETTINGS_ID" ;;
  }

  dimension:  payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension:  is_first_entity_regular_cycle {
    type: string
    sql: ${TABLE}."IS_FIRST_ENTITY_REGULAR_CYCLE" ;;
  }

  dimension:  is_first_organization_regular_cycle {
    type: string
    sql: ${TABLE}."IS_FIRST_ORGANIZATION_REGULAR_CYCLE" ;;
  }

  dimension:  is_first_contract_regular_cycle {
    type: string
    sql: ${TABLE}."IS_FIRST_CONTRACT_REGULAR_CYCLE" ;;
  }

  dimension:  is_first_payroll_group_regular_cycle {
    type: string
    sql: ${TABLE}."IS_FIRST_PAYROLL_GROUP_REGULAR_CYCLE" ;;
  }

  dimension:  organization_payroll_event_monthly_state {
    type: string
    sql: ${TABLE}."ORGANIZATION_PAYROLL_EVENT_MONTHLY_STATE" ;;
  }

  dimension:  entity_payroll_event_monthly_state {
    type: string
    sql: ${TABLE}."ENTITY_PAYROLL_EVENT_MONTHLY_STATE" ;;
  }

  dimension:  contract_payroll_event_monthly_state {
    type: string
    sql: ${TABLE}."CONTRACT_PAYROLL_EVENT_MONTHLY_STATE" ;;
  }

  dimension:  payroll_group_payroll_event_monthly_state {
    type: string
    sql: ${TABLE}."PAYROLL_GROUP_PAYROLL_EVENT_MONTHLY_STATE" ;;
  }


}
