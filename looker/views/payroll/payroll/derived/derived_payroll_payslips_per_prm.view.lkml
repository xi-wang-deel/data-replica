view: derived_payroll_payslips_per_prm {
  derived_table: {
    sql: with cycles as (
      select
        pc.payroll_event_id,
        pc.experience_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.cycle_state,
        pc.cycle_action_state
      from analytics.payroll.fact_payroll_cycles pc
      where pc.payroll_event_type = 'REGULAR'
        and pc.cycle_start_date >= '2024-08-01'
        and pc.first_payslip_published_at is not null
    ),
    agg_payslips as (
      select
        pc.payroll_event_id,
        count(distinct case when upper(ps.payslip_status) = 'PUBLISHED' then ps.payslip_id end) as count_published_payslips
      from cycles pc
      left join analytics.payroll.fact_payslips ps
        on ps.payroll_event_external_id = pc.payroll_event_id
      group by 1
    ),
    ea_filtered as (
      select distinct
        ea.legal_entity_id,
        ea.calendar_activity_date,
        ea.assigned_user_id,
        ea.assigned_email,
        ea.assigned_full_name
      from transformation.ops.int_entity_assignments_activity ea
      where ea.assigned_role in ('GP PRM','PRM','EOR PRM')
        and ea.assigned_user_id is not null
    ),
    assignments as (
      select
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
        ea.assigned_full_name
      from cycles pc
      left join ea_filtered ea
        on pc.payroll_legal_entity_id = ea.legal_entity_id
       and pc.cycle_end_date = ea.calendar_activity_date
    ),
    prm_counts as (
      select payroll_event_id, count(distinct assigned_user_id) as count_prm_assigned
      from assignments
      group by 1
    )

    select
      a.payroll_event_id,
      a.experience_type,
      a.cycle_start_date,
      a.cycle_end_date,
      a.payroll_legal_entity_id,
      a.payroll_legal_entity_country_code,
      a.cycle_state,
      a.cycle_action_state,
      a.assigned_user_id,
      a.assigned_email,
      a.assigned_full_name,
      coalesce(p.count_published_payslips, 0) as count_published_payslips,
      pc.count_prm_assigned,
      eef.factor_adjustment as normalized_entity_size,
      coalesce(ecp.payroll_engine_cost_per_payslip, 0) as payroll_engine_cost_per_payslip,
      case when pc.count_prm_assigned > 0 then coalesce(p.count_published_payslips, 0) / pc.count_prm_assigned else 0 end as count_payslips_per_prm,
      case when pc.count_prm_assigned > 0 then 1.0 / pc.count_prm_assigned else 0 end as count_cycles_per_prm,
      case when pc.count_prm_assigned > 0 then eef.factor_adjustment / pc.count_prm_assigned else 0 end as count_norm_entities_per_prm
    from assignments a
    left join agg_payslips p using (payroll_event_id)
    left join prm_counts pc using (payroll_event_id)
    left join transformation.ops.int_payroll_entities_employees_factor eef
        on greatest(coalesce(p.count_published_payslips, 0), 1) between eef.employees_from and eef.employees_to
    left join transformation.ops.int_payroll_engines_cost_per_payslip ecp
        on a.payroll_legal_entity_country_code = ecp.country_code
        and a.cycle_start_date between ecp.month_from and ecp.month_to
        and ecp.company_name = 'Deel';;
  }

  dimension: payroll_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
    group_label: "Event"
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
    group_label: "Event"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    group_label: "Event"
  }


  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
    group_label: "Event"
  }

  dimension: cycle_state {
    type: string
    sql: ${TABLE}."CYCLE_STATE" ;;
    group_label: "Cycles"
  }

  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}."CYCLE_ACTION_STATE" ;;
    group_label: "Cycles"
  }

  dimension: assigned_user_id {
    type: number
    sql: ${TABLE}."ASSIGNED_USER_ID" ;;
    group_label: "Assignments"
  }

  dimension: assigned_email {
    type: string
    sql: ${TABLE}."ASSIGNED_EMAIL" ;;
    group_label: "Assignments"
  }

  dimension: assigned_full_name {
    type: string
    sql: ${TABLE}."ASSIGNED_FULL_NAME" ;;
    group_label: "Assignments"
  }

  dimension: count_published_payslips {
    type: number
    sql: ${TABLE}."COUNT_PUBLISHED_PAYSLIPS" ;;
    group_label: "Payslips"
  }

  dimension: count_prm_assigned {
    type: number
    sql: ${TABLE}."COUNT_PRM_ASSIGNED" ;;
    group_label: "Assignments"
  }

  dimension: count_payslips_per_prm {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS_PER_PRM" ;;
    group_label: "Payslips"
  }

  dimension: count_cycles_per_prm {
    type: number
    sql: ${TABLE}."COUNT_CYCLES_PER_PRM" ;;
    group_label: "Cycles"
  }

  dimension: normalized_entity_size {
    type: number
    sql: ${TABLE}."NORMALIZED_ENTITY_SIZE" ;;
    group_label: "Normalized Entities"
  }

  dimension: payroll_engine_cost_per_payslip {
    type: number
    sql: ${TABLE}."PAYROLL_ENGINE_COST_PER_PAYSLIP" ;;
    group_label: "Cost per payslip for the payroll engine, sourced from google sheets ingest model."
  }

  dimension: count_norm_entities_per_prm {
    type: number
    sql: ${TABLE}."COUNT_NORM_ENTITIES_PER_PRM" ;;
    group_label: "Normalized Entities"
  }

