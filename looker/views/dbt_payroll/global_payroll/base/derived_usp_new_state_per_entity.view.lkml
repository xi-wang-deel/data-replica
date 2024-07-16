
view: derived_usp_new_state_per_entity {
  derived_table: {
    sql: with contracts as (
       select e.*,
              con.state,
              con.created_at,
              con.activated_at
       from DBT_PAYROLL.FACT_EMPLOYEE_PAYROLL_CYCLES e
       left join DBT_PAYROLL.FACT_PAYROLL_CYCLES c
       on c.payroll_event_id = e.payroll_event_id
       left join DBT_CONTRACTS.DIM_CONTRACTS con
       on con.contract_oid = e.contract_oid
       where c.has_embedded_payroll_enabled = true
      ),

      rank_state as (
      select payroll_legal_entity_id,
             state,
             count(distinct contract_oid) as count_contracts,
             min(created_at) as first_contract_created_at,
             date_trunc(month, min(created_at)) as first_contract_created_at_month

      from contracts
      group by 1, 2
      )

      select *,
             case when first_contract_created_at_month = date_trunc(month, current_date()) and count_contracts = 1 then true else false end as is_new_state
      from
      rank_state
      order by 1, 2 ;;
  }


  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }


  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension_group: first_contract_created {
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
    datatype: datetime
    sql: ${TABLE}."FIRST_CONTRACT_CREATED_AT" ;;
  }

  dimension: is_new_state {
    type: yesno
    sql: ${TABLE}."IS_NEW_STATE" ;;
  }

  measure: count_contracts {
    type: sum
    sql: ${TABLE}."COUNT_CONTRACTS" ;;
  }

  set: detail {
    fields: [
    ]
  }
}
