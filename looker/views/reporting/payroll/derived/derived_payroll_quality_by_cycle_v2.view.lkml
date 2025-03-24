view: derived_payroll_quality_by_cycle_v2 {
    derived_table: {
      sql: with quality_pct as
              (
              select payroll_event_id,
                     contract_payroll_quality_v2,
                     count(distinct contract_oid) as count_contracts,
                     count(distinct contract_oid)/ sum(count_contracts) OVER (partition by payroll_event_id ) as quality_pct

              from ANALYTICS.rpt_payroll.rpt_payroll_quality_by_contract
              where net_pay > 0 and net_pay is not null
              group by 1,2
              order by payroll_event_id
              ),

            quality_cycle as (
              select payroll_event_id,
                     contract_payroll_quality_v2 as payroll_cycle_quality
              from quality_pct
              qualify row_number() over (partition by payroll_event_id order by quality_pct desc) = 1
            ),

            cycle_order as (
            select payroll_event_id,
                   payroll_legal_entity_id,
                   cycle_start_date,
                   cycle_end_date,
                   row_number() over (partition by payroll_legal_entity_id order by cycle_start_date asc) as cycle_order
                   from ANALYTICS.payroll.fact_payroll_cycles
                   where payroll_event_type != 'PARALLEL'
            ),

            first_regular_cycle as (
            select payroll_event_id,
                   payroll_legal_entity_id,
                   cycle_start_date,
                   row_number() over (partition by payroll_legal_entity_id order by cycle_start_date asc) as regular_cycle_order
                   from ANALYTICS.payroll.fact_payroll_cycles
                   where payroll_event_type = 'REGULAR'
            ),

            pim as (
            select
                   calendar_activity_date,
                   legal_entity_id,
                   assigned_user_id,
                   assigned_email,
                   assigned_full_name,
                   assigned_role
                  from ANALYTICS.ops.fact_entity_assignments_activity
                  where assigned_role = 'PIM'
            )

            select qc.*,
                   co.cycle_order,
                   case when rc.regular_cycle_order = 1 then true else false end as is_first_regular_cycle,
                   pim.assigned_user_id as pim_assigned_user_id,
                   assigned_email as pim_assigned_email,
                   assigned_full_name as pim_assigned_full_name

            from quality_cycle qc
            left join cycle_order co
            on qc.payroll_event_id = co.payroll_event_id
            left join first_regular_cycle rc
            on qc.payroll_event_id = rc.payroll_event_id
            left join pim
            on co.payroll_legal_entity_id = pim.legal_entity_id
            and co.cycle_end_date = pim.calendar_activity_date
              ;;
    }

  parameter: cycles_for_maturity_flag {
    type: unquoted
    default_value: "2"
    description: "Parameter determine how many cycles the entity has completed in order to be considered mature"
    allowed_value: {
      label: "2 cycles completed"
      value: "2"
    }

    allowed_value: {
      label: "4 cycles completed"
      value: "4"
    }

    allowed_value: {
      label: "6 cycles completed"
      value: "6"
    }
  }

  dimension: is_entity_mature {
    type: yesno
    sql: ${cycle_order} > {% parameter cycles_for_maturity_flag %} ;;
    description: "Boolean indicates whether the entity is mature based on the input of the paramater"
  }


  dimension: payroll_event_id {
      type: string
      sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: payroll_cycle_quality {
      type: string
      sql: ${TABLE}."PAYROLL_CYCLE_QUALITY" ;;
  }

  dimension: cycle_order {
    type: number
    sql: ${TABLE}."CYCLE_ORDER" ;;
    description: "the order number of the payroll cycle, excluding PARALLEL cycle. E.g, 1 = first non parallel cycle"
  }

  dimension: is_first_regular_cycle {
    type: yesno
    sql: ${TABLE}.is_first_regular_cycle ;;
    description: "Boolean indicates whether the cycle is the first regular cycle"
  }

  dimension: pim_assigned_user_id {
    type: string
    sql: ${TABLE}.pim_assigned_user_id ;;
    description: "User Id of the PIM assigned to the first regular cycle"
  }

  dimension: pim_assigned_email {
    type: string
    sql: ${TABLE}.pim_assigned_email ;;
    description: "Email of the PIM assigned to the first regular cycle"
  }

  dimension: pim_assigned_full_name {
    type: string
    sql: ${TABLE}.pim_assigned_full_name ;;
    description: "Full name of the PIM assigned to the first regular cycle"
  }

  measure: count_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    description: "Count distinct payroll cycles"
  }

  measure: count_perfect_cycles {
    type: count_distinct
    filters: [payroll_cycle_quality: "perfect"]
    sql: ${payroll_event_id} ;;
    description: "Count of perfect cycles: accurate, on-time, w/o customer contact"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_bad_cycles {
    type: count_distinct
    filters: [payroll_cycle_quality: "bad"]
    sql: ${payroll_event_id} ;;
    description: "Distinct count of bad cycles"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_satisfactory_cycles {
    type: count_distinct
    filters: [payroll_cycle_quality: "satisfactory"]
    sql: ${payroll_event_id} ;;
    description: "Distinct count of satisfactory cycles"
    group_label: "Payroll Quality Metrics"
  }

  measure: pct_cycles_perfect {
    type: number
    sql: ${count_perfect_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of perfect cycles out of all cycles"
  }

  measure: pct_cycles_bad{
    type: number
    sql: ${count_bad_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of bad cycles out of all cycles"
  }

  measure: pct_cycles_satisfactory{
    type: number
    sql: ${count_satisfactory_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of satisfactory cycles out of all cycles"
  }

  measure: count_first_regular_cycles {
    type: count_distinct
    filters: [is_first_regular_cycle: "yes"]
    sql: ${payroll_event_id} ;;
    description: "Distinct count of first regular cycles"
    group_label: "PIM Scorecard"
    drill_fields: [payroll_event_id, rpt_payroll_quality_by_contract.cycle_start_date, rpt_payroll_quality_by_contract.cycle_end_date, rpt_payroll_quality_by_contract.payroll_legal_entity_id, rpt_payroll_quality_by_contract.payroll_legal_entity_name, payroll_cycle_quality,rpt_payroll_quality_by_contract.payroll_legal_entity_country_code ,pim_assigned_full_name, pim_assigned_email]
  }

  }
