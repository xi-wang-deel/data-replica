view: derived_payroll_payslips_per_prm {
  derived_table: {
    sql: with agg_cycle as (
      select pc.payroll_event_id,
           count(distinct case when ps.payslip_status = 'published' then ps.payslip_id end) as count_published_payslips,
           count(distinct ea.admin_profile_id) as count_prm_assigned

      from analytics.payroll.fact_payroll_cycles as pc
      left join analytics.payroll.fact_payslips as ps
      on ps.payroll_event_external_id = pc.payroll_event_id
      left join transformation.ops.int_entity_assignments_activity ea
      on pc.payroll_legal_entity_id = ea.legal_entity_id
      and pc.cycle_end_date = ea.calendar_activity_date
      and ea.assigned_role in (
                                'GP PRM',
                                'PRM',
                                'EOR PRM'
                              )
      group by pc.payroll_event_id
      )

      select distinct
             pc.payroll_event_id,
             pc.experience_type,
             pc.cycle_start_date,
             pc.cycle_end_date,
             pc.payroll_legal_entity_id,
             pc.payroll_legal_entity_country_code,
             pc.cycle_state,
             pc.cycle_action_state,
             ea.assigned_user_id,
             ea.assigned_email,
             ea.assigned_full_name,
             ac.count_published_payslips,
             ac.count_prm_assigned,
             eef.factor_adjustment as normalized_entity_size,
             ac.count_published_payslips/nullif(ac.count_prm_assigned,0) as count_payslips_per_prm,
             1/nullif(ac.count_prm_assigned,0)  as count_cycles_per_prm,
             eef.factor_adjustment/nullif(ac.count_prm_assigned,0)  as count_norm_entities_per_prm

      from analytics.payroll.fact_payroll_cycles as pc
      left join transformation.ops.int_entity_assignments_activity ea
      on pc.payroll_legal_entity_id = ea.legal_entity_id
      and pc.cycle_end_date = ea.calendar_activity_date
      and ea.assigned_role in (
                                'GP PRM',
                                'PRM',
                                'EOR PRM'
                              )
      left join agg_cycle ac
      on pc.payroll_event_id = ac.payroll_event_id
      left join transformation.ops.int_payroll_entities_employees_factor eef
      on ac.count_published_payslips between eef.employees_from and eef.employees_to
      where 1 = 1
      and pc.payroll_event_type = 'REGULAR'
      and pc.cycle_action_state = 'COMPLETE'
      and pc.cycle_start_date >= '2024-10-01'
      and pc.first_payslip_published_at is not null
      order by payroll_event_id ;;
  }

  dimension: payroll_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension_group: cycle_start {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
  }


  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: cycle_state {
    type: string
    sql: ${TABLE}."CYCLE_STATE" ;;
  }

  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}."CYCLE_ACTION_STATE" ;;
  }

  dimension: assigned_user_id {
    type: number
    sql: ${TABLE}."ASSIGNED_USER_ID" ;;
  }

  dimension: assigned_email {
    type: string
    sql: ${TABLE}."ASSIGNED_EMAIL" ;;
  }

  dimension: assigned_full_name {
    type: string
    sql: ${TABLE}."ASSIGNED_FULL_NAME" ;;
  }

  dimension: count_published_payslips {
    type: number
    sql: ${TABLE}."COUNT_PUBLISHED_PAYSLIPS" ;;
  }

  dimension: count_prm_assigned {
    type: number
    sql: ${TABLE}."COUNT_PRM_ASSIGNED" ;;
  }

  dimension: count_payslips_per_prm {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS_PER_PRM" ;;
  }

  dimension: count_cycles_per_prm {
    type: number
    sql: ${TABLE}."COUNT_CYCLES_PER_PRM" ;;
  }

  dimension: normalized_entity_size {
    type: number
    sql: ${TABLE}."NORMALIZED_ENTITY_SIZE" ;;
  }

  dimension: count_norm_entities_per_prm {
    type: number
    sql: ${TABLE}."COUNT_NORM_ENTITIES_PER_PRM" ;;
  }

#}

##################
#----MEASURES----#
##################

#{


  measure: sum_normalized_entities {
    type: number
    # Division by count to dedupe multiple assignees per payroll event
    sql: SUM(${normalized_entity_size}) / COUNT(${payroll_event_id}) ;;
    description: "total normalized entities"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state]
  }

  measure: count_completed_payroll_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    description: "count distinct completed payroll cycles"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state]
  }

  measure: count_payroll_cycles_by_prm {
    type: sum
    sql: ${count_cycles_per_prm} ;;
    description: "total completed payroll cycles by PRM"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state, count_cycles_per_prm ]
  }

  measure: count_payslips_by_prm {
    type: sum
    sql: ${count_payslips_per_prm} ;;
    description: "total published payslips by PRM"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, count_payslips_per_prm, count_published_payslips]
  }

  measure: sum_prm_assigned {
    type: count_distinct
    sql: ${assigned_email} ;;
    description: "total number of unique PRMs assigned across all cycles (count distinct assignee emails)"
    drill_fields: [assigned_email, assigned_full_name, payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date]
  }

  measure: avg_normalized_entities_per_prm {
    type: number
    sql: ${sum_normalized_entities} / NULLIF(${sum_prm_assigned}, 0) ;;
    description: "average normalized entities per PRM when aggregated at any granularity (total normalized entities ÷ total PRMs)"
    value_format_name: decimal_2
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, normalized_entity_size, count_prm_assigned]
  }



  set: detail {
    fields: [
      payroll_event_id,
      cycle_start_date,
      cycle_end_date,
      payroll_legal_entity_country_code,
      cycle_state,
      assigned_user_id,
      assigned_email,
      assigned_full_name,
      normalized_entity_size,
      count_published_payslips,
      count_prm_assigned,
      count_payslips_per_prm,
      count_cycles_per_prm,
      count_norm_entities_per_prm
    ]
  }
}
