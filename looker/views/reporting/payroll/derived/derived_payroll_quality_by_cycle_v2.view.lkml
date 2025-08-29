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

      payslips as (
      select
      payroll_event_id,
      count(distinct case when has_payslip_published_ontime_justified then contract_oid end)::float
      / nullif(count(distinct contract_oid), 0)                                        as pct_payslips_ontime,
      case
      when count(distinct case when has_payslip_published_ontime_justified then contract_oid end)::float
      / nullif(count(distinct contract_oid), 0) > 0.5
      then true else false
      end                                                                                as has_cycle_payslips_ontime
      from ANALYTICS.rpt_payroll.rpt_payroll_quality_by_contract
      where net_pay is not null and net_pay > 0
      group by 1
      ),

      quality_cycle as (
      select
      payroll_event_id,
      contract_payroll_quality_v2 as payroll_cycle_quality
      from quality_pct
      qualify row_number() over (
      partition by payroll_event_id
      order by
      quality_pct desc,
      case contract_payroll_quality_v2
      when 'missing_calendar' then 1
      when 'missing_payment'  then 2
      when 'bad'              then 3
      when 'satisfactory'     then 4
      when 'perfect'          then 5
      else 6
      end asc
      ) = 1
      ),

      cycle_order_join as (
      select
      pc.payroll_event_id,
      pc.payroll_legal_entity_id,
      pc.organization_id,
      pc.cycle_start_date,
      pc.cycle_end_date,
      pc.is_first_regular_cycle_approved,
      max(ql.count_g2n_content_changed) as count_g2n_content_changed
      from ANALYTICS.payroll.fact_payroll_cycles pc
      left join ANALYTICS.rpt_payroll.rpt_payroll_quality_by_contract ql
      on pc.payroll_event_id = ql.payroll_event_id
      where pc.payroll_event_type != 'PARALLEL'
      group by all
      ),

      cycle_order as (
      select
      payroll_event_id,
      payroll_legal_entity_id,
      organization_id,
      cycle_start_date,
      cycle_end_date,
      is_first_regular_cycle_approved,
      count_g2n_content_changed,
      row_number() over (partition by payroll_legal_entity_id order by cycle_start_date asc) as cycle_order
      from cycle_order_join
      ),


      pim_v2 as (
      select entity_id,
      pim_1_email as assigned_email
      from ANALYTICS.customer_success.gainsight_success_plan
      ),

      pim as (
      select
      calendar_activity_date,
      legal_entity_id,
      assigned_email,
      assigned_full_name,
      assigned_role
      from ANALYTICS.ops.fact_entity_assignments_activity
      where assigned_role = 'PIM'
      ),

      quality_join as (
      select qc.*,
      co.organization_id,
      co.is_first_regular_cycle_approved,
      co.count_g2n_content_changed,
      co.cycle_order,
      ps.pct_payslips_ontime,
      ps.has_cycle_payslips_ontime,
      coalesce(p2.assigned_email ,pim.assigned_email) as pim_assigned_email
      from quality_cycle qc
      left join cycle_order co
      on qc.payroll_event_id = co.payroll_event_id
      left join pim_v2 p2
      on co.payroll_legal_entity_id = p2.entity_id
      left join pim
      on co.payroll_legal_entity_id = pim.legal_entity_id
      and co.cycle_end_date = pim.calendar_activity_date
      left join payslips ps
      on qc.payroll_event_id = ps.payroll_event_id
      ),

      sup_ops as (
      select
      payroll_event_id,
      organization_id,
      count(distinct support_case_id) as count_support_cases,
      count(distinct case when is_outbound = false then support_case_id end) as count_inbound_support_cases
      from analytics.ops.fact_ops_support_cases
      group by 1, 2
      )

      select qj.*,
      d.preferred_name as pim_assigned_full_name,
      so.count_support_cases,
      so.count_inbound_support_cases

      from quality_join qj
      left join ANALYTICS.data_internal.dim_deelers_categorization d
      on qj.pim_assigned_email = d.work_email
      left join sup_ops so
      on qj.payroll_event_id = so.payroll_event_id
      and qj.organization_id = so.organization_id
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
    primary_key: yes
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
    sql: ${TABLE}.is_first_regular_cycle_approved ;;
    description: "Boolean indicates whether the cycle is the first regular cycle that was approved"
  }

  dimension: count_g2n_content_changed {
    type: number
    sql: ${TABLE}.count_g2n_content_changed ;;
    description: "Number of g2n content changed in that cycle"
  }

  dimension: g2n_content_changed_bucket {
    type: string
    sql: case
          when ${count_g2n_content_changed} = 1 then '1'
          when ${count_g2n_content_changed} = 2 then '2'
          when ${count_g2n_content_changed} >= 3 then '2+'
          else cast(${count_g2n_content_changed} as varchar)
       end ;;
    description: "Bucketing the number of G2N content changes in that cycle"
  }

  # dimension: pim_assigned_user_id {
  #   type: string
  #   sql: ${TABLE}.pim_assigned_user_id ;;
  #   description: "User Id of the PIM assigned to the first regular cycle"
  # }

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

  dimension: count_support_cases {
    type: number
    sql: ${TABLE}.count_support_cases ;;
    description: "Count distinct number of support cases"
  }

  dimension: count_inbound_support_cases {
    type: number
    sql: ${TABLE}.count_inbound_support_cases ;;
    description: "Count distinct number of inbound support cases"
  }

  dimension: has_cycle_payslips_ontime {
    type: yesno
    sql: ${TABLE}.has_cycle_payslips_ontime ;;
    description: "TRUE if the majority (> 0.5) payslips of the cycle were ontime"
  }

  dimension: pct_payslips_ontime {
    type: number
    sql: ${TABLE}.pct_payslips_ontime ;;
    description: "The percentage of payslips published ontime out of all published payslips in the cycle"
    value_format: "0.0000"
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

  measure: avg_support_cases{
    type: average
    sql: ${count_support_cases} ;;
    value_format: "0.00"
    group_label: "Payroll Quality Metrics"
    description: "Avg number of the Support Cases"
  }

  measure: avg_inbound_support_cases{
    type: average
    sql: ${count_inbound_support_cases} ;;
    value_format: "0.00"
    group_label: "Payroll Quality Metrics"
    description: "Avg number of the inbound Support Cases"
  }

}
