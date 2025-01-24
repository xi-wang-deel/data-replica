view: derived_contracts_per_prm_by_entity {
derived_table: {
  sql: select
                 e.payroll_legal_entity_id,
                 en.legal_entity_name,
                 c.contract_type_main,
                 count(distinct a.contract_id) as count_contracts,
                 count(distinct ea.admin_profile_id) as count_assigned_prm,
                 count(distinct a.contract_id)/nullif(count(distinct ea.admin_profile_id),0) as count_contracts_per_prm

          from core.fact_contracts_activity a
          left join core.dim_contracts c
          on a.contract_id = c.contract_id
          left join payroll.dim_payroll_employments e
          on e.contract_oid = c.contract_oid
          left join core.dim_legal_entity en
          on en.legal_entity_id = e.payroll_legal_entity_id
          left join ops.dim_entity_assignments ea
          on e.payroll_legal_entity_id = ea.legal_entity_id
          where date_trunc(month, a.date) = date_trunc(month, current_date)
          and c.contract_type_group in ('gp', 'eor')
          and ea.assigned_role = 'PRM'
          group by all ;;
}

dimension: payroll_legal_entity_id {
  type: string
  primary_key: yes
  sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
}

dimension: legal_entity_name {
  type: string
  sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
}

dimension: contract_type_main {
  type: string
  sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
}

measure: count_contracts {
  type: sum
  sql: ${TABLE}."COUNT_CONTRACTS" ;;
}

measure: count_assigned_prm {
  type: sum
  sql: ${TABLE}."COUNT_ASSIGNED_PRM" ;;
  drill_fields: []
}

measure: count_contracts_per_prm {
  type: sum
  sql: ${TABLE}."COUNT_CONTRACTS_PER_PRM" ;;
  drill_fields: [payroll_legal_entity_id, legal_entity_name,count_contracts,count_assigned_prm,count_contracts_per_prm]
}

measure: count_payroll_entities {
    type: count_distinct
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
    drill_fields: [payroll_legal_entity_id, legal_entity_name,count_contracts,count_assigned_prm]
}

set: detail {
  fields: [
    payroll_legal_entity_id,
    legal_entity_name,
    contract_type_main,
    count_contracts,
    count_assigned_prm,
    count_contracts_per_prm
  ]
}
}
