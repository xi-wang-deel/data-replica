view: derived_payslips_per_prm_by_entity {
derived_table: {
      sql: select
               pc.payroll_legal_entity_id,
               pc.experience_type,
               en.entity_name,
               date_trunc(month, ps.cycle_start_date) as cycle_month,
               count(distinct assigned_user_id) as count_assigned_prm,
               count(distinct payslip_id) as count_published_payslips,
               count(distinct payslip_id)/count(distinct assigned_user_id) as published_payslips_per_prm


      from analytics.payroll.fact_payslips ps
      left join analytics.payroll.fact_payroll_cycles pc
      on ps.payroll_event_external_id = pc.payroll_event_id
      left join analytics.ops.dim_entity_assignments en
      on pc.payroll_legal_entity_id = en.legal_entity_id
      where en.assigned_role = 'PRM'
      and ps.payslip_status = 'published'
      group by all
      order by 1,2,3 ;;
}


dimension: payroll_legal_entity_id {
  type: string
  primary_key: yes
  sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
}

dimension: entity_name {
  type: string
  sql: ${TABLE}."ENTITY_NAME" ;;
}

dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
}

dimension: cycle_month {
  type: date
  sql: ${TABLE}."CYCLE_MONTH" ;;
}

measure: count_assigned_prm {
  type: sum
  value_format: "0"
  sql: ${TABLE}."COUNT_ASSIGNED_PRM" ;;
  description: "Count distinct assigned PRM per legal entity"
}

measure: count_published_payslips {
  type: sum
  sql: ${TABLE}."COUNT_PUBLISHED_PAYSLIPS" ;;
  value_format: "0"
  drill_fields: [payroll_legal_entity_id, entity_name, cycle_month, count_published_payslips]
  description: "Count distinct published payslips per legal entity per month"

}

measure: published_payslips_per_prm {
  type: sum
  sql: ${TABLE}."PUBLISHED_PAYSLIPS_PER_PRM" ;;
  value_format: "0.00"
  drill_fields: [payroll_legal_entity_id, entity_name, cycle_month, count_published_payslips, count_assigned_prm, published_payslips_per_prm]
  description: "Count published payslips per legal entity per prm by month"
}

set: detail {
fields: [
  payroll_legal_entity_id,
  entity_name,
  cycle_month,
  count_assigned_prm,
  count_published_payslips,
  published_payslips_per_prm
      ]
  }
}