#}

##################
#----MEASURES----#
##################

#{


  measure: sum_normalized_entities {
    type: sum
    sql: ${count_norm_entities_per_prm} ;;
    description: "Total normalized entities (allocated per PRM and additive across aggregations)"
    group_label: "Normalized Entities"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state]
    value_format_name: decimal_2
  }

  measure: count_of_payslips {
    type: sum
    sql: ${count_payslips_per_prm} ;;
    description: "total published payslips by PRM"
    group_label: "Payslips"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, count_payslips_per_prm, count_published_payslips]
    value_format_name: decimal_0
  }

  measure: count_completed_payroll_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    description: "count distinct completed payroll cycles"
    group_label: "Cycles"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state]
  }

  measure: count_payroll_cycles_by_prm {
    type: sum
    sql: ${count_cycles_per_prm} ;;
    description: "total completed payroll cycles by PRM"
    group_label: "Cycles"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, cycle_action_state, cycle_state, count_cycles_per_prm ]
  }

  # Note: count_payslips_by_prm is the additive measure to use for published payslips.

  measure: sum_prm_assigned {
    type: count_distinct
    sql: ${assigned_user_id} ;;
    description: "Total number of unique PRMs assigned across all cycles (count distinct assignee user IDs)"
    group_label: "Assignments"
    drill_fields: [assigned_email, assigned_full_name, payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date]
  }
  
  measure: avg_payslips_per_prm {
    type: number
    sql: ${count_of_payslips} / nullif(${sum_prm_assigned}, 0) ;;
    description: "Average published payslips per PRM (additive allocation ÷ distinct PRMs)"
    group_label: "Payslips"
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, normalized_entity_size, count_prm_assigned]
    value_format_name: decimal_2
  }

  measure: avg_normalized_entities_per_prm {
    type: number
    sql: ${sum_normalized_entities} / NULLIF(${sum_prm_assigned}, 0) ;;
    description: "average normalized entities per PRM when aggregated at any granularity (total normalized entities ÷ total PRMs)"
    group_label: "Normalized Entities"
    value_format_name: decimal_2
    drill_fields: [payroll_event_id, dim_legal_entity.legal_entity_name, payroll_legal_entity_id, payroll_legal_entity_country_code, cycle_start_date, cycle_start_date, normalized_entity_size, count_prm_assigned]
  }

  measure: total_payroll_engine_cost {
    type: sum
    sql: ${count_payslips_per_prm} * ${payroll_engine_cost_per_payslip} ;;
    group_label: "Total estimated Payroll Engine costs"
    value_format: "\"$\"#,##0"
    drill_fields: [detail*]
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
      payroll_engine_cost_per_payslip,
      normalized_entity_size,
      count_published_payslips,
      count_prm_assigned,
      count_payslips_per_prm,
      count_cycles_per_prm,
      count_norm_entities_per_prm
    ]
  }
}
